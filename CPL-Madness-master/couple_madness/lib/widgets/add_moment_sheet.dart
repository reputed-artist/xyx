import 'dart:typed_data';
import 'dart:ui' as ui;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:image_picker/image_picker.dart';
import '../models/app_models.dart';
import '../theme/app_theme.dart';
import 'moment_video_player.dart';

class AddMomentSheet extends StatefulWidget {
  final List<PlanItem> plans;
  final List<ChallengeItem> challenges;
  final List<LifeGoalItem> goals;
  final PartnerRole activeRole;
  final MomentItem? initialMoment;
  final void Function({
    required String text,
    Uint8List? imageBytes,
    List<Uint8List> imageBytesList,
    String? imageUrl,
    List<String> imageUrls,
    String? videoPath,
    String? videoName,
    LinkedActivityType? linkedType,
    String? linkedId,
    String? linkedTitle,
    ProofStatus? proofStatus,
    PartnerRole? proofSubmittedBy,
    String? proofTimestamp,
    String? proofLocation,
  }) onShare;

  const AddMomentSheet({
    super.key,
    required this.plans,
    required this.challenges,
    required this.goals,
    required this.activeRole,
    this.initialMoment,
    required this.onShare,
  });

  @override
  State<AddMomentSheet> createState() => _AddMomentSheetState();
}

class _DraftImage {
  final String id;
  final Uint8List? originalBytes;
  final Uint8List? editedBytes;
  final String? imageUrl;
  final double brightness;
  final double contrast;
  final String filter;
  final String cropRatio;
  final Rect customCrop;

  const _DraftImage({
    required this.id,
    this.originalBytes,
    this.editedBytes,
    this.imageUrl,
    this.brightness = 100,
    this.contrast = 100,
    this.filter = 'None',
    this.cropRatio = 'Original',
    this.customCrop = const Rect.fromLTWH(0.06, 0.06, 0.88, 0.88),
  });

  _DraftImage copyWith({
    Uint8List? originalBytes,
    Uint8List? editedBytes,
    double? brightness,
    double? contrast,
    String? filter,
    String? cropRatio,
    Rect? customCrop,
  }) {
    return _DraftImage(
      id: id,
      originalBytes: originalBytes ?? this.originalBytes,
      editedBytes: editedBytes ?? this.editedBytes,
      imageUrl: imageUrl,
      brightness: brightness ?? this.brightness,
      contrast: contrast ?? this.contrast,
      filter: filter ?? this.filter,
      cropRatio: cropRatio ?? this.cropRatio,
      customCrop: customCrop ?? this.customCrop,
    );
  }
}

class _AddMomentSheetState extends State<AddMomentSheet> {
  final _textController = TextEditingController();
  final _locationController = TextEditingController();
  final ImagePicker _picker = ImagePicker();

  static const int _maxImages = 8;
  final List<_DraftImage> _images = [];
  String? _videoPath;
  String? _videoName;
  _DraftImage? _editingDraft;
  String? _editingExistingId;
  double _editingNaturalRatio = 1.0;
  String _activeEditTool = 'crop';
  bool _isRendering = false;
  String? _selectedLinkedValue;

  List<({String value, LinkedActivityType type, String id, String title, String label})>
      get _linkOptions {
    final items =
        <({String value, LinkedActivityType type, String id, String title, String label})>[];
    for (final p in widget.plans.where((p) => !p.isRequest)) {
      items.add((
        value: 'plan:${p.id}',
        type: LinkedActivityType.plan,
        id: p.id,
        title: p.title,
        label: 'Plan · ${p.title}',
      ));
    }
    for (final c in widget.challenges.where((c) =>
        c.status == ChallengeStatus.accepted ||
        c.status == ChallengeStatus.proofSubmitted)) {
      items.add((
        value: 'challenge:${c.id}',
        type: LinkedActivityType.challenge,
        id: c.id,
        title: c.title,
        label: 'Challenge · ${c.title}',
      ));
    }
    for (final g in widget.goals.where((g) => g.status != LifeGoalStatus.achieved)) {
      items.add((
        value: 'goal:${g.id}',
        type: LinkedActivityType.goal,
        id: g.id,
        title: g.title,
        label: 'Goal · ${g.title}',
      ));
    }
    final init = widget.initialMoment;
    if (init != null && init.linkedType != null && init.linkedId != null) {
      final key = '${init.linkedType!.name}:${init.linkedId}';
      if (!items.any((o) => o.value == key)) {
        final typeLabel = init.linkedType == LinkedActivityType.plan
            ? 'Plan'
            : init.linkedType == LinkedActivityType.challenge
                ? 'Challenge'
                : 'Goal';
        final title = init.linkedTitle ?? 'Activity';
        items.add((
          value: key,
          type: init.linkedType!,
          id: init.linkedId!,
          title: title,
          label: '$typeLabel · $title',
        ));
      }
    }
    return items;
  }

  @override
  void initState() {
    super.initState();
    final init = widget.initialMoment;
    if (init != null) {
      _textController.text = init.text;
      _locationController.text = init.proofLocation ?? '';
      if (init.linkedType != null && init.linkedId != null) {
        _selectedLinkedValue = '${init.linkedType!.name}:${init.linkedId}';
      }

      final urls = init.imageUrls.isNotEmpty
          ? init.imageUrls
          : (init.imageUrl != null && init.imageUrl!.isNotEmpty
              ? [init.imageUrl!]
              : <String>[]);
      for (int i = 0; i < urls.length; i++) {
        _images.add(_DraftImage(
          id: 'init-url-$i',
          imageUrl: urls[i],
        ));
      }

      final bytesList = init.imageBytesList.isNotEmpty
          ? init.imageBytesList
          : (init.imageBytes != null ? [init.imageBytes!] : <Uint8List>[]);
      for (int i = 0; i < bytesList.length; i++) {
        _images.add(_DraftImage(
          id: 'init-bytes-$i',
          originalBytes: bytesList[i],
          editedBytes: bytesList[i],
        ));
      }
      _videoPath = init.videoPath;
      _videoName = init.videoName;
    }
    _textController.addListener(() {
      if (mounted) setState(() {});
    });
  }

  @override
  void dispose() {
    _textController.dispose();
    _locationController.dispose();
    super.dispose();
  }

  static const List<({String value, String label})> _filterOptions = [
    (value: 'None', label: 'original'),
    (value: 'Warm', label: 'warm'),
    (value: 'Cool', label: 'cool'),
    (value: 'Vivid', label: 'vivid'),
    (value: 'Rose', label: 'rose'),
    (value: 'Vintage', label: 'vintage'),
    (value: 'Fade', label: 'fade'),
    (value: 'Mono', label: 'mono'),
  ];

  List<double> _buildColorMatrix(double brightness, double contrast, String filter) {
    double extraContrast = 1.0;
    double extraLift = 0.0;
    double saturation = 1.0;
    double rScale = 1.0;
    double gScale = 1.0;
    double bScale = 1.0;
    double sepiaAmount = 0.0;

    if (filter == 'Warm') {
      saturation = 1.30;
      rScale = 1.14;
      gScale = 1.02;
      bScale = 0.84;
    } else if (filter == 'Cool') {
      saturation = 1.12;
      rScale = 0.88;
      gScale = 1.02;
      bScale = 1.16;
    } else if (filter == 'Vivid') {
      saturation = 1.55;
      extraContrast = 1.08;
    } else if (filter == 'Rose') {
      saturation = 1.25;
      rScale = 1.14;
      gScale = 0.94;
      bScale = 1.06;
    } else if (filter == 'Vintage') {
      saturation = 0.85;
      extraContrast = 0.94;
      extraLift = 8.0;
      sepiaAmount = 0.45;
    } else if (filter == 'Fade') {
      saturation = 0.80;
      extraContrast = 0.84;
      extraLift = 18.0;
    } else if (filter == 'Mono') {
      saturation = 0.0;
    }

    final double c = (contrast / 100.0) * extraContrast;
    final double bOffset = ((brightness - 100.0) / 100.0) * 128.0 + extraLift;
    final double t = 128.0 * (1.0 - c) + bOffset;

    final double invSat = 1.0 - saturation;
    final double lr = 0.299 * invSat;
    final double lg = 0.587 * invSat;
    final double lb = 0.114 * invSat;

    double rR = (lr + saturation) * rScale;
    double rG = lg * rScale;
    double rB = lb * rScale;

    double gR = lr * gScale;
    double gG = (lg + saturation) * gScale;
    double gB = lb * gScale;

    double bR = lr * bScale;
    double bG = lg * bScale;
    double bB = (lb + saturation) * bScale;

    if (sepiaAmount > 0.0) {
      final keep = 1.0 - sepiaAmount;
      final nRR = keep * rR + sepiaAmount * 0.393;
      final nRG = keep * rG + sepiaAmount * 0.769;
      final nRB = keep * rB + sepiaAmount * 0.189;

      final nGR = keep * gR + sepiaAmount * 0.349;
      final nGG = keep * gG + sepiaAmount * 0.686;
      final nGB = keep * gB + sepiaAmount * 0.168;

      final nBR = keep * bR + sepiaAmount * 0.272;
      final nBG = keep * bG + sepiaAmount * 0.534;
      final nBB = keep * bB + sepiaAmount * 0.131;

      rR = nRR;
      rG = nRG;
      rB = nRB;
      gR = nGR;
      gG = nGG;
      gB = nGB;
      bR = nBR;
      bG = nBG;
      bB = nBB;
    }

    return <double>[
      rR * c, rG * c, rB * c, 0, t,
      gR * c, gG * c, gB * c, 0, t,
      bR * c, bG * c, bB * c, 0, t,
      0, 0, 0, 1, 0,
    ];
  }

  Future<Uint8List> _renderTransformedBytes(_DraftImage draft) async {
    final raw = draft.originalBytes;
    if (raw == null) return Uint8List(0);
    try {
      final codec = await ui.instantiateImageCodec(raw);
      final frame = await codec.getNextFrame();
      final img = frame.image;

      double sx = 0;
      double sy = 0;
      double sw = img.width.toDouble();
      double sh = img.height.toDouble();

      if (draft.cropRatio == 'Custom') {
        final c = draft.customCrop;
        sx = (c.left * img.width).clamp(0.0, img.width.toDouble() - 1);
        sy = (c.top * img.height).clamp(0.0, img.height.toDouble() - 1);
        sw = (c.width * img.width).clamp(1.0, img.width.toDouble() - sx);
        sh = (c.height * img.height).clamp(1.0, img.height.toDouble() - sy);
      } else if (draft.cropRatio != 'Original') {
        final targetAspect = draft.cropRatio == 'Square'
            ? 1.0
            : draft.cropRatio == '16:9'
                ? 16.0 / 9.0
                : 4.0 / 5.0;
        final currentAspect = sw / sh;
        if (currentAspect > targetAspect) {
          final newW = sh * targetAspect;
          sx = (sw - newW) / 2;
          sw = newW;
        } else {
          final newH = sw / targetAspect;
          sy = (sh - newH) / 2;
          sh = newH;
        }
      }

      const maxDim = 960.0;
      final double scale =
          (maxDim / (sw > sh ? sw : sh)).clamp(0.0, 1.0).toDouble();
      final int outW = (sw * scale).round().clamp(1, 2000).toInt();
      final int outH = (sh * scale).round().clamp(1, 2000).toInt();

      final recorder = ui.PictureRecorder();
      final canvas = Canvas(recorder);
      final paint = Paint()
        ..colorFilter = ColorFilter.matrix(
          _buildColorMatrix(draft.brightness, draft.contrast, draft.filter),
        );

      canvas.drawImageRect(
        img,
        Rect.fromLTWH(sx, sy, sw, sh),
        Rect.fromLTWH(0, 0, outW.toDouble(), outH.toDouble()),
        paint,
      );

      final picture = recorder.endRecording();
      final outImg = await picture.toImage(outW, outH);
      final byteData = await outImg.toByteData(format: ui.ImageByteFormat.png);
      return byteData?.buffer.asUint8List() ?? raw;
    } catch (_) {
      return raw;
    }
  }

  Future<void> _startEditingDraft(_DraftImage draft, {String? existingId}) async {
    double ratio = 1.0;
    if (draft.originalBytes != null) {
      try {
        final codec = await ui.instantiateImageCodec(draft.originalBytes!);
        final frame = await codec.getNextFrame();
        if (frame.image.width > 0 && frame.image.height > 0) {
          ratio = frame.image.width / frame.image.height;
        }
      } catch (_) {}
    }
    if (!mounted) return;
    setState(() {
      _editingExistingId = existingId;
      _editingNaturalRatio = ratio;
      _activeEditTool = 'crop';
      _editingDraft = draft;
    });
  }

  void _updateCustomCrop(
    _DraftImage draft,
    String handle,
    Offset delta,
    Size boxSize,
  ) {
    if (boxSize.width <= 0 || boxSize.height <= 0) return;
    const double minSize = 0.16;
    final dx = delta.dx / boxSize.width;
    final dy = delta.dy / boxSize.height;

    final c = draft.customCrop;
    double l = c.left;
    double t = c.top;
    double r = c.right;
    double b = c.bottom;

    if (handle == 'move') {
      final w = c.width;
      final h = c.height;
      l = (l + dx).clamp(0.0, 1.0 - w).toDouble();
      t = (t + dy).clamp(0.0, 1.0 - h).toDouble();
      r = l + w;
      b = t + h;
    } else {
      if (handle.contains('w')) {
        l = (l + dx).clamp(0.0, r - minSize).toDouble();
      }
      if (handle.contains('e')) {
        r = (r + dx).clamp(l + minSize, 1.0).toDouble();
      }
      if (handle.contains('n')) {
        t = (t + dy).clamp(0.0, b - minSize).toDouble();
      }
      if (handle.contains('s')) {
        b = (b + dy).clamp(t + minSize, 1.0).toDouble();
      }
    }

    setState(() {
      _editingDraft = draft.copyWith(customCrop: Rect.fromLTRB(l, t, r, b));
    });
  }

  bool _isVideoXFile(XFile f) {
    final mime = f.mimeType?.toLowerCase() ?? '';
    if (mime.startsWith('video/')) return true;
    final candidate = (f.name.isNotEmpty ? f.name : f.path).toLowerCase();
    return candidate.endsWith('.mp4') ||
        candidate.endsWith('.mov') ||
        candidate.endsWith('.m4v') ||
        candidate.endsWith('.webm') ||
        candidate.endsWith('.avi') ||
        candidate.endsWith('.mkv') ||
        candidate.endsWith('.3gp') ||
        candidate.endsWith('.ogv');
  }

  Future<void> _pickPhoto(ImageSource source) async {
    if (_videoPath != null || (_videoName != null && _videoName!.isNotEmpty)) {
      return;
    }
    final remaining = _maxImages - _images.length;
    if (remaining <= 0) return;

    try {
      if (source == ImageSource.gallery) {
        final List<XFile> pickedFiles;
        if (_images.isEmpty) {
          pickedFiles = await _picker.pickMultipleMedia(
            maxWidth: 1200,
            imageQuality: 85,
            limit: remaining,
          );
        } else if (remaining >= 2) {
          pickedFiles = await _picker.pickMultiImage(
            maxWidth: 1200,
            imageQuality: 85,
            limit: remaining,
          );
        } else {
          final single = await _picker.pickImage(
            source: ImageSource.gallery,
            maxWidth: 1200,
            imageQuality: 85,
          );
          pickedFiles = single != null ? [single] : [];
        }

        if (pickedFiles.isEmpty) return;

        final videoFiles = pickedFiles.where(_isVideoXFile).toList();
        final imageFiles = pickedFiles.where((f) => !_isVideoXFile(f)).toList();

        if (videoFiles.isNotEmpty && _images.isEmpty) {
          if (videoFiles.length > 1 || imageFiles.isNotEmpty) {
            if (mounted) {
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text('Only 1 video is allowed per moment.'),
                  duration: Duration(seconds: 2),
                ),
              );
            }
          }
          final chosenVideo = videoFiles.first;
          if (!mounted) return;
          setState(() {
            _videoPath = chosenVideo.path;
            _videoName =
                chosenVideo.name.isNotEmpty ? chosenVideo.name : 'Video clip';
            _images.clear();
            _editingDraft = null;
            _editingExistingId = null;
          });
          return;
        }

        final capped = imageFiles.take(remaining).toList();
        if (capped.isEmpty) return;

        if (capped.length == 1 && _images.isEmpty) {
          final bytes = await capped.first.readAsBytes();
          if (!mounted) return;
          setState(() {
            _videoPath = null;
            _videoName = null;
          });
          await _startEditingDraft(
            _DraftImage(
              id: 'img-${DateTime.now().millisecondsSinceEpoch}',
              originalBytes: bytes,
              editedBytes: bytes,
            ),
          );
          return;
        }

        final added = <_DraftImage>[];
        final baseTime = DateTime.now().millisecondsSinceEpoch;
        for (int i = 0; i < capped.length; i++) {
          final bytes = await capped[i].readAsBytes();
          added.add(
            _DraftImage(
              id: 'img-$baseTime-$i',
              originalBytes: bytes,
              editedBytes: bytes,
            ),
          );
        }
        if (!mounted) return;
        setState(() {
          _videoPath = null;
          _videoName = null;
          _images.addAll(added);
        });
        return;
      }

      final file = await _picker.pickImage(
          source: source, maxWidth: 1200, imageQuality: 85);
      if (file == null) return;
      final bytes = await file.readAsBytes();
      if (!mounted) return;
      setState(() {
        _videoPath = null;
        _videoName = null;
      });
      await _startEditingDraft(
        _DraftImage(
          id: 'img-${DateTime.now().millisecondsSinceEpoch}',
          originalBytes: bytes,
          editedBytes: bytes,
        ),
      );
    } catch (_) {
      // Ignore picker cancellation or unsupported source on web
    }
  }

  Future<void> _showPickSourceDialog() async {
    final choice = await showDialog<ImageSource>(
      context: context,
      builder: (ctx) => SimpleDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: const Text(
          'Select Another Image',
          style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
        ),
        children: [
          SimpleDialogOption(
            onPressed: () => Navigator.of(ctx).pop(ImageSource.gallery),
            child: const Row(
              children: [
                Icon(Icons.photo_library_outlined, color: AppTheme.secondary),
                SizedBox(width: 10),
                Text('Gallery'),
              ],
            ),
          ),
          SimpleDialogOption(
            onPressed: () => Navigator.of(ctx).pop(ImageSource.camera),
            child: const Row(
              children: [
                Icon(Icons.camera_alt_outlined, color: AppTheme.primary),
                SizedBox(width: 10),
                Text('Camera'),
              ],
            ),
          ),
        ],
      ),
    );
    if (choice != null) {
      await _pickPhoto(choice);
    }
  }

  Future<void> _handleProceedEdit() async {
    final draft = _editingDraft;
    if (draft == null || _isRendering) return;
    setState(() => _isRendering = true);
    final rendered = await _renderTransformedBytes(draft);
    if (!mounted) return;
    final finalized = draft.copyWith(editedBytes: rendered);

    setState(() {
      if (_editingExistingId != null) {
        final idx = _images.indexWhere((i) => i.id == _editingExistingId);
        if (idx != -1) {
          _images[idx] = finalized;
        }
      } else {
        _images.add(finalized);
      }
      _editingDraft = null;
      _editingExistingId = null;
      _isRendering = false;
    });
  }

  void _submit() {
    final caption = _textController.text.trim();
    final hasVideo =
        _videoPath != null || (_videoName != null && _videoName!.isNotEmpty);
    if (caption.isEmpty && _images.isEmpty && !hasVideo) return;

    final selected =
        _linkOptions.where((o) => o.value == _selectedLinkedValue).toList();
    final link = selected.isNotEmpty ? selected.first : null;

    final now = TimeOfDay.now();
    final stamp =
        'Today, ${now.hourOfPeriod == 0 ? 12 : now.hourOfPeriod}:${now.minute.toString().padLeft(2, '0')} ${now.period == DayPeriod.am ? 'AM' : 'PM'}';

    final bytesList = _images
        .map((i) => i.editedBytes)
        .whereType<Uint8List>()
        .toList();
    final urlsList = _images
        .map((i) => i.imageUrl)
        .whereType<String>()
        .where((u) => u.isNotEmpty)
        .toList();

    final init = widget.initialMoment;
    final sameLink = init != null &&
        link != null &&
        init.linkedType == link.type &&
        init.linkedId == link.id;

    widget.onShare(
      text: caption.isEmpty && link != null
          ? 'Completed our activity together! 📸'
          : caption,
      imageBytes: bytesList.isNotEmpty ? bytesList.first : null,
      imageBytesList: bytesList,
      imageUrl: urlsList.isNotEmpty ? urlsList.first : null,
      imageUrls: urlsList,
      videoPath: _videoPath,
      videoName: _videoName,
      linkedType: link?.type,
      linkedId: link?.id,
      linkedTitle: link?.title,
      proofStatus: link != null
          ? (sameLink && init.proofStatus != null
              ? init.proofStatus
              : ProofStatus.pendingVerification)
          : null,
      proofSubmittedBy: link != null
          ? (sameLink && init.proofSubmittedBy != null
              ? init.proofSubmittedBy
              : widget.activeRole)
          : null,
      proofTimestamp: link != null
          ? (sameLink && init.proofTimestamp != null
              ? init.proofTimestamp
              : stamp)
          : null,
      proofLocation: link != null
          ? (_locationController.text.trim().isEmpty
              ? 'Checked in together'
              : _locationController.text.trim())
          : null,
    );
    Navigator.of(context).pop();
  }

  Widget _buildEditorView(BuildContext context, _DraftImage draft) {
    final matrix =
        _buildColorMatrix(draft.brightness, draft.contrast, draft.filter);
    final isCustomCropActive =
        draft.cropRatio == 'Custom' && _activeEditTool == 'crop';
    final customRect = draft.customCrop;
    final double targetRatio = isCustomCropActive
        ? _editingNaturalRatio
        : draft.cropRatio == 'Custom'
            ? (customRect.width * _editingNaturalRatio) /
                (customRect.height > 0.01 ? customRect.height : 0.01)
            : draft.cropRatio == 'Square'
                ? 1.0
                : draft.cropRatio == '4:5'
                    ? 4.0 / 5.0
                    : draft.cropRatio == '16:9'
                        ? 16.0 / 9.0
                        : _editingNaturalRatio;

    Widget buildRawImage({BoxFit fit = BoxFit.cover}) {
      return ColorFiltered(
        colorFilter: ColorFilter.matrix(matrix),
        child: draft.originalBytes != null
            ? Image.memory(draft.originalBytes!, fit: fit)
            : Image.network(draft.imageUrl ?? '', fit: fit),
      );
    }

    return Container(
      decoration: BoxDecoration(
        color: Colors.black,
        borderRadius: BorderRadius.circular(28),
      ),
      padding: const EdgeInsets.fromLTRB(18, 16, 18, 20),
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text(
                  'Edit photo',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w700,
                    color: Colors.white,
                  ),
                ),
                Material(
                  color: Colors.white.withOpacity(0.12),
                  shape: const CircleBorder(),
                  child: InkWell(
                    onTap: () => setState(() {
                      _editingDraft = null;
                      _editingExistingId = null;
                    }),
                    customBorder: const CircleBorder(),
                    child: const SizedBox(
                      width: 32,
                      height: 32,
                      child: Icon(Icons.close,
                          color: Colors.white70, size: 17),
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            SizedBox(
              height: 240,
              width: double.infinity,
              child: Center(
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(16),
                  child: AspectRatio(
                    aspectRatio: targetRatio,
                    child: isCustomCropActive
                        ? LayoutBuilder(
                            builder: (_, constraints) {
                              final boxSize = constraints.biggest;
                              final l = customRect.left * boxSize.width;
                              final t = customRect.top * boxSize.height;
                              final w = customRect.width * boxSize.width;
                              final h = customRect.height * boxSize.height;
                              final r = l + w;
                              final b = t + h;

                              Widget cornerCutter({
                                required String handle,
                                required double? left,
                                required double? top,
                                required double? right,
                                required double? bottom,
                                required Border border,
                                required Alignment alignment,
                              }) {
                                return Positioned(
                                  left: left,
                                  top: top,
                                  right: right,
                                  bottom: bottom,
                                  child: GestureDetector(
                                    behavior: HitTestBehavior.opaque,
                                    onPanUpdate: (d) => _updateCustomCrop(
                                      draft,
                                      handle,
                                      d.delta,
                                      boxSize,
                                    ),
                                    child: Container(
                                      width: 26,
                                      height: 26,
                                      alignment: alignment,
                                      padding: const EdgeInsets.all(6),
                                      child: Container(
                                        width: 14,
                                        height: 14,
                                        decoration: BoxDecoration(border: border),
                                      ),
                                    ),
                                  ),
                                );
                              }

                              return Stack(
                                fit: StackFit.expand,
                                children: [
                                  buildRawImage(),
                                  Positioned(
                                    left: 0,
                                    right: 0,
                                    top: 0,
                                    height: t,
                                    child: IgnorePointer(
                                      child: Container(
                                          color: Colors.black.withOpacity(0.55)),
                                    ),
                                  ),
                                  Positioned(
                                    left: 0,
                                    right: 0,
                                    top: b,
                                    bottom: 0,
                                    child: IgnorePointer(
                                      child: Container(
                                          color: Colors.black.withOpacity(0.55)),
                                    ),
                                  ),
                                  Positioned(
                                    left: 0,
                                    top: t,
                                    width: l,
                                    height: h,
                                    child: IgnorePointer(
                                      child: Container(
                                          color: Colors.black.withOpacity(0.55)),
                                    ),
                                  ),
                                  Positioned(
                                    left: r,
                                    right: 0,
                                    top: t,
                                    height: h,
                                    child: IgnorePointer(
                                      child: Container(
                                          color: Colors.black.withOpacity(0.55)),
                                    ),
                                  ),
                                  Positioned(
                                    left: l,
                                    top: t,
                                    width: w,
                                    height: h,
                                    child: GestureDetector(
                                      behavior: HitTestBehavior.opaque,
                                      onPanUpdate: (d) => _updateCustomCrop(
                                        draft,
                                        'move',
                                        d.delta,
                                        boxSize,
                                      ),
                                      child: Container(
                                        decoration: BoxDecoration(
                                          border: Border.all(
                                              color: Colors.white, width: 1.5),
                                        ),
                                        child: Stack(
                                          children: [
                                            Positioned(
                                              left: w / 3,
                                              top: 0,
                                              bottom: 0,
                                              child: Container(
                                                  width: 0.75,
                                                  color: Colors.white24),
                                            ),
                                            Positioned(
                                              left: (w * 2) / 3,
                                              top: 0,
                                              bottom: 0,
                                              child: Container(
                                                  width: 0.75,
                                                  color: Colors.white24),
                                            ),
                                            Positioned(
                                              top: h / 3,
                                              left: 0,
                                              right: 0,
                                              child: Container(
                                                  height: 0.75,
                                                  color: Colors.white24),
                                            ),
                                            Positioned(
                                              top: (h * 2) / 3,
                                              left: 0,
                                              right: 0,
                                              child: Container(
                                                  height: 0.75,
                                                  color: Colors.white24),
                                            ),
                                          ],
                                        ),
                                      ),
                                    ),
                                  ),
                                  // Corner cutters
                                  cornerCutter(
                                    handle: 'nw',
                                    left: (l - 8).clamp(0.0, boxSize.width - 26),
                                    top: (t - 8).clamp(0.0, boxSize.height - 26),
                                    right: null,
                                    bottom: null,
                                    alignment: Alignment.topLeft,
                                    border: const Border(
                                      top: BorderSide(color: Colors.white, width: 3),
                                      left: BorderSide(color: Colors.white, width: 3),
                                    ),
                                  ),
                                  cornerCutter(
                                    handle: 'ne',
                                    left: (r - 18).clamp(0.0, boxSize.width - 26),
                                    top: (t - 8).clamp(0.0, boxSize.height - 26),
                                    right: null,
                                    bottom: null,
                                    alignment: Alignment.topRight,
                                    border: const Border(
                                      top: BorderSide(color: Colors.white, width: 3),
                                      right: BorderSide(color: Colors.white, width: 3),
                                    ),
                                  ),
                                  cornerCutter(
                                    handle: 'sw',
                                    left: (l - 8).clamp(0.0, boxSize.width - 26),
                                    top: (b - 18).clamp(0.0, boxSize.height - 26),
                                    right: null,
                                    bottom: null,
                                    alignment: Alignment.bottomLeft,
                                    border: const Border(
                                      bottom: BorderSide(color: Colors.white, width: 3),
                                      left: BorderSide(color: Colors.white, width: 3),
                                    ),
                                  ),
                                  cornerCutter(
                                    handle: 'se',
                                    left: (r - 18).clamp(0.0, boxSize.width - 26),
                                    top: (b - 18).clamp(0.0, boxSize.height - 26),
                                    right: null,
                                    bottom: null,
                                    alignment: Alignment.bottomRight,
                                    border: const Border(
                                      bottom: BorderSide(color: Colors.white, width: 3),
                                      right: BorderSide(color: Colors.white, width: 3),
                                    ),
                                  ),
                                  // Edge cutters
                                  Positioned(
                                    left: (l + w / 2 - 18)
                                        .clamp(0.0, (boxSize.width - 36).clamp(0.0, boxSize.width)),
                                    top: (t - 8).clamp(0.0, boxSize.height - 18),
                                    child: GestureDetector(
                                      behavior: HitTestBehavior.opaque,
                                      onPanUpdate: (d) => _updateCustomCrop(
                                          draft, 'n', d.delta, boxSize),
                                      child: Container(
                                        width: 36,
                                        height: 18,
                                        alignment: Alignment.center,
                                        child: Container(
                                          width: 20,
                                          height: 3,
                                          decoration: BoxDecoration(
                                            color: Colors.white,
                                            borderRadius: BorderRadius.circular(2),
                                          ),
                                        ),
                                      ),
                                    ),
                                  ),
                                  Positioned(
                                    left: (l + w / 2 - 18)
                                        .clamp(0.0, (boxSize.width - 36).clamp(0.0, boxSize.width)),
                                    top: (b - 10).clamp(0.0, boxSize.height - 18),
                                    child: GestureDetector(
                                      behavior: HitTestBehavior.opaque,
                                      onPanUpdate: (d) => _updateCustomCrop(
                                          draft, 's', d.delta, boxSize),
                                      child: Container(
                                        width: 36,
                                        height: 18,
                                        alignment: Alignment.center,
                                        child: Container(
                                          width: 20,
                                          height: 3,
                                          decoration: BoxDecoration(
                                            color: Colors.white,
                                            borderRadius: BorderRadius.circular(2),
                                          ),
                                        ),
                                      ),
                                    ),
                                  ),
                                  Positioned(
                                    left: (l - 8).clamp(0.0, boxSize.width - 18),
                                    top: (t + h / 2 - 18)
                                        .clamp(0.0, (boxSize.height - 36).clamp(0.0, boxSize.height)),
                                    child: GestureDetector(
                                      behavior: HitTestBehavior.opaque,
                                      onPanUpdate: (d) => _updateCustomCrop(
                                          draft, 'w', d.delta, boxSize),
                                      child: Container(
                                        width: 18,
                                        height: 36,
                                        alignment: Alignment.center,
                                        child: Container(
                                          width: 3,
                                          height: 20,
                                          decoration: BoxDecoration(
                                            color: Colors.white,
                                            borderRadius: BorderRadius.circular(2),
                                          ),
                                        ),
                                      ),
                                    ),
                                  ),
                                  Positioned(
                                    left: (r - 10).clamp(0.0, boxSize.width - 18),
                                    top: (t + h / 2 - 18)
                                        .clamp(0.0, (boxSize.height - 36).clamp(0.0, boxSize.height)),
                                    child: GestureDetector(
                                      behavior: HitTestBehavior.opaque,
                                      onPanUpdate: (d) => _updateCustomCrop(
                                          draft, 'e', d.delta, boxSize),
                                      child: Container(
                                        width: 18,
                                        height: 36,
                                        alignment: Alignment.center,
                                        child: Container(
                                          width: 3,
                                          height: 20,
                                          decoration: BoxDecoration(
                                            color: Colors.white,
                                            borderRadius: BorderRadius.circular(2),
                                          ),
                                        ),
                                      ),
                                    ),
                                  ),
                                ],
                              );
                            },
                          )
                        : draft.cropRatio == 'Custom'
                            ? ClipRect(
                                child: LayoutBuilder(
                                  builder: (_, constraints) {
                                    final imgW =
                                        constraints.maxWidth / customRect.width;
                                    final imgH =
                                        constraints.maxHeight / customRect.height;
                                    return Stack(
                                      children: [
                                        Positioned(
                                          left: -customRect.left * imgW,
                                          top: -customRect.top * imgH,
                                          width: imgW,
                                          height: imgH,
                                          child: buildRawImage(fit: BoxFit.fill),
                                        ),
                                      ],
                                    );
                                  },
                                ),
                              )
                            : buildRawImage(),
                  ),
                ),
              ),
            ),
            const SizedBox(height: 16),
            Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: const Color(0xFF18181B),
                borderRadius: BorderRadius.circular(18),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  if (_activeEditTool == 'crop')
                    Wrap(
                      alignment: WrapAlignment.center,
                      spacing: 8,
                      runSpacing: 8,
                      children: [
                        for (final ratio in const [
                          (value: 'Original', label: 'Original'),
                          (value: 'Square', label: '1:1'),
                          (value: '4:5', label: '4:5'),
                          (value: '16:9', label: '16:9'),
                          (value: 'Custom', label: 'Custom'),
                        ])
                          Material(
                            color: draft.cropRatio == ratio.value
                                ? AppTheme.primary
                                : const Color(0xFF27272A),
                            borderRadius: BorderRadius.circular(8),
                            child: InkWell(
                              onTap: () => setState(() => _editingDraft =
                                  draft.copyWith(cropRatio: ratio.value)),
                              borderRadius: BorderRadius.circular(8),
                              child: Container(
                                padding: const EdgeInsets.symmetric(
                                    horizontal: 11, vertical: 6),
                                decoration: BoxDecoration(
                                  borderRadius: BorderRadius.circular(8),
                                  border: Border.all(
                                    color: draft.cropRatio == ratio.value
                                        ? AppTheme.primary
                                        : Colors.white12,
                                  ),
                                ),
                                child: Text(
                                  ratio.label,
                                  style: TextStyle(
                                    fontSize: 12,
                                    fontWeight: FontWeight.w600,
                                    color: draft.cropRatio == ratio.value
                                        ? Colors.white
                                        : Colors.white70,
                                  ),
                                ),
                              ),
                            ),
                          ),
                      ],
                    )
                  else if (_activeEditTool == 'brightness') ...[
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Row(
                          children: [
                            const Icon(Icons.wb_sunny_outlined,
                                size: 16, color: Colors.white70),
                            const SizedBox(width: 6),
                            Text(
                              'Brightness (${draft.brightness.round()}%)',
                              style: const TextStyle(
                                  color: Colors.white70, fontSize: 12),
                            ),
                          ],
                        ),
                        if (draft.brightness.round() != 100)
                          InkWell(
                            onTap: () => setState(() =>
                                _editingDraft = draft.copyWith(brightness: 100)),
                            child: const Text(
                              'Reset',
                              style: TextStyle(
                                color: AppTheme.primary,
                                fontSize: 11.5,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                      ],
                    ),
                    Slider(
                      value: draft.brightness,
                      min: 50,
                      max: 150,
                      activeColor: AppTheme.primary,
                      inactiveColor: Colors.white24,
                      thumbColor: AppTheme.primary,
                      onChanged: (v) => setState(
                          () => _editingDraft = draft.copyWith(brightness: v)),
                    ),
                  ] else if (_activeEditTool == 'contrast') ...[
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Row(
                          children: [
                            const Icon(Icons.contrast,
                                size: 16, color: Colors.white70),
                            const SizedBox(width: 6),
                            Text(
                              'Contrast (${draft.contrast.round()}%)',
                              style: const TextStyle(
                                  color: Colors.white70, fontSize: 12),
                            ),
                          ],
                        ),
                        if (draft.contrast.round() != 100)
                          InkWell(
                            onTap: () => setState(() =>
                                _editingDraft = draft.copyWith(contrast: 100)),
                            child: const Text(
                              'Reset',
                              style: TextStyle(
                                color: AppTheme.primary,
                                fontSize: 11.5,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                      ],
                    ),
                    Slider(
                      value: draft.contrast,
                      min: 50,
                      max: 150,
                      activeColor: AppTheme.primary,
                      inactiveColor: Colors.white24,
                      thumbColor: AppTheme.primary,
                      onChanged: (v) => setState(
                          () => _editingDraft = draft.copyWith(contrast: v)),
                    ),
                  ] else if (_activeEditTool == 'filters')
                    SizedBox(
                      height: 70,
                      child: ListView.separated(
                        scrollDirection: Axis.horizontal,
                        itemCount: _filterOptions.length,
                        separatorBuilder: (_, __) => const SizedBox(width: 10),
                        itemBuilder: (_, idx) {
                          final opt = _filterOptions[idx];
                          final selected = draft.filter == opt.value;
                          final thumbMatrix =
                              _buildColorMatrix(100, 100, opt.value);
                          return InkWell(
                            onTap: () => setState(() => _editingDraft =
                                draft.copyWith(filter: opt.value)),
                            borderRadius: BorderRadius.circular(10),
                            child: Column(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Container(
                                  width: 48,
                                  height: 48,
                                  decoration: BoxDecoration(
                                    borderRadius: BorderRadius.circular(10),
                                    border: Border.all(
                                      color: selected
                                          ? AppTheme.primary
                                          : Colors.white24,
                                      width: selected ? 2 : 1,
                                    ),
                                  ),
                                  child: ClipRRect(
                                    borderRadius: BorderRadius.circular(8),
                                    child: ColorFiltered(
                                      colorFilter:
                                          ColorFilter.matrix(thumbMatrix),
                                      child: draft.originalBytes != null
                                          ? Image.memory(
                                              draft.originalBytes!,
                                              fit: BoxFit.cover,
                                            )
                                          : Image.network(
                                              draft.imageUrl ?? '',
                                              fit: BoxFit.cover,
                                            ),
                                    ),
                                  ),
                                ),
                                const SizedBox(height: 5),
                                Text(
                                  opt.label,
                                  style: TextStyle(
                                    fontSize: 10,
                                    height: 1.0,
                                    fontWeight: FontWeight.w500,
                                    color: selected
                                        ? AppTheme.primary
                                        : Colors.white70,
                                  ),
                                ),
                              ],
                            ),
                          );
                        },
                      ),
                    ),
                  const SizedBox(height: 12),
                  Container(
                    padding: const EdgeInsets.only(top: 10),
                    decoration: const BoxDecoration(
                      border: Border(
                        top: BorderSide(color: Colors.white12),
                      ),
                    ),
                    child: Row(
                      children: [
                        for (final tool in const [
                          (id: 'crop', label: 'Crop', icon: Icons.crop_rounded),
                          (
                            id: 'brightness',
                            label: 'Brightness',
                            icon: Icons.wb_sunny_outlined
                          ),
                          (
                            id: 'contrast',
                            label: 'Contrast',
                            icon: Icons.contrast
                          ),
                          (
                            id: 'filters',
                            label: 'Filters',
                            icon: Icons.tune_rounded
                          ),
                        ])
                          Expanded(
                            child: Material(
                              color: _activeEditTool == tool.id
                                  ? Colors.white.withOpacity(0.14)
                                  : Colors.transparent,
                              borderRadius: BorderRadius.circular(12),
                              child: InkWell(
                                onTap: () =>
                                    setState(() => _activeEditTool = tool.id),
                                borderRadius: BorderRadius.circular(12),
                                child: Padding(
                                  padding:
                                      const EdgeInsets.symmetric(vertical: 8),
                                  child: Column(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      Icon(
                                        tool.icon,
                                        size: 18,
                                        color: _activeEditTool == tool.id
                                            ? AppTheme.primary
                                            : Colors.white70,
                                      ),
                                      const SizedBox(height: 4),
                                      Text(
                                        tool.label,
                                        style: TextStyle(
                                          fontSize: 11,
                                          fontWeight: FontWeight.w600,
                                          color: _activeEditTool == tool.id
                                              ? AppTheme.primary
                                              : Colors.white70,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            ),
                          ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 14),
                  Material(
                    color: AppTheme.primary,
                    borderRadius: BorderRadius.circular(14),
                    child: InkWell(
                      onTap: _isRendering ? null : _handleProceedEdit,
                      borderRadius: BorderRadius.circular(14),
                      child: Padding(
                        padding: const EdgeInsets.symmetric(vertical: 14),
                        child: Center(
                          child: Text(
                            _isRendering ? 'Applying...' : 'Proceed',
                            style: const TextStyle(
                              color: Colors.white,
                              fontWeight: FontWeight.w700,
                              fontSize: 15,
                            ),
                          ),
                        ),
                      ),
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

  @override
  Widget build(BuildContext context) {
    final hasVideo =
        _videoPath != null || (_videoName != null && _videoName!.isNotEmpty);
    final canSubmit =
        _textController.text.trim().isNotEmpty || _images.isNotEmpty || hasVideo;

    if (_editingDraft != null) {
      return _buildEditorView(context, _editingDraft!);
    }

    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(28),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.18),
            blurRadius: 28,
            offset: const Offset(0, 12),
          ),
        ],
      ),
      padding: const EdgeInsets.all(24),
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  widget.initialMoment != null
                      ? 'Edit moment'
                      : (_images.isNotEmpty || hasVideo)
                          ? 'Share your moment'
                          : 'Add a moment',
                  style: const TextStyle(
                    fontSize: 21,
                    fontWeight: FontWeight.w800,
                    color: AppTheme.textPrimary,
                  ),
                ),
                Material(
                  color: const Color(0xFFF5F5F5),
                  shape: const CircleBorder(),
                  child: InkWell(
                    onTap: () => Navigator.of(context).pop(),
                    customBorder: const CircleBorder(),
                    child: const SizedBox(
                      width: 32,
                      height: 32,
                      child: Icon(Icons.close,
                          color: AppTheme.textSecondary, size: 17),
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            if (_images.isNotEmpty) ...[
              SizedBox(
                height: 204,
                child: ListView(
                  scrollDirection: Axis.horizontal,
                  children: [
                    ..._images.map(
                      (img) => Padding(
                        padding: const EdgeInsets.only(right: 12),
                        child: Column(
                          children: [
                            Stack(
                              children: [
                                ClipRRect(
                                  borderRadius: BorderRadius.circular(16),
                                  child: img.editedBytes != null
                                      ? Image.memory(
                                          img.editedBytes!,
                                          width: 160,
                                          height: 160,
                                          fit: BoxFit.cover,
                                        )
                                      : Image.network(
                                          img.imageUrl ?? '',
                                          width: 160,
                                          height: 160,
                                          fit: BoxFit.cover,
                                        ),
                                ),
                                Positioned(
                                  top: 8,
                                  right: 8,
                                  child: InkWell(
                                    onTap: () => setState(() => _images
                                        .removeWhere((i) => i.id == img.id)),
                                    child: Container(
                                      padding: const EdgeInsets.all(5),
                                      decoration: const BoxDecoration(
                                        color: Colors.black87,
                                        shape: BoxShape.circle,
                                      ),
                                      child: const Icon(Icons.close,
                                          color: Colors.white, size: 15),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 8),
                            if (img.originalBytes != null ||
                                (img.imageUrl != null && img.imageUrl!.isNotEmpty))
                              Material(
                                color: Colors.white,
                                borderRadius: BorderRadius.circular(12),
                                child: InkWell(
                                  onTap: () async {
                                    _DraftImage target = img;
                                    if (target.originalBytes == null &&
                                        target.imageUrl != null &&
                                        target.imageUrl!.isNotEmpty) {
                                      try {
                                        final uri = Uri.parse(target.imageUrl!);
                                        // If local object URL or fetchable network image, try reading or convert
                                        // For simplicity in draft editing, if bytes are null we can fetch or allow editing via URL bytes
                                        final res = await ui.instantiateImageCodec(
                                          await NetworkAssetBundle(uri)
                                              .load(target.imageUrl!)
                                              .then((b) => b.buffer.asUint8List()),
                                        );
                                        final frame = await res.getNextFrame();
                                        final bd = await frame.image.toByteData(
                                            format: ui.ImageByteFormat.png);
                                        final bytes = bd?.buffer.asUint8List();
                                        if (bytes != null) {
                                          target = target.copyWith(
                                            originalBytes: bytes,
                                            editedBytes: target.editedBytes ?? bytes,
                                          );
                                        }
                                      } catch (_) {}
                                    }
                                    if (target.originalBytes != null) {
                                      _startEditingDraft(
                                        target,
                                        existingId: target.id,
                                      );
                                    }
                                  },
                                  borderRadius: BorderRadius.circular(12),
                                  child: Container(
                                    padding: const EdgeInsets.symmetric(
                                        horizontal: 16, vertical: 5),
                                    decoration: BoxDecoration(
                                      borderRadius: BorderRadius.circular(12),
                                      border: Border.all(
                                          color: const Color(0xFFE0E0E0)),
                                    ),
                                    child: const Text(
                                      'Edit',
                                      style: TextStyle(
                                        fontSize: 12,
                                        fontWeight: FontWeight.w600,
                                        color: AppTheme.textPrimary,
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                          ],
                        ),
                      ),
                    ),
                    // Same-size Black Image Tab with Centered + Icon (hidden at max 8)
                    if (_images.length < _maxImages)
                      Align(
                        alignment: Alignment.topCenter,
                        child: InkWell(
                          onTap: _showPickSourceDialog,
                          borderRadius: BorderRadius.circular(16),
                          child: Container(
                            width: 160,
                            height: 160,
                            decoration: BoxDecoration(
                              color: Colors.black,
                              borderRadius: BorderRadius.circular(16),
                            ),
                            alignment: Alignment.center,
                            child: const Icon(
                              Icons.add,
                              color: Colors.white,
                              size: 38,
                            ),
                          ),
                        ),
                      ),
                  ],
                ),
              ),
            ] else if (hasVideo) ...[
              ClipRRect(
                borderRadius: BorderRadius.circular(16),
                child: Stack(
                  children: [
                    if (_videoPath != null && _videoPath!.isNotEmpty)
                      MomentVideoPlayer(
                        source: _videoPath!,
                        height: 208,
                        initialMuted: true,
                        showFullControls: true,
                      )
                    else
                      Container(
                        padding: const EdgeInsets.all(14),
                        decoration: BoxDecoration(
                          color: AppTheme.secondary.withOpacity(0.10),
                          borderRadius: BorderRadius.circular(16),
                        ),
                        child: Row(
                          children: [
                            const Icon(Icons.videocam_rounded,
                                color: AppTheme.secondary),
                            const SizedBox(width: 10),
                            Expanded(
                              child: Text(
                                _videoName ?? 'Video clip',
                                overflow: TextOverflow.ellipsis,
                                style: const TextStyle(
                                  fontSize: 13,
                                  fontWeight: FontWeight.w600,
                                  color: AppTheme.textPrimary,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    Positioned(
                      top: 8,
                      right: 8,
                      child: InkWell(
                        onTap: () => setState(() {
                          _videoPath = null;
                          _videoName = null;
                        }),
                        child: Container(
                          padding: const EdgeInsets.all(5),
                          decoration: const BoxDecoration(
                            color: Colors.black87,
                            shape: BoxShape.circle,
                          ),
                          child: const Icon(Icons.close,
                              color: Colors.white, size: 15),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ] else ...[
              Row(
                children: [
                  Expanded(
                    child: Material(
                      color: AppTheme.primary.withOpacity(0.08),
                      borderRadius: BorderRadius.circular(14),
                      child: InkWell(
                        onTap: () => _pickPhoto(ImageSource.camera),
                        borderRadius: BorderRadius.circular(14),
                        child: Container(
                          height: 60,
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(14),
                            border: Border.all(
                              color: AppTheme.primary.withOpacity(0.30),
                            ),
                          ),
                          child: const Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(Icons.camera_alt_outlined,
                                  size: 20, color: AppTheme.primary),
                              SizedBox(width: 8),
                              Text(
                                'Camera',
                                style: TextStyle(
                                  fontSize: 14,
                                  fontWeight: FontWeight.w600,
                                  color: AppTheme.primary,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Material(
                      color: AppTheme.secondary.withOpacity(0.08),
                      borderRadius: BorderRadius.circular(14),
                      child: InkWell(
                        onTap: () => _pickPhoto(ImageSource.gallery),
                        borderRadius: BorderRadius.circular(14),
                        child: Container(
                          height: 60,
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(14),
                            border: Border.all(
                              color: AppTheme.secondary.withOpacity(0.30),
                            ),
                          ),
                          child: const Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(Icons.add_photo_alternate_outlined,
                                  size: 20, color: AppTheme.secondary),
                              SizedBox(width: 8),
                              Text(
                                'Gallery',
                                style: TextStyle(
                                  fontSize: 14,
                                  fontWeight: FontWeight.w600,
                                  color: AppTheme.secondary,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ],
            const SizedBox(height: 14),
            if (_linkOptions.isNotEmpty) ...[
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: const Color(0xFFFFF5F6),
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(
                    color: AppTheme.primary.withOpacity(0.18),
                  ),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Row(
                      children: [
                        Icon(Icons.verified_user_outlined,
                            size: 16, color: AppTheme.primary),
                        SizedBox(width: 6),
                        Expanded(
                          child: Text(
                            'Attach as Activity / Challenge / Goal Proof (Optional)',
                            style: TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w600,
                              color: AppTheme.primary,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    DropdownButtonFormField<String?>(
                      value: _selectedLinkedValue,
                      isExpanded: true,
                      icon: const Icon(Icons.keyboard_arrow_down_rounded,
                          color: AppTheme.textPrimary, size: 20),
                      decoration: InputDecoration(
                        filled: true,
                        fillColor: Colors.white,
                        contentPadding: const EdgeInsets.symmetric(
                            horizontal: 12, vertical: 10),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(10),
                          borderSide:
                              const BorderSide(color: Color(0xFFE0E0E0)),
                        ),
                        enabledBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(10),
                          borderSide:
                              const BorderSide(color: Color(0xFFE0E0E0)),
                        ),
                      ),
                      items: [
                        const DropdownMenuItem<String?>(
                          value: null,
                          child: Text(
                            'Regular Moment (No activity linked)',
                            style: TextStyle(
                              fontSize: 13,
                              color: AppTheme.textPrimary,
                            ),
                          ),
                        ),
                        ..._linkOptions.map(
                          (o) => DropdownMenuItem<String?>(
                            value: o.value,
                            child: Text(
                              o.label,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                fontSize: 13,
                                color: AppTheme.textPrimary,
                              ),
                            ),
                          ),
                        ),
                      ],
                      onChanged: (val) =>
                          setState(() => _selectedLinkedValue = val),
                    ),
                    if (_selectedLinkedValue != null) ...[
                      const SizedBox(height: 8),
                      TextField(
                        controller: _locationController,
                        style: const TextStyle(fontSize: 12.5),
                        decoration: InputDecoration(
                          prefixIcon: const Icon(Icons.location_on_outlined,
                              size: 16, color: AppTheme.textMuted),
                          hintText: 'Check-in spot (e.g. Home Kitchen)',
                          filled: true,
                          fillColor: Colors.white,
                          contentPadding: const EdgeInsets.symmetric(
                              horizontal: 12, vertical: 10),
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(10),
                            borderSide:
                                const BorderSide(color: Color(0xFFE0E0E0)),
                          ),
                          enabledBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(10),
                            borderSide:
                                const BorderSide(color: Color(0xFFE0E0E0)),
                          ),
                        ),
                      ),
                    ],
                  ],
                ),
              ),
              const SizedBox(height: 14),
            ],
            TextField(
              controller: _textController,
              maxLines: 3,
              style: const TextStyle(fontSize: 14, color: AppTheme.textPrimary),
              decoration: InputDecoration(
                hintText: 'Write a caption...',
                hintStyle: const TextStyle(
                  fontSize: 14,
                  color: AppTheme.textMuted,
                ),
                filled: true,
                fillColor: Colors.white,
                contentPadding: const EdgeInsets.all(14),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(14),
                  borderSide: const BorderSide(color: Color(0xFFE0E0E0)),
                ),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(14),
                  borderSide: const BorderSide(color: Color(0xFFE0E0E0)),
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(14),
                  borderSide: const BorderSide(color: Color(0xFF9CA3AF)),
                ),
              ),
            ),
            const SizedBox(height: 16),
            Material(
              color: canSubmit
                  ? AppTheme.primary
                  : AppTheme.primary.withOpacity(0.50),
              borderRadius: BorderRadius.circular(14),
              child: InkWell(
                onTap: canSubmit ? _submit : null,
                borderRadius: BorderRadius.circular(14),
                child: Padding(
                  padding: const EdgeInsets.symmetric(vertical: 14),
                  child: Center(
                    child: Text(
                      widget.initialMoment != null
                          ? 'Save changes'
                          : _selectedLinkedValue != null
                              ? 'Upload & Submit Proof'
                              : (_images.isNotEmpty || hasVideo)
                                  ? 'Upload'
                                  : 'Post moment',
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 15,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
