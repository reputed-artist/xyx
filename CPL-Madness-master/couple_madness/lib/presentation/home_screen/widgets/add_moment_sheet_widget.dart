import 'dart:io';
import 'dart:typed_data';

import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:image/image.dart' as img_lib;
import 'package:image_picker/image_picker.dart';
import 'package:path_provider/path_provider.dart';

import '../../../services/supabase_service.dart';
import '../../../theme/app_theme.dart';
import '../../../widgets/status_badge_widget.dart';

class AddMomentSheetWidget extends StatefulWidget {
  const AddMomentSheetWidget({super.key});

  @override
  State<AddMomentSheetWidget> createState() => _AddMomentSheetWidgetState();
}

enum CropMode { original, square, fourByFive }

class _EditableImage {
  final String name;
  final Uint8List originalBytes;
  final Uint8List editedBytes;
  final double brightness;
  final double contrast;
  final String filter;
  final CropMode cropMode;

  _EditableImage({
    required this.name,
    required this.originalBytes,
    Uint8List? editedBytes,
    this.brightness = 0,
    this.contrast = 1,
    this.filter = 'None',
    this.cropMode = CropMode.original,
  }) : editedBytes = editedBytes ?? originalBytes;

  _EditableImage copyWith({
    String? name,
    Uint8List? originalBytes,
    Uint8List? editedBytes,
    double? brightness,
    double? contrast,
    String? filter,
    CropMode? cropMode,
  }) {
    return _EditableImage(
      name: name ?? this.name,
      originalBytes: originalBytes ?? this.originalBytes,
      editedBytes: editedBytes ?? this.editedBytes,
      brightness: brightness ?? this.brightness,
      contrast: contrast ?? this.contrast,
      filter: filter ?? this.filter,
      cropMode: cropMode ?? this.cropMode,
    );
  }
}

class _AddMomentSheetWidgetState extends State<AddMomentSheetWidget> {
  // TODO: Replace with Riverpod/Bloc for production
  final TextEditingController _captionController = TextEditingController();
  bool _isPosting = false;
  bool _isReviewMode = false;
  List<_EditableImage>? _selectedImages;
  int _activeImageIndex = 0;
  XFile? _selectedVideo;
  final List<String> _filters = ['None', 'Warm', 'Cool', 'Mono'];
  
  // Crop state
  bool _isCropping = false;
  double _cropTop = 20;
  double _cropLeft = 20;
  double _cropWidth = 280;
  double _cropHeight = 280;

  @override
  void dispose() {
    _captionController.dispose();
    super.dispose();
  }

  Future<void> _selectFromGallery() async {
    final result = await FilePicker.platform.pickFiles(
      type: FileType.media,
      allowMultiple: true,
      withData: true,
    );

    if (result == null) return;

    final files = result.files;
    final images = files.where((f) =>
        f.bytes != null &&
        ['jpg', 'jpeg', 'png'].contains(f.extension?.toLowerCase()))
      .toList();

    final videos = files.where((f) =>
        f.bytes != null &&
        ['mp4', 'mov'].contains(f.extension?.toLowerCase()))
      .toList();

    if (videos.isNotEmpty) {
      setState(() {
        _selectedVideo = XFile.fromData(
          videos.first.bytes!,
          name: videos.first.name,
        );
        _selectedImages = null;
      });
      return;
    }

    if (images.isNotEmpty) {
      final selectedImages = images.take(5).map((f) {
        return _EditableImage(
          name: f.name,
          originalBytes: f.bytes!,
        );
      }).toList();

      setState(() {
        _selectedImages = selectedImages;
        _selectedVideo = null;
        _activeImageIndex = 0;
      });
    }
  }

  Future<void> _takePhoto() async {
    final picked = await ImagePicker().pickImage(source: ImageSource.camera);
    if (picked == null) return;

    final bytes = await picked.readAsBytes();

    setState(() {
      _selectedImages = [
        _EditableImage(
          name: picked.name,
          originalBytes: bytes,
        ),
      ];
      _selectedVideo = null;
      _activeImageIndex = 0;
    });
  }

  Uint8List _applyImageTransform(
    Uint8List source,
    double brightness,
    double contrast,
    String filter,
    CropMode cropMode,
  ) {
    final decoded = img_lib.decodeImage(source);
    if (decoded == null) return source;

    img_lib.Image image = decoded;

    if (cropMode != CropMode.original) {
      final aspect = cropMode == CropMode.square ? 1.0 : 4 / 5;
      final width = image.width;
      final height = image.height;
      final currentAspect = width / height;

      if ((currentAspect - aspect).abs() > 0.01) {
        if (currentAspect > aspect) {
          final cropWidth = (height * aspect).round();
          final x = ((width - cropWidth) / 2).round();
          image = img_lib.copyCrop(image, x: x, y: 0, width: cropWidth, height: height);
        } else {
          final cropHeight = (width / aspect).round();
          final y = ((height - cropHeight) / 2).round();
          image = img_lib.copyCrop(image, x: 0, y: y, width: width, height: cropHeight);
        }
      }
    }

    if (brightness != 0 || contrast != 1) {
      image = img_lib.adjustColor(
        image,
        brightness: brightness.toInt(),
        contrast: contrast,
      );
    }

    switch (filter) {
      case 'Warm':
        image = img_lib.adjustColor(image, saturation: 1.2);
        break;
      case 'Cool':
        image = img_lib.adjustColor(image, saturation: 1.1);
        break;
      case 'Mono':
        image = img_lib.grayscale(image);
        break;
      default:
        break;
    }

    return Uint8List.fromList(img_lib.encodeJpg(image, quality: 90));
  }

  void _updateCurrentImage({
    double? brightness,
    double? contrast,
    String? filter,
    CropMode? cropMode,
  }) {
    if (_selectedImages == null || _selectedImages!.isEmpty) return;

    final current = _selectedImages![_activeImageIndex];
    final updated = current.copyWith(
      brightness: brightness ?? current.brightness,
      contrast: contrast ?? current.contrast,
      filter: filter ?? current.filter,
      cropMode: cropMode ?? current.cropMode,
    );

    final editedBytes = _applyImageTransform(
      current.originalBytes,
      updated.brightness,
      updated.contrast,
      updated.filter,
      updated.cropMode,
    );

    setState(() {
      _selectedImages![_activeImageIndex] = updated.copyWith(
        editedBytes: editedBytes,
      );
    });
  }

  void _setActiveImage(int index) {
    setState(() {
      _activeImageIndex = index;
    });
  }

  void _clearSelection() {
    setState(() {
      _selectedImages = null;
      _selectedVideo = null;
      _activeImageIndex = 0;
      _isReviewMode = false;
    });
  }

  void _proceedToReview() {
    setState(() {
      _isReviewMode = true;
    });
  }

  void _backToEdit() {
    setState(() {
      _isReviewMode = false;
    });
  }

  void _removeImage(int index) {
    setState(() {
      if (_selectedImages != null) {
        _selectedImages!.removeAt(index);
        if (_selectedImages!.isEmpty) {
          _selectedImages = null;
          _isReviewMode = false;
        } else if (_activeImageIndex >= _selectedImages!.length) {
          _activeImageIndex = _selectedImages!.length - 1;
        }
      }
    });
  }

  void _removeVideo() {
    setState(() {
      _selectedVideo = null;
      _isReviewMode = false;
    });
  }

  Future<void> _postMoment() async {
    if (_captionController.text.trim().isEmpty &&
        _selectedImages == null &&
        _selectedVideo == null) {
      return;
    }

    setState(() => _isPosting = true);
    final user = SupabaseService.instance.client.auth.currentUser;

    if (user == null) {
      setState(() => _isPosting = false);
      return;
    }

    try {
      if (_selectedImages != null && _selectedImages!.isNotEmpty) {
        for (final img in _selectedImages!) {
          final bytes = img.editedBytes;
          final fileName = '${DateTime.now().millisecondsSinceEpoch}.jpg';
          final filePath = 'moments/$fileName';

          await SupabaseService.instance.client.storage
              .from('moments')
              .uploadBinary(filePath, bytes);

          final publicUrl = SupabaseService.instance.client.storage
              .from('moments')
              .getPublicUrl(filePath);

          await SupabaseService.instance.client
              .from('moments')
              .insert({
                'text': _captionController.text.trim(),
                'image_url': publicUrl,
                'video_url': null,
                'user_id': user.id,
                'partner_id': null,
                'file_name': fileName,
              });
        }
      }

      if (_selectedVideo != null) {
        final bytes = await _selectedVideo!.readAsBytes();
        final fileName = '${DateTime.now().millisecondsSinceEpoch}.mp4';
        final filePath = 'moments/$fileName';

        await SupabaseService.instance.client.storage
            .from('moments')
            .uploadBinary(filePath, bytes);

        final publicUrl = SupabaseService.instance.client.storage
            .from('moments')
            .getPublicUrl(filePath);

        await SupabaseService.instance.client.from('moments').insert({
          'text': _captionController.text.trim(),
          'image_url': null,
          'video_url': publicUrl,
          'user_id': user.id,
          'partner_id': null,
          'file_name': fileName,
        });
      }

      if (mounted) {
        setState(() {
          _isPosting = false;
          _selectedImages = null;
          _selectedVideo = null;
        });
        Navigator.pop(context, user.id);
      }
    } catch (e, stack) {
      print('ERROR: $e');
      print('STACK: $stack');
      setState(() => _isPosting = false);
    }
  }

  Widget _buildMediaArea() {
    if (_selectedImages != null && _selectedImages!.isNotEmpty) {
      return _buildImageEditor();
    }

    if (_selectedVideo != null) {
      return _buildVideoPlaceholder();
    }

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: Row(
        children: [
          _MediaButton(
            icon: Icons.camera_alt_rounded,
            label: 'Camera',
            color: AppTheme.primary,
            onTap: _takePhoto,
          ),
          const SizedBox(width: 12),
          _MediaButton(
            icon: Icons.photo_library_rounded,
            label: 'Gallery',
            color: AppTheme.secondary,
            onTap: _selectFromGallery,
          ),
        ],
      ),
    );
  }

  Widget _buildReviewSlideshow() {
    final hasImages = _selectedImages != null && _selectedImages!.isNotEmpty;
    final hasVideo = _selectedVideo != null;

    if (hasImages) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: [
          Center(
            child: SizedBox(
              width: 240,
              height: 240,
              child: Stack(
                children: [
                  ClipRRect(
                    borderRadius: BorderRadius.circular(16),
                    child: PageView.builder(
                      onPageChanged: (index) {
                        setState(() => _activeImageIndex = index);
                      },
                      itemCount: _selectedImages!.length,
                      itemBuilder: (context, index) {
                        return Image.memory(
                          _selectedImages![index].editedBytes,
                          fit: BoxFit.cover,
                        );
                      },
                    ),
                  ),
                  // Remove button
                  Positioned(
                    top: 8,
                    right: 8,
                    child: GestureDetector(
                      onTap: () => _removeImage(_activeImageIndex),
                      child: Container(
                        width: 40,
                        height: 40,
                        decoration: BoxDecoration(
                          color: Colors.black87,
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: const Icon(Icons.close_rounded, color: Colors.white, size: 20),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 12),
          // Image counter
          if (_selectedImages!.length > 1)
            Center(
              child: Text(
                '${_activeImageIndex + 1} of ${_selectedImages!.length}',
                style: TextStyle(
                  color: AppTheme.textMuted,
                  fontSize: 12,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ),
          if (_selectedImages!.length > 1) const SizedBox(height: 12),
          // Edit button
          Center(
            child: SizedBox(
              width: 120,
              child: OutlinedButton(
                onPressed: _backToEdit,
                style: OutlinedButton.styleFrom(
                  side: const BorderSide(color: Color(0xFFE0E0E0)),
                  padding: const EdgeInsets.symmetric(vertical: 12),
                ),
                child: const Text('Edit'),
              ),
            ),
          ),
        ],
      );
    }

    if (hasVideo) {
      return Container(
        height: 140,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(16),
          color: AppTheme.textMuted.withOpacity(0.08),
        ),
        child: Stack(
          children: [
            Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(Icons.videocam_rounded, size: 50, color: AppTheme.secondary),
                  const SizedBox(height: 8),
                  Text(
                    _selectedVideo?.name ?? 'Video selected',
                    style: TextStyle(color: AppTheme.textPrimary, fontSize: 12),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
              ),
            ),
            // Remove button
            Positioned(
              top: 12,
              right: 12,
              child: GestureDetector(
                onTap: _removeVideo,
                child: Container(
                  width: 40,
                  height: 40,
                  decoration: BoxDecoration(
                    color: Colors.black87,
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: const Icon(Icons.close_rounded, color: Colors.white, size: 20),
                ),
              ),
            ),
          ],
        ),
      );
    }

    return const SizedBox.shrink();
  }

  Widget _buildVideoPlaceholder() {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 20),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(16),
        color: AppTheme.textMuted.withOpacity(0.08),
      ),
      child: Row(
        children: [
          const Icon(Icons.videocam_rounded, color: AppTheme.secondary),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              'Video selected. Upload will use the chosen file.',
              style: TextStyle(color: AppTheme.textPrimary.withOpacity(0.8)),
            ),
          ),
          IconButton(
            icon: const Icon(Icons.close_rounded),
            onPressed: _clearSelection,
          ),
        ],
      ),
    );
  }

  Widget _buildImageEditor() {
    final current = _selectedImages![_activeImageIndex];

    return Container(
      color: Colors.black,
      child: Column(
        children: [
          // Header with close button
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Edit photo',
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w600,
                    color: Colors.white,
                  ),
                ),
                GestureDetector(
                  onTap: _clearSelection,
                  child: Container(
                    width: 32,
                    height: 32,
                    decoration: BoxDecoration(
                      color: Colors.white.withOpacity(0.2),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: const Icon(Icons.close_rounded, color: Colors.white, size: 18),
                  ),
                ),
              ],
            ),
          ),
          // Image display area
          Expanded(
            child: Center(
              child: Image.memory(
                current.editedBytes,
                fit: BoxFit.contain,
              ),
            ),
          ),
          // Bottom controls
          Container(
            color: Colors.black87,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                // Thumbnail carousel if multiple images
                if (_selectedImages!.length > 1)
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 16),
                    child: SizedBox(
                      height: 60,
                      child: ListView.separated(
                        scrollDirection: Axis.horizontal,
                        itemCount: _selectedImages!.length,
                        separatorBuilder: (_, __) => const SizedBox(width: 8),
                        itemBuilder: (context, index) {
                          final image = _selectedImages![index];
                          return GestureDetector(
                            onTap: () => _setActiveImage(index),
                            child: Container(
                              decoration: BoxDecoration(
                                borderRadius: BorderRadius.circular(8),
                                border: Border.all(
                                  color: index == _activeImageIndex
                                      ? AppTheme.primary
                                      : Colors.white30,
                                  width: 2,
                                ),
                              ),
                              child: ClipRRect(
                                borderRadius: BorderRadius.circular(6),
                                child: Image.memory(
                                  image.editedBytes,
                                  width: 60,
                                  height: 60,
                                  fit: BoxFit.cover,
                                ),
                              ),
                            ),
                          );
                        },
                      ),
                    ),
                  ),
                // Edit controls row
                SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: Padding(
                    padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 16),
                    child: Row(
                      children: [
                        // Crop
                        Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            InkWell(
                              onTap: _showCropOptions,
                              child: Container(
                                width: 48,
                                height: 48,
                                decoration: BoxDecoration(
                                  color: Colors.white.withOpacity(0.1),
                                  borderRadius: BorderRadius.circular(12),
                                ),
                                child: const Icon(Icons.crop_rounded, color: Colors.white, size: 24),
                              ),
                            ),
                            const SizedBox(height: 6),
                            const Text('Crop', style: TextStyle(color: Colors.white, fontSize: 11)),
                          ],
                        ),
                        const SizedBox(width: 12),
                        // Brightness
                        Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            InkWell(
                              onTap: _showBrightnessSlider,
                              child: Container(
                                width: 48,
                                height: 48,
                                decoration: BoxDecoration(
                                  color: Colors.white.withOpacity(0.1),
                                  borderRadius: BorderRadius.circular(12),
                                ),
                                child: const Icon(Icons.brightness_6_rounded, color: Colors.white, size: 24),
                              ),
                            ),
                            const SizedBox(height: 6),
                            const Text('Bright', style: TextStyle(color: Colors.white, fontSize: 11)),
                          ],
                        ),
                        const SizedBox(width: 12),
                        // Contrast
                        Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            InkWell(
                              onTap: _showContrastSlider,
                              child: Container(
                                width: 48,
                                height: 48,
                                decoration: BoxDecoration(
                                  color: Colors.white.withOpacity(0.1),
                                  borderRadius: BorderRadius.circular(12),
                                ),
                                child: const Icon(Icons.contrast_rounded, color: Colors.white, size: 24),
                              ),
                            ),
                            const SizedBox(height: 6),
                            const Text('Contrast', style: TextStyle(color: Colors.white, fontSize: 11)),
                          ],
                        ),
                        const SizedBox(width: 12),
                        // Filters
                        Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            InkWell(
                              onTap: _showFilterOptions,
                              child: Container(
                                width: 48,
                                height: 48,
                                decoration: BoxDecoration(
                                  color: Colors.white.withOpacity(0.1),
                                  borderRadius: BorderRadius.circular(12),
                                ),
                                child: const Icon(Icons.tune_rounded, color: Colors.white, size: 24),
                              ),
                            ),
                            const SizedBox(height: 6),
                            const Text('Filter', style: TextStyle(color: Colors.white, fontSize: 11)),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
                // Proceed button
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
                  child: SizedBox(
                    width: double.infinity,
                    child: ElevatedButton(
                      onPressed: _proceedToReview,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppTheme.primary,
                        padding: const EdgeInsets.symmetric(vertical: 12),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                      child: const Text(
                        'Proceed',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w600,
                          color: Colors.white,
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
    );
  }

  void _showCropOptions() {
    setState(() {
      _isCropping = true;
      _cropTop = 20;
      _cropLeft = 20;
      _cropWidth = 280;
      _cropHeight = 280;
    });

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.black87,
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setStateModal) {
            return Container(
              height: MediaQuery.of(context).size.height * 0.8,
              color: Colors.black87,
              child: Column(
                children: [
                  // Header
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text(
                          'Crop Image',
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.w600,
                            color: Colors.white,
                          ),
                        ),
                        GestureDetector(
                          onTap: () {
                            setState(() => _isCropping = false);
                            Navigator.pop(context);
                          },
                          child: const Icon(Icons.close_rounded, color: Colors.white),
                        ),
                      ],
                    ),
                  ),
                  // Crop area with handles
                  Expanded(
                    child: Center(
                      child: GestureDetector(
                        onPanUpdate: (details) {
                          setStateModal(() {
                            _cropLeft = (_cropLeft + details.delta.dx).clamp(0, 320 - _cropWidth);
                            _cropTop = (_cropTop + details.delta.dy).clamp(0, 320 - _cropHeight);
                          });
                        },
                        child: Container(
                          width: 320,
                          height: 320,
                          decoration: BoxDecoration(
                            border: Border.all(color: Colors.white30, width: 1),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Stack(
                            children: [
                              // Image
                              ClipRRect(
                                borderRadius: BorderRadius.circular(12),
                                child: Image.memory(
                                  _selectedImages![_activeImageIndex].editedBytes,
                                  fit: BoxFit.cover,
                                ),
                              ),
                              // Crop overlay (darkened area outside crop zone)
                              CustomPaint(
                                painter: CropOverlayPainter(
                                  cropRect: Rect.fromLTWH(_cropLeft, _cropTop, _cropWidth, _cropHeight),
                                ),
                                size: const Size(320, 320),
                              ),
                              // Top-left handle
                              Positioned(
                                left: _cropLeft,
                                top: _cropTop,
                                child: GestureDetector(
                                  onPanUpdate: (details) {
                                    setStateModal(() {
                                      final newLeft = (_cropLeft + details.delta.dx).clamp(0, _cropLeft + _cropWidth - 40).toDouble();
                                      final newTop = (_cropTop + details.delta.dy).clamp(0, _cropTop + _cropHeight - 40).toDouble();
                                      final widthDiff = _cropLeft - newLeft;
                                      final heightDiff = _cropTop - newTop;
                                      _cropLeft = newLeft;
                                      _cropTop = newTop;
                                      _cropWidth += widthDiff;
                                      _cropHeight += heightDiff;
                                    });
                                  },
                                  child: _buildLShapeHandle(),
                                ),
                              ),
                              // Bottom-right handle
                              Positioned(
                                left: _cropLeft + _cropWidth - 20,
                                top: _cropTop + _cropHeight - 20,
                                child: GestureDetector(
                                  onPanUpdate: (details) {
                                    setStateModal(() {
                                      final newWidth = (_cropWidth + details.delta.dx).clamp(40, 320 - _cropLeft).toDouble();
                                      final newHeight = (_cropHeight + details.delta.dy).clamp(40, 320 - _cropTop).toDouble();
                                      _cropWidth = newWidth;
                                      _cropHeight = newHeight;
                                    });
                                  },
                                  child: _buildLShapeHandle(),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
                  // Crop button
                  Padding(
                    padding: const EdgeInsets.fromLTRB(16, 12, 16, 20),
                    child: SizedBox(
                      width: double.infinity,
                      child: ElevatedButton(
                        onPressed: () {
                          _applyCrop();
                          setState(() => _isCropping = false);
                          Navigator.pop(context);
                        },
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppTheme.primary,
                          padding: const EdgeInsets.symmetric(vertical: 12),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                        child: const Text(
                          'Apply Crop',
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w600,
                            color: Colors.white,
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            );
          },
        );
      },
    );
  }

  Widget _buildLShapeHandle() {
    return Container(
      width: 20,
      height: 20,
      decoration: BoxDecoration(
        color: AppTheme.primary,
        borderRadius: BorderRadius.circular(3),
      ),
      child: CustomPaint(
        painter: LShapePainter(),
      ),
    );
  }

  void _applyCrop() {
    if (_selectedImages == null || _selectedImages!.isEmpty) return;

    final image = _selectedImages![_activeImageIndex];
    final decoded = img_lib.decodeImage(image.editedBytes);
    if (decoded == null) return;

    // Calculate crop coordinates based on the 320px display and actual image size
    final scaleX = decoded.width / 320;
    final scaleY = decoded.height / 320;

    final x = (_cropLeft * scaleX).round();
    final y = (_cropTop * scaleY).round();
    final width = (_cropWidth * scaleX).round();
    final height = (_cropHeight * scaleY).round();

    final croppedImage = img_lib.copyCrop(
      decoded,
      x: x,
      y: y,
      width: width,
      height: height,
    );

    final editedBytes = Uint8List.fromList(img_lib.encodeJpg(croppedImage, quality: 90));

    setState(() {
      _selectedImages![_activeImageIndex] = image.copyWith(
        editedBytes: editedBytes,
        originalBytes: editedBytes,
      );
    });
  }

  void _showBrightnessSlider() {
    final current = _selectedImages![_activeImageIndex];
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (context) {
        return Container(
          decoration: const BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.only(
              topLeft: Radius.circular(20),
              topRight: Radius.circular(20),
            ),
          ),
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Text(
                  'Brightness',
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.w600),
                ),
                const SizedBox(height: 20),
                Slider(
                  value: current.brightness.clamp(-100, 100),
                  min: -100,
                  max: 100,
                  onChanged: (value) => _updateCurrentImage(brightness: value),
                ),
                const SizedBox(height: 20),
              ],
            ),
          ),
        );
      },
    );
  }

  void _showContrastSlider() {
    final current = _selectedImages![_activeImageIndex];
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (context) {
        return Container(
          decoration: const BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.only(
              topLeft: Radius.circular(20),
              topRight: Radius.circular(20),
            ),
          ),
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Text(
                  'Contrast',
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.w600),
                ),
                const SizedBox(height: 20),
                Slider(
                  value: current.contrast.clamp(0.3, 2),
                  min: 0.3,
                  max: 2,
                  onChanged: (value) => _updateCurrentImage(contrast: value),
                ),
                const SizedBox(height: 20),
              ],
            ),
          ),
        );
      },
    );
  }

  void _showFilterOptions() {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (context) {
        return Container(
          decoration: const BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.only(
              topLeft: Radius.circular(20),
              topRight: Radius.circular(20),
            ),
          ),
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const Text(
                  'Filters',
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.w600),
                ),
                const SizedBox(height: 16),
                Wrap(
                  spacing: 8,
                  children: _filters.map((filter) {
                    final isSelected = _selectedImages![_activeImageIndex].filter == filter;
                    return FilterChip(
                      label: Text(filter),
                      selected: isSelected,
                      onSelected: (_) {
                        _updateCurrentImage(filter: filter);
                        Navigator.pop(context);
                      },
                      selectedColor: AppTheme.primary.withOpacity(0.3),
                      backgroundColor: Colors.grey[200],
                    );
                  }).toList(),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    // Show full-screen editor if images are selected and not in review mode
    if (_selectedImages != null && _selectedImages!.isNotEmpty && !_isReviewMode) {
      return _buildImageEditor();
    }

    // Otherwise show the normal bottom sheet (with slideshow if in review mode)
    return DraggableScrollableSheet(
      expand: false,
      initialChildSize: 0.75,
      minChildSize: 0.5,
      builder: (context, scrollController) {
        return Container(
          decoration: const BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.only(
              topLeft: Radius.circular(28),
              topRight: Radius.circular(28),
            ),
          ),
          child: SingleChildScrollView(
            controller: scrollController,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(0, 24, 0, 24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 20),
                    child: Text(
                      _isReviewMode ? 'Share your moment' : 'Add a moment',
                      style: TextStyle(
                        fontSize: _isReviewMode ? 18 : 24,
                        fontWeight: FontWeight.w800,
                        color: AppTheme.textPrimary,
                      ),
                    ),
                  ),
                  const SizedBox(height: 20),
                  if (_isReviewMode)
                    _buildReviewSlideshow()
                  else
                    _buildMediaArea(),
                  const SizedBox(height: 20),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 20),
                    child: TextField(
                      controller: _captionController,
                      maxLines: 4,
                      minLines: 3,
                      decoration: InputDecoration(
                        hintText: 'Write a caption...',
                        hintStyle: TextStyle(color: AppTheme.textMuted),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                          borderSide: const BorderSide(color: Color(0xFFE0E0E0)),
                        ),
                        enabledBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                          borderSide: const BorderSide(color: Color(0xFFE0E0E0)),
                        ),
                        focusedBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                          borderSide: const BorderSide(color: Color(0xFF4A4A4A)),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 20),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 20),
                    child: ElevatedButton(
                      onPressed: _isPosting ? null : (_isReviewMode ? _postMoment : null),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppTheme.primary,
                        disabledBackgroundColor: AppTheme.primary.withOpacity(0.5),
                        padding: const EdgeInsets.symmetric(vertical: 12),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                      child: _isPosting
                          ? const SizedBox(
                              height: 20,
                              width: 20,
                              child: CircularProgressIndicator(
                                strokeWidth: 2,
                                valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                              ),
                            )
                          : Text(
                              _isReviewMode ? 'Upload' : 'Post moment',
                              style: const TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.w600,
                                color: Colors.white,
                              ),
                            ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}

// Custom painter for crop overlay
class CropOverlayPainter extends CustomPainter {
  final Rect cropRect;

  CropOverlayPainter({required this.cropRect});

  @override
  void paint(Canvas canvas, Size size) {
    // Draw semi-transparent overlay
    final paint = Paint()
      ..color = Colors.black.withOpacity(0.5);

    // Top rectangle
    canvas.drawRect(
      Rect.fromLTWH(0, 0, size.width, cropRect.top),
      paint,
    );

    // Bottom rectangle
    canvas.drawRect(
      Rect.fromLTWH(0, cropRect.bottom, size.width, size.height - cropRect.bottom),
      paint,
    );

    // Left rectangle
    canvas.drawRect(
      Rect.fromLTWH(0, cropRect.top, cropRect.left, cropRect.height),
      paint,
    );

    // Right rectangle
    canvas.drawRect(
      Rect.fromLTWH(cropRect.right, cropRect.top, size.width - cropRect.right, cropRect.height),
      paint,
    );

    // Draw crop area border
    final borderPaint = Paint()
      ..color = Colors.white
      ..strokeWidth = 2
      ..style = PaintingStyle.stroke;

    canvas.drawRect(cropRect, borderPaint);
  }

  @override
  bool shouldRepaint(CropOverlayPainter oldDelegate) => true;
}

// Custom painter for L-shaped handles
class LShapePainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = Colors.white
      ..strokeWidth = 2
      ..style = PaintingStyle.stroke;

    // Draw L-shape
    canvas.drawLine(
      const Offset(0, 0),
      Offset(size.width, 0),
      paint,
    );
    canvas.drawLine(
      const Offset(0, 0),
      Offset(0, size.height),
      paint,
    );
  }

  @override
  bool shouldRepaint(LShapePainter oldDelegate) => false;
}

class _MediaButton extends StatelessWidget {
  final IconData icon;
  final String label;
  final Color color;
  final VoidCallback onTap;

  const _MediaButton({
    required this.icon,
    required this.label,
    required this.color,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(14),
        child: Container(
          height: 64,
          decoration: BoxDecoration(
            color: color.withAlpha(20),
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: color.withAlpha(77)),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(icon, color: color, size: 22),
              const SizedBox(width: 8),
              Text(
                label,
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                  color: color,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
