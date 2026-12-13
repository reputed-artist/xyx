import 'dart:typed_data';
import 'dart:ui' as ui;
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import '../models/app_models.dart';
import '../theme/app_theme.dart';

class AddMomentSheet extends StatefulWidget {
  final List<PlanItem> plans;
  final List<ChallengeItem> challenges;
  final List<LifeGoalItem> goals;
  final PartnerRole activeRole;
  final void Function({
    required String text,
    Uint8List? imageBytes,
    List<Uint8List> imageBytesList,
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
    required this.onShare,
  });

  @override
  State<AddMomentSheet> createState() => _AddMomentSheetState();
}

class _DraftImage {
  final String id;
  final Uint8List originalBytes;
  final Uint8List editedBytes;
  final double brightness;
  final double contrast;
  final String filter;
  final String cropRatio;

  const _DraftImage({
    required this.id,
    required this.originalBytes,
    required this.editedBytes,
    this.brightness = 100,
    this.contrast = 100,
    this.filter = 'None',
    this.cropRatio = 'Original',
  });

  _DraftImage copyWith({
    Uint8List? editedBytes,
    double? brightness,
    double? contrast,
    String? filter,
    String? cropRatio,
  }) {
    return _DraftImage(
      id: id,
      originalBytes: originalBytes,
      editedBytes: editedBytes ?? this.editedBytes,
      brightness: brightness ?? this.brightness,
      contrast: contrast ?? this.contrast,
      filter: filter ?? this.filter,
      cropRatio: cropRatio ?? this.cropRatio,
    );
  }
}

class _AddMomentSheetState extends State<AddMomentSheet> {
  final _textController = TextEditingController();
  final _locationController = TextEditingController();
  final ImagePicker _picker = ImagePicker();

  final List<_DraftImage> _images = [];
  _DraftImage? _editingDraft;
  String? _editingExistingId;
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
    return items;
  }

  @override
  void dispose() {
    _textController.dispose();
    _locationController.dispose();
    super.dispose();
  }

  List<double> _buildColorMatrix(double brightness, double contrast, String filter) {
    final bOffset = ((brightness - 100) / 100) * 128.0;
    final c = contrast / 100.0;
    final t = 128.0 * (1.0 - c) + bOffset;

    double rR = c, rG = 0, rB = 0;
    double gR = 0, gG = c, gB = 0;
    double bR = 0, bG = 0, bB = c;

    if (filter == 'Warm') {
      rR = c * 1.12;
      gG = c * 1.03;
      bB = c * 0.88;
    } else if (filter == 'Cool') {
      rR = c * 0.90;
      gG = c * 1.02;
      bB = c * 1.14;
    } else if (filter == 'Mono') {
      rR = 0.299 * c;
      rG = 0.587 * c;
      rB = 0.114 * c;
      gR = rR;
      gG = rG;
      gB = rB;
      bR = rR;
      bG = rG;
      bB = rB;
    }

    return <double>[
      rR, rG, rB, 0, t,
      gR, gG, gB, 0, t,
      bR, bG, bB, 0, t,
      0, 0, 0, 1, 0,
    ];
  }

  Future<Uint8List> _renderTransformedBytes(_DraftImage draft) async {
    try {
      final codec = await ui.instantiateImageCodec(draft.originalBytes);
      final frame = await codec.getNextFrame();
      final img = frame.image;

      double sx = 0;
      double sy = 0;
      double sw = img.width.toDouble();
      double sh = img.height.toDouble();

      if (draft.cropRatio != 'Original') {
        final targetAspect = draft.cropRatio == 'Square' ? 1.0 : 4.0 / 5.0;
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
      return byteData?.buffer.asUint8List() ?? draft.originalBytes;
    } catch (_) {
      return draft.originalBytes;
    }
  }

  Future<void> _pickPhoto(ImageSource source) async {
    try {
      final file = await _picker.pickImage(
          source: source, maxWidth: 1200, imageQuality: 85);
      if (file == null) return;
      final bytes = await file.readAsBytes();
      if (!mounted) return;
      setState(() {
        _editingExistingId = null;
        _editingDraft = _DraftImage(
          id: 'img-${DateTime.now().millisecondsSinceEpoch}',
          originalBytes: bytes,
          editedBytes: bytes,
        );
      });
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
                Icon(Icons.photo_library, color: AppTheme.primary),
                SizedBox(width: 10),
                Text('Photo Library'),
              ],
            ),
          ),
          SimpleDialogOption(
            onPressed: () => Navigator.of(ctx).pop(ImageSource.camera),
            child: const Row(
              children: [
                Icon(Icons.camera_alt, color: AppTheme.secondary),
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
    if (caption.isEmpty && _images.isEmpty) return;

    final selected =
        _linkOptions.where((o) => o.value == _selectedLinkedValue).toList();
    final link = selected.isNotEmpty ? selected.first : null;

    final now = TimeOfDay.now();
    final stamp =
        'Today, ${now.hourOfPeriod == 0 ? 12 : now.hourOfPeriod}:${now.minute.toString().padLeft(2, '0')} ${now.period == DayPeriod.am ? 'AM' : 'PM'}';

    final bytesList = _images.map((i) => i.editedBytes).toList();
    widget.onShare(
      text: caption.isEmpty ? 'Completed our activity together! 📸' : caption,
      imageBytes: bytesList.isNotEmpty ? bytesList.first : null,
      imageBytesList: bytesList,
      linkedType: link?.type,
      linkedId: link?.id,
      linkedTitle: link?.title,
      proofStatus: link != null ? ProofStatus.pendingVerification : null,
      proofSubmittedBy: link != null ? widget.activeRole : null,
      proofTimestamp: link != null ? stamp : null,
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
    return Container(
      decoration: const BoxDecoration(
        color: Colors.black,
        borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
      ),
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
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
                    fontSize: 17,
                    fontWeight: FontWeight.w700,
                    color: Colors.white,
                  ),
                ),
                IconButton(
                  onPressed: () => setState(() {
                    _editingDraft = null;
                    _editingExistingId = null;
                  }),
                  icon: const Icon(Icons.close, color: Colors.white70),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Center(
              child: ClipRRect(
                borderRadius: BorderRadius.circular(14),
                child: SizedBox(
                  height: 230,
                  width: draft.cropRatio == 'Square'
                      ? 230
                      : draft.cropRatio == '4:5'
                          ? 184
                          : double.infinity,
                  child: ColorFiltered(
                    colorFilter: ColorFilter.matrix(matrix),
                    child: Image.memory(
                      draft.originalBytes,
                      fit: BoxFit.cover,
                    ),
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
                crossAxisAlignment: CrossAxisAlignment.start,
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
                  Slider(
                    value: draft.brightness,
                    min: 50,
                    max: 150,
                    activeColor: AppTheme.primary,
                    onChanged: (v) => setState(
                        () => _editingDraft = draft.copyWith(brightness: v)),
                  ),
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
                  Slider(
                    value: draft.contrast,
                    min: 50,
                    max: 150,
                    activeColor: AppTheme.primary,
                    onChanged: (v) => setState(
                        () => _editingDraft = draft.copyWith(contrast: v)),
                  ),
                  const SizedBox(height: 6),
                  Wrap(
                    spacing: 6,
                    runSpacing: 6,
                    children: [
                      for (final ratio in const ['Original', 'Square', '4:5'])
                        ChoiceChip(
                          label: Text(ratio, style: const TextStyle(fontSize: 11)),
                          selected: draft.cropRatio == ratio,
                          selectedColor: AppTheme.primary,
                          backgroundColor: Colors.white12,
                          labelStyle: TextStyle(
                            color: draft.cropRatio == ratio
                                ? Colors.white
                                : Colors.white70,
                          ),
                          onSelected: (_) => setState(() =>
                              _editingDraft = draft.copyWith(cropRatio: ratio)),
                        ),
                    ],
                  ),
                  const SizedBox(height: 6),
                  Wrap(
                    spacing: 6,
                    runSpacing: 6,
                    children: [
                      for (final f in const ['None', 'Warm', 'Cool', 'Mono'])
                        ChoiceChip(
                          label: Text(f, style: const TextStyle(fontSize: 11)),
                          selected: draft.filter == f,
                          selectedColor: AppTheme.secondary,
                          backgroundColor: Colors.white12,
                          labelStyle: TextStyle(
                            color: draft.filter == f
                                ? Colors.white
                                : Colors.white70,
                          ),
                          onSelected: (_) => setState(
                              () => _editingDraft = draft.copyWith(filter: f)),
                        ),
                    ],
                  ),
                  const SizedBox(height: 14),
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton(
                      onPressed: _isRendering ? null : _handleProceedEdit,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppTheme.primary,
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(vertical: 14),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(14),
                        ),
                      ),
                      child: Text(
                        _isRendering ? 'Applying...' : 'Proceed',
                        style: const TextStyle(
                            fontWeight: FontWeight.w700, fontSize: 15),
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
    final bottomInset = MediaQuery.of(context).viewInsets.bottom;
    return Padding(
      padding: EdgeInsets.only(bottom: bottomInset),
      child: _editingDraft != null
          ? _buildEditorView(context, _editingDraft!)
          : Container(
              decoration: const BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
              ),
              padding: const EdgeInsets.fromLTRB(20, 12, 20, 24),
              child: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Center(
                      child: Container(
                        width: 40,
                        height: 4,
                        decoration: BoxDecoration(
                          color: const Color(0xFFD1D5DB),
                          borderRadius: BorderRadius.circular(2),
                        ),
                      ),
                    ),
                    const SizedBox(height: 14),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          _images.isNotEmpty
                              ? 'Share your moment'
                              : 'Share a Moment',
                          style: const TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.w700,
                            color: AppTheme.textPrimary,
                          ),
                        ),
                        IconButton(
                          onPressed: () => Navigator.of(context).pop(),
                          icon: const Icon(Icons.close,
                              color: AppTheme.textSecondary),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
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
                                          borderRadius:
                                              BorderRadius.circular(16),
                                          child: Image.memory(
                                            img.editedBytes,
                                            width: 160,
                                            height: 160,
                                            fit: BoxFit.cover,
                                          ),
                                        ),
                                        Positioned(
                                          top: 6,
                                          right: 6,
                                          child: InkWell(
                                            onTap: () => setState(() =>
                                                _images.removeWhere(
                                                    (i) => i.id == img.id)),
                                            child: Container(
                                              padding: const EdgeInsets.all(5),
                                              decoration: const BoxDecoration(
                                                color: Colors.black87,
                                                shape: BoxShape.circle,
                                              ),
                                              child: const Icon(Icons.close,
                                                  color: Colors.white,
                                                  size: 15),
                                            ),
                                          ),
                                        ),
                                      ],
                                    ),
                                    const SizedBox(height: 6),
                                    OutlinedButton(
                                      onPressed: () => setState(() {
                                        _editingExistingId = img.id;
                                        _editingDraft = img;
                                      }),
                                      style: OutlinedButton.styleFrom(
                                        padding: const EdgeInsets.symmetric(
                                            horizontal: 14, vertical: 4),
                                        minimumSize: const Size(0, 30),
                                        shape: RoundedRectangleBorder(
                                          borderRadius:
                                              BorderRadius.circular(10),
                                        ),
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
                                  ],
                                ),
                              ),
                            ),
                            // Same-size Black Image Tab with Centered + Icon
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
                    ] else ...[
                      Row(
                        children: [
                          Expanded(
                            child: OutlinedButton.icon(
                              onPressed: () =>
                                  _pickPhoto(ImageSource.gallery),
                              icon: const Icon(Icons.photo_library, size: 18),
                              label: const Text('Photo Library'),
                              style: OutlinedButton.styleFrom(
                                foregroundColor: AppTheme.primary,
                                side: const BorderSide(color: AppTheme.primary),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(14),
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: OutlinedButton.icon(
                              onPressed: () => _pickPhoto(ImageSource.camera),
                              icon: const Icon(Icons.camera_alt, size: 18),
                              label: const Text('Camera'),
                              style: OutlinedButton.styleFrom(
                                foregroundColor: AppTheme.secondary,
                                side:
                                    const BorderSide(color: AppTheme.secondary),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(14),
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ],
                    const SizedBox(height: 12),
                    TextField(
                      controller: _textController,
                      maxLines: 3,
                      decoration: InputDecoration(
                        hintText: 'Write a caption about this moment...',
                        filled: true,
                        fillColor: AppTheme.background,
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(16),
                          borderSide: BorderSide.none,
                        ),
                      ),
                    ),
                    const SizedBox(height: 14),
                    Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: const Color(0xFFF9F5FF),
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(color: const Color(0xFFE9D5FF)),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Row(
                            children: [
                              Icon(Icons.verified_user,
                                  size: 15, color: AppTheme.secondary),
                              SizedBox(width: 6),
                              Text(
                                'Attach as Activity Proof (Optional)',
                                style: TextStyle(
                                  fontSize: 12,
                                  fontWeight: FontWeight.w700,
                                  color: AppTheme.secondary,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 8),
                          DropdownButtonFormField<String?>(
                            value: _selectedLinkedValue,
                            isExpanded: true,
                            decoration: InputDecoration(
                              filled: true,
                              fillColor: Colors.white,
                              contentPadding: const EdgeInsets.symmetric(
                                  horizontal: 12, vertical: 10),
                              border: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(12),
                                borderSide: BorderSide.none,
                              ),
                            ),
                            hint: const Text(
                                'Regular Moment (not tied to a plan)',
                                style: TextStyle(fontSize: 13)),
                            items: [
                              const DropdownMenuItem<String?>(
                                value: null,
                                child: Text('Regular Moment (no proof link)',
                                    style: TextStyle(fontSize: 13)),
                              ),
                              ..._linkOptions.map(
                                (o) => DropdownMenuItem<String?>(
                                  value: o.value,
                                  child: Text(
                                    o.label,
                                    overflow: TextOverflow.ellipsis,
                                    style: const TextStyle(fontSize: 13),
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
                              decoration: InputDecoration(
                                prefixIcon: const Icon(Icons.location_on,
                                    size: 16, color: AppTheme.secondary),
                                hintText: 'Location check-in (e.g. Oakwood Park)',
                                filled: true,
                                fillColor: Colors.white,
                                contentPadding: const EdgeInsets.symmetric(
                                    horizontal: 12, vertical: 10),
                                border: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(12),
                                  borderSide: BorderSide.none,
                                ),
                              ),
                            ),
                          ],
                        ],
                      ),
                    ),
                    const SizedBox(height: 16),
                    ElevatedButton(
                      onPressed: _submit,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppTheme.primary,
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(vertical: 14),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(16),
                        ),
                      ),
                      child: Text(
                        _selectedLinkedValue != null
                            ? 'Share Moment & Submit Proof'
                            : 'Share Moment',
                        style: const TextStyle(fontWeight: FontWeight.w700),
                      ),
                    ),
                  ],
                ),
              ),
            ),
    );
  }
}
