import 'package:flutter/material.dart';
import 'package:video_player/video_player.dart';
import 'video_controller_factory.dart';

class MomentVideoPlayer extends StatefulWidget {
  final String source;
  final double? height;
  final bool autoPlayOnVisible;
  final bool initialMuted;
  final bool showFullControls;
  final BoxFit fit;
  final bool useFacebookAspectRatio;
  final VoidCallback? onTap;

  const MomentVideoPlayer({
    super.key,
    required this.source,
    this.height = 208,
    this.autoPlayOnVisible = false,
    this.initialMuted = true,
    this.showFullControls = false,
    this.fit = BoxFit.cover,
    this.useFacebookAspectRatio = false,
    this.onTap,
  });

  @override
  State<MomentVideoPlayer> createState() => _MomentVideoPlayerState();
}

class _MomentVideoPlayerState extends State<MomentVideoPlayer> {
  late VideoPlayerController _controller;
  ScrollPosition? _scrollPosition;
  bool _initialized = false;
  bool _hasError = false;
  late bool _muted;

  @override
  void initState() {
    super.initState();
    _muted = widget.initialMuted;
    _initController();
  }

  @override
  void didUpdateWidget(covariant MomentVideoPlayer oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.source != widget.source) {
      _controller.dispose();
      _initialized = false;
      _hasError = false;
      _initController();
    }
  }

  Future<void> _initController() async {
    final ctrl = createMomentVideoController(widget.source);
    _controller = ctrl;
    try {
      await ctrl.initialize();
      if (!mounted || !identical(ctrl, _controller)) return;
      await ctrl.setLooping(true);
      if (!mounted || !identical(ctrl, _controller)) return;
      await ctrl.setVolume(_muted ? 0.0 : 1.0);
      if (!mounted || !identical(ctrl, _controller)) return;
      setState(() => _initialized = true);
      if (widget.showFullControls) {
        await ctrl.play();
      } else if (widget.autoPlayOnVisible) {
        WidgetsBinding.instance.addPostFrameCallback((_) => _checkVisibility());
      }
    } catch (_) {
      if (mounted && identical(ctrl, _controller)) {
        setState(() => _hasError = true);
      }
    }
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final nextPos = Scrollable.maybeOf(context)?.position;
    if (nextPos != _scrollPosition) {
      _scrollPosition?.removeListener(_checkVisibility);
      _scrollPosition = nextPos;
      if (widget.autoPlayOnVisible) {
        _scrollPosition?.addListener(_checkVisibility);
      }
    }
  }

  void _checkVisibility() {
    if (!mounted || !_initialized || !widget.autoPlayOnVisible) return;
    final renderBox = context.findRenderObject() as RenderBox?;
    if (renderBox == null || !renderBox.attached || !renderBox.hasSize) return;

    final topLeft = renderBox.localToGlobal(Offset.zero);
    final size = renderBox.size;
    final screenHeight = MediaQuery.of(context).size.height;
    final visibleTop = topLeft.dy.clamp(0.0, screenHeight);
    final visibleBottom = (topLeft.dy + size.height).clamp(0.0, screenHeight);
    final visibleHeight = (visibleBottom - visibleTop).clamp(0.0, size.height);
    final fraction = size.height > 0 ? visibleHeight / size.height : 0.0;

    if (fraction >= 0.55) {
      if (!_controller.value.isPlaying) {
        _controller.setVolume(_muted ? 0.0 : 1.0);
        _controller.play();
      }
    } else if (fraction < 0.35) {
      if (_controller.value.isPlaying) {
        _controller.pause();
      }
    }
  }

  Future<void> _toggleMute() async {
    final next = !_muted;
    setState(() => _muted = next);
    if (_initialized) {
      await _controller.setVolume(next ? 0.0 : 1.0);
      if (!next && !_controller.value.isPlaying) {
        await _controller.play();
      }
    }
  }

  Future<void> _togglePlayPause() async {
    if (!_initialized) return;
    if (_controller.value.isPlaying) {
      await _controller.pause();
    } else {
      await _controller.play();
    }
    if (mounted) setState(() {});
  }

  @override
  void dispose() {
    _scrollPosition?.removeListener(_checkVisibility);
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    Widget content;

    if (_hasError) {
      content = Container(
        color: Colors.black,
        alignment: Alignment.center,
        child: const Icon(Icons.videocam_off_outlined,
            color: Colors.white60, size: 36),
      );
    } else if (!_initialized) {
      content = Container(
        color: Colors.black,
        alignment: Alignment.center,
        child: const SizedBox(
          width: 26,
          height: 26,
          child: CircularProgressIndicator(
            strokeWidth: 2.5,
            color: Colors.white70,
          ),
        ),
      );
    } else {
      final videoSize = _controller.value.size;
      final videoWidget = widget.fit == BoxFit.contain
          ? Center(
              child: AspectRatio(
                aspectRatio: _controller.value.aspectRatio > 0
                    ? _controller.value.aspectRatio
                    : 16 / 9,
                child: VideoPlayer(_controller),
              ),
            )
          : SizedBox.expand(
              child: FittedBox(
                fit: BoxFit.cover,
                clipBehavior: Clip.hardEdge,
                child: SizedBox(
                  width: videoSize.width > 0 ? videoSize.width : 1280,
                  height: videoSize.height > 0 ? videoSize.height : 720,
                  child: VideoPlayer(_controller),
                ),
              ),
            );

      content = Stack(
        fit: StackFit.expand,
        children: [
          Container(color: Colors.black),
          videoWidget,
          ValueListenableBuilder<VideoPlayerValue>(
            valueListenable: _controller,
            builder: (_, val, __) {
              if (val.isPlaying) return const SizedBox.shrink();
              return Center(
                child: Container(
                  width: 48,
                  height: 48,
                  decoration: BoxDecoration(
                    color: Colors.black.withOpacity(0.55),
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(
                    Icons.play_arrow_rounded,
                    color: Colors.white,
                    size: 30,
                  ),
                ),
              );
            },
          ),
          if (widget.showFullControls)
            Positioned(
              left: 12,
              right: 12,
              bottom: 12,
              child: Row(
                children: [
                  Material(
                    color: Colors.black.withOpacity(0.55),
                    shape: const CircleBorder(),
                    child: InkWell(
                      customBorder: const CircleBorder(),
                      onTap: _togglePlayPause,
                      child: SizedBox(
                        width: 34,
                        height: 34,
                        child: ValueListenableBuilder<VideoPlayerValue>(
                          valueListenable: _controller,
                          builder: (_, val, __) => Icon(
                            val.isPlaying
                                ? Icons.pause_rounded
                                : Icons.play_arrow_rounded,
                            color: Colors.white,
                            size: 20,
                          ),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: VideoProgressIndicator(
                      _controller,
                      allowScrubbing: true,
                      colors: const VideoProgressColors(
                        playedColor: Color(0xFFE8445A),
                        bufferedColor: Colors.white38,
                        backgroundColor: Colors.white24,
                      ),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Material(
                    color: Colors.black.withOpacity(0.55),
                    shape: const CircleBorder(),
                    child: InkWell(
                      customBorder: const CircleBorder(),
                      onTap: _toggleMute,
                      child: SizedBox(
                        width: 34,
                        height: 34,
                        child: Icon(
                          _muted
                              ? Icons.volume_off_rounded
                              : Icons.volume_up_rounded,
                          color: Colors.white,
                          size: 18,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            )
          else
            Positioned(
              right: 12,
              bottom: 10,
              child: Material(
                color: Colors.black.withOpacity(0.60),
                shape: const CircleBorder(),
                child: InkWell(
                  customBorder: const CircleBorder(),
                  onTap: _toggleMute,
                  child: SizedBox(
                    width: 32,
                    height: 32,
                    child: Icon(
                      _muted
                          ? Icons.volume_off_rounded
                          : Icons.volume_up_rounded,
                      color: Colors.white,
                      size: 17,
                    ),
                  ),
                ),
              ),
            ),
        ],
      );
    }

    final double? fbRatio = widget.useFacebookAspectRatio
        ? ((_initialized && _controller.value.aspectRatio > 0)
            ? _controller.value.aspectRatio.clamp(0.8, 1.91).toDouble()
            : 4 / 3)
        : null;

    final wrapped = GestureDetector(
      onTap: widget.onTap ?? (widget.showFullControls ? _togglePlayPause : null),
      child: MouseRegion(
        cursor: (widget.onTap != null || widget.showFullControls)
            ? SystemMouseCursors.click
            : MouseCursor.defer,
        child: fbRatio != null
            ? AspectRatio(
                aspectRatio: fbRatio,
                child: content,
              )
            : SizedBox(
                width: double.infinity,
                height: widget.height,
                child: content,
              ),
      ),
    );

    return wrapped;
  }
}
