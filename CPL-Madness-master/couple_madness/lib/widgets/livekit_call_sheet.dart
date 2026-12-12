import 'dart:async';
import 'dart:convert';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:livekit_client/livekit_client.dart';
import '../theme/app_theme.dart';

enum LiveKitCallMode { audio, video }

class LiveKitCallSheet extends StatefulWidget {
  final LiveKitCallMode mode;
  final String partnerName;
  final String partnerAvatarUrl;
  final String participantName;
  final String participantIdentity;
  final String roomName;

  const LiveKitCallSheet({
    super.key,
    required this.mode,
    required this.partnerName,
    required this.partnerAvatarUrl,
    required this.participantName,
    required this.participantIdentity,
    required this.roomName,
  });

  @override
  State<LiveKitCallSheet> createState() => _LiveKitCallSheetState();
}

class _LiveKitCallSheetState extends State<LiveKitCallSheet> {
  static const String _envApiBaseUrl = String.fromEnvironment('API_BASE_URL');

  String get _apiBaseUrl {
    if (_envApiBaseUrl.isNotEmpty) return _envApiBaseUrl;
    if (kIsWeb) return Uri.base.origin;
    return 'http://localhost:3000';
  }

  Room? _room;
  EventsListener<RoomEvent>? _listener;
  Timer? _callTimer;

  late LiveKitCallMode _activeMode;
  bool _isConnected = false;
  bool _micMuted = false;
  late bool _cameraOff;
  bool _speakerOn = true;
  CameraPosition _cameraPosition = CameraPosition.front;
  int _elapsedSeconds = 0;
  String _statusLabel = 'Connecting to LiveKit...';
  String? _infoMessage;

  @override
  void initState() {
    super.initState();
    _activeMode = widget.mode;
    _cameraOff = widget.mode == LiveKitCallMode.audio;
    _connectToLiveKit();
  }

  @override
  void dispose() {
    _callTimer?.cancel();
    _listener?.dispose();
    _room?.removeListener(_onRoomChanged);
    _room?.disconnect();
    _room?.dispose();
    super.dispose();
  }

  void _onRoomChanged() {
    if (mounted) setState(() {});
  }

  Future<void> _connectToLiveKit() async {
    try {
      final response = await http.post(
        Uri.parse('$_apiBaseUrl/api/livekit/token'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({
          'roomName': widget.roomName,
          'participantName': widget.participantName,
          'participantIdentity': widget.participantIdentity,
          'callType': _activeMode == LiveKitCallMode.video ? 'video' : 'audio',
        }),
      );

      final data = jsonDecode(response.body) as Map<String, dynamic>;
      if (!mounted) return;

      if (data['configured'] != true ||
          data['token'] == null ||
          data['wsUrl'] == null) {
        setState(() {
          _statusLabel = 'LiveKit server awaiting credentials';
          _infoMessage = (data['message'] as String?) ??
              'Configure LIVEKIT_URL, LIVEKIT_API_KEY, and LIVEKIT_API_SECRET on your backend server to start real-time partner calls.';
        });
        return;
      }

      final room = Room(
        roomOptions: const RoomOptions(
          adaptiveStream: true,
          dynacast: true,
        ),
      );
      _room = room;
      room.addListener(_onRoomChanged);
      _listener = room.createListener();
      _listener!
        ..on<ParticipantConnectedEvent>((_) {
          if (!mounted) return;
          setState(() => _statusLabel = 'Connected');
        })
        ..on<ParticipantDisconnectedEvent>((_) {
          if (!mounted) return;
          if (room.remoteParticipants.isEmpty) {
            setState(() => _statusLabel = '${widget.partnerName} left the call');
          }
        })
        ..on<RoomDisconnectedEvent>((_) {
          if (!mounted) return;
          setState(() {
            _isConnected = false;
            _statusLabel = 'Call ended';
          });
        });

      await room.connect(data['wsUrl'] as String, data['token'] as String);
      if (!mounted) return;

      await room.localParticipant?.setMicrophoneEnabled(true);
      if (_activeMode == LiveKitCallMode.video) {
        await room.localParticipant?.setCameraEnabled(true);
      }
      if (!kIsWeb) {
        try {
          await room.setSpeakerOn(_speakerOn);
        } catch (_) {}
      }

      _callTimer = Timer.periodic(const Duration(seconds: 1), (_) {
        if (mounted) {
          setState(() => _elapsedSeconds++);
        }
      });

      setState(() {
        _isConnected = true;
        _statusLabel = room.remoteParticipants.isNotEmpty
            ? 'Connected'
            : 'Waiting for ${widget.partnerName}...';
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _statusLabel = 'Connection unavailable';
        _infoMessage =
            'Unable to reach token server at $_apiBaseUrl/api/livekit/token ($e)';
      });
    }
  }

  VideoTrack? _remoteVideoTrack() {
    final participants = _room?.remoteParticipants.values;
    if (participants == null) return null;
    for (final p in participants) {
      for (final pub in p.videoTrackPublications) {
        if (pub.track is VideoTrack && !pub.muted) {
          return pub.track as VideoTrack;
        }
      }
    }
    return null;
  }

  VideoTrack? _localVideoTrack() {
    final pubs = _room?.localParticipant?.videoTrackPublications;
    if (pubs == null) return null;
    for (final pub in pubs) {
      if (pub.track is VideoTrack && !pub.muted) {
        return pub.track as VideoTrack;
      }
    }
    return null;
  }

  String _formatDuration(int secs) {
    final m = (secs ~/ 60).toString().padLeft(2, '0');
    final s = (secs % 60).toString().padLeft(2, '0');
    return '$m:$s';
  }

  Future<void> _toggleMic() async {
    final next = !_micMuted;
    setState(() => _micMuted = next);
    await _room?.localParticipant?.setMicrophoneEnabled(!next);
  }

  Future<void> _toggleCamera() async {
    final nextOff = !_cameraOff;
    setState(() {
      _cameraOff = nextOff;
      _activeMode = nextOff ? LiveKitCallMode.audio : LiveKitCallMode.video;
    });
    await _room?.localParticipant?.setCameraEnabled(!nextOff);
  }

  Future<void> _switchCamera() async {
    final next = _cameraPosition == CameraPosition.front
        ? CameraPosition.back
        : CameraPosition.front;
    setState(() => _cameraPosition = next);
    final track = _localVideoTrack();
    if (track is LocalVideoTrack) {
      await track.setCameraPosition(next);
    }
  }

  Future<void> _toggleSpeaker() async {
    final next = !_speakerOn;
    setState(() => _speakerOn = next);
    if (!kIsWeb) {
      try {
        await _room?.setSpeakerOn(next);
      } catch (_) {}
    }
  }

  Future<void> _endCall() async {
    _callTimer?.cancel();
    await _room?.disconnect();
    if (!mounted) return;
    final prefix =
        _activeMode == LiveKitCallMode.video ? '📹 Video call' : '📞 Voice call';
    final summary = _elapsedSeconds > 0
        ? '$prefix (${_formatDuration(_elapsedSeconds)})'
        : '$prefix ended';
    Navigator.of(context).pop(summary);
  }

  @override
  Widget build(BuildContext context) {
    final remoteTrack = _remoteVideoTrack();
    final localTrack = _localVideoTrack();

    return Scaffold(
      backgroundColor: const Color(0xFF1A1A2E),
      body: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 12),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                    decoration: BoxDecoration(
                      color: Colors.white.withOpacity(0.12),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Row(
                      children: [
                        const Icon(Icons.podcasts,
                            color: AppTheme.primary, size: 15),
                        const SizedBox(width: 6),
                        Text(
                          'LiveKit ${_activeMode == LiveKitCallMode.video ? 'Video' : 'Voice'}',
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 12,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ],
                    ),
                  ),
                  if (_isConnected)
                    Text(
                      _formatDuration(_elapsedSeconds),
                      style: const TextStyle(
                        color: Colors.white70,
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                ],
              ),
            ),
            Expanded(
              child: Stack(
                children: [
                  if (_activeMode == LiveKitCallMode.video &&
                      remoteTrack != null)
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 16),
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(24),
                        child: VideoTrackRenderer(
                          remoteTrack,
                          fit: VideoViewFit.cover,
                        ),
                      ),
                    )
                  else
                    Center(
                      child: Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 24),
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            CircleAvatar(
                              radius: 52,
                              backgroundColor: AppTheme.primary,
                              child: CircleAvatar(
                                radius: 48,
                                backgroundImage:
                                    NetworkImage(widget.partnerAvatarUrl),
                                onBackgroundImageError: (_, __) {},
                              ),
                            ),
                            const SizedBox(height: 16),
                            Text(
                              widget.partnerName,
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 22,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                            const SizedBox(height: 6),
                            Text(
                              _statusLabel,
                              style: const TextStyle(
                                color: Colors.white70,
                                fontSize: 13.5,
                              ),
                            ),
                            if (_infoMessage != null) ...[
                              const SizedBox(height: 16),
                              Container(
                                padding: const EdgeInsets.all(14),
                                decoration: BoxDecoration(
                                  color: Colors.white.withOpacity(0.10),
                                  borderRadius: BorderRadius.circular(16),
                                ),
                                child: Text(
                                  _infoMessage!,
                                  textAlign: TextAlign.center,
                                  style: const TextStyle(
                                    color: Colors.white70,
                                    fontSize: 12,
                                  ),
                                ),
                              ),
                            ],
                          ],
                        ),
                      ),
                    ),
                  if (!_cameraOff && localTrack != null)
                    Positioned(
                      right: 24,
                      bottom: 16,
                      width: 112,
                      height: 158,
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(18),
                        child: VideoTrackRenderer(
                          localTrack,
                          fit: VideoViewFit.cover,
                        ),
                      ),
                    ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 14, 20, 28),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: [
                  _CallBtn(
                    icon: _micMuted ? Icons.mic_off : Icons.mic,
                    active: _micMuted,
                    onTap: _toggleMic,
                  ),
                  _CallBtn(
                    icon: _cameraOff ? Icons.videocam_off : Icons.videocam,
                    active: !_cameraOff,
                    activeColor: AppTheme.secondary,
                    onTap: _toggleCamera,
                  ),
                  if (!_cameraOff)
                    _CallBtn(
                      icon: Icons.cameraswitch,
                      onTap: _switchCamera,
                    ),
                  if (!kIsWeb)
                    _CallBtn(
                      icon: _speakerOn ? Icons.volume_up : Icons.hearing,
                      active: _speakerOn,
                      onTap: _toggleSpeaker,
                    ),
                  InkWell(
                    onTap: _endCall,
                    borderRadius: BorderRadius.circular(32),
                    child: Container(
                      width: 58,
                      height: 58,
                      decoration: const BoxDecoration(
                        color: AppTheme.danger,
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(Icons.call_end,
                          color: Colors.white, size: 26),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _CallBtn extends StatelessWidget {
  final IconData icon;
  final bool active;
  final Color activeColor;
  final VoidCallback onTap;

  const _CallBtn({
    required this.icon,
    this.active = false,
    this.activeColor = Colors.white,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final isWhite = active && activeColor == Colors.white;
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(28),
      child: Container(
        width: 50,
        height: 50,
        decoration: BoxDecoration(
          color: active ? activeColor : Colors.white.withOpacity(0.16),
          shape: BoxShape.circle,
        ),
        child: Icon(
          icon,
          color: isWhite ? AppTheme.textPrimary : Colors.white,
          size: 22,
        ),
      ),
    );
  }
}
