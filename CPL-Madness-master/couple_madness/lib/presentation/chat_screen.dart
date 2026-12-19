import 'dart:async';
import 'package:file_picker/file_picker.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_contacts/flutter_contacts.dart';
import 'package:image_picker/image_picker.dart';
import 'package:provider/provider.dart';
import '../data/seed_data.dart';
import '../l10n/app_localizations.dart';
import '../models/app_models.dart';
import '../state/app_state.dart';
import '../theme/app_theme.dart';
import '../widgets/livekit_call_sheet.dart';

class ChatScreen extends StatefulWidget {
  const ChatScreen({super.key});

  @override
  State<ChatScreen> createState() => _ChatScreenState();
}

class _ChatScreenState extends State<ChatScreen> {
  final _inputController = TextEditingController();
  final _scrollController = ScrollController();
  final ImagePicker _picker = ImagePicker();

  bool _isRecordingVoice = false;
  bool _showAttachMenu = false;
  int _recordingSec = 0;
  Timer? _recordingTimer;
  String? _playingVoiceId;

  @override
  void dispose() {
    _recordingTimer?.cancel();
    _inputController.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  void _scrollToBottom() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_scrollController.hasClients) {
        _scrollController.animateTo(
          _scrollController.position.maxScrollExtent,
          duration: const Duration(milliseconds: 220),
          curve: Curves.easeOut,
        );
      }
    });
  }

  Future<void> _startCall(AppState appState, LiveKitCallMode mode) async {
    final isFemale = appState.activeRole == PartnerRole.female;
    final result = await Navigator.of(context).push<String>(
      MaterialPageRoute(
        fullscreenDialog: true,
        builder: (_) => LiveKitCallSheet(
          mode: mode,
          partnerName: appState.connectedPartnerName,
          partnerAvatarUrl: SeedData.partnerAvatarUrl,
          participantName:
              isFemale ? appState.connectedPartnerName : appState.user.displayName,
          participantIdentity: isFemale ? 'partner-female' : appState.user.id,
          roomName: 'couplemadness-chat-room',
        ),
      ),
    );
    if (result != null && result.isNotEmpty && mounted) {
      appState.sendMessage(result);
      _scrollToBottom();
    }
  }

  void _send() {
    final text = _inputController.text.trim();
    if (text.isEmpty) return;
    context.read<AppState>().sendMessage(text);
    _inputController.clear();
    _scrollToBottom();
  }

  String _dateKey(DateTime d) {
    final local = d.toLocal();
    return '${local.year}-${local.month.toString().padLeft(2, '0')}-${local.day.toString().padLeft(2, '0')}';
  }

  String _formatDateRecord(DateTime d) {
    final local = d.toLocal();
    final now = DateTime.now();
    const months = [
      'Jan',
      'Feb',
      'Mar',
      'Apr',
      'May',
      'Jun',
      'Jul',
      'Aug',
      'Sep',
      'Oct',
      'Nov',
      'Dec',
    ];
    final datePart =
        '${local.day} ${months[local.month - 1]}${local.year != now.year ? ' ${local.year}' : ''}';
    final key = _dateKey(local);
    final todayKey = _dateKey(now);
    final yesterdayKey = _dateKey(now.subtract(const Duration(days: 1)));

    if (key == todayKey) return 'Today · $datePart';
    if (key == yesterdayKey) return 'Yesterday · $datePart';
    return datePart;
  }

  String _formatDuration(int secs) {
    final m = secs ~/ 60;
    final s = secs % 60;
    return '$m:${s.toString().padLeft(2, '0')}';
  }

  String _formatFileSize(int bytes) {
    if (bytes < 1024) return '$bytes B';
    if (bytes < 1024 * 1024) return '${(bytes / 1024).round()} KB';
    return '${(bytes / (1024 * 1024)).toStringAsFixed(1)} MB';
  }

  Future<void> _pickCamera(AppState appState) async {
    try {
      XFile? file;
      try {
        file = await _picker.pickImage(
          source: ImageSource.camera,
          maxWidth: 1200,
          imageQuality: 85,
        );
      } catch (_) {
        file = await _picker.pickImage(
          source: ImageSource.gallery,
          maxWidth: 1200,
          imageQuality: 85,
        );
      }
      if (file == null) return;
      final bytes = await file.readAsBytes();
      appState.sendMessage(
        '📷 Camera photo',
        attachment: ChatAttachment(
          type: ChatAttachmentType.image,
          title: file.name,
          subtitle: 'Camera capture',
          imageBytes: bytes,
        ),
      );
      _scrollToBottom();
    } catch (_) {}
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

  Future<void> _pickImageOrVideo(AppState appState) async {
    try {
      final file = await _picker.pickMedia(
        maxWidth: 1200,
        imageQuality: 85,
      );
      if (file == null) return;
      if (_isVideoXFile(file)) {
        appState.sendMessage(
          '🎬 ${file.name}',
          attachment: ChatAttachment(
            type: ChatAttachmentType.video,
            title: file.name,
            subtitle: 'Video clip ready to play',
            filePath: file.path,
          ),
        );
      } else {
        final bytes = await file.readAsBytes();
        appState.sendMessage(
          '',
          attachment: ChatAttachment(
            type: ChatAttachmentType.image,
            title: file.name,
            subtitle: 'Image',
            imageBytes: bytes,
          ),
        );
      }
      _scrollToBottom();
    } catch (_) {}
  }

  Future<void> _pickAudioFile(AppState appState) async {
    try {
      final result = await FilePicker.platform.pickFiles(
        type: FileType.audio,
        allowMultiple: false,
      );
      if (result == null || result.files.isEmpty) return;
      final file = result.files.first;
      final ext = (file.extension ?? '').toUpperCase();
      appState.sendMessage(
        '🎵 ${file.name}',
        attachment: ChatAttachment(
          type: ChatAttachmentType.music,
          title: file.name,
          subtitle: 'Audio · ${_formatFileSize(file.size)}',
          filePath: file.path,
          fileExt: ext.isNotEmpty ? ext : null,
        ),
      );
      _scrollToBottom();
    } catch (_) {}
  }

  Future<void> _pickDocumentFile(AppState appState) async {
    try {
      FilePickerResult? result;
      try {
        result = await FilePicker.platform.pickFiles(
          type: FileType.custom,
          allowedExtensions: const [
            'pdf',
            'doc',
            'docx',
            'ppt',
            'pptx',
            'xls',
            'xlsx',
            'txt',
            'csv',
            'rtf',
            'odt',
            'ods',
            'odp',
          ],
          allowMultiple: false,
        );
      } catch (_) {
        result = await FilePicker.platform.pickFiles(
          type: FileType.any,
          allowMultiple: false,
        );
      }
      if (result == null || result.files.isEmpty) return;
      final file = result.files.first;
      final ext = (file.extension ?? 'FILE').toUpperCase();
      const audioExts = {'MP3', 'M4A', 'WAV', 'AAC', 'OGG', 'FLAC'};
      if (audioExts.contains(ext)) {
        appState.sendMessage(
          '🎵 ${file.name}',
          attachment: ChatAttachment(
            type: ChatAttachmentType.music,
            title: file.name,
            subtitle: 'Audio · ${_formatFileSize(file.size)}',
            filePath: file.path,
            fileExt: ext,
          ),
        );
      } else {
        appState.sendMessage(
          '📄 ${file.name}',
          attachment: ChatAttachment(
            type: ChatAttachmentType.document,
            title: file.name,
            subtitle: '$ext · ${_formatFileSize(file.size)}',
            filePath: file.path,
            fileExt: ext,
          ),
        );
      }
      _scrollToBottom();
    } catch (_) {}
  }


  Future<void> _openContactSheet(AppState appState) async {
    await showDialog(
      context: context,
      barrierColor: Colors.black.withOpacity(0.45),
      builder: (ctx) => _ContactPickerDialog(
        onSendContact: (name, phone) {
          appState.sendMessage(
            'Shared contact: $name',
            attachment: ChatAttachment(
              type: ChatAttachmentType.contact,
              title: name,
              subtitle: phone,
            ),
          );
          Navigator.of(ctx).pop();
          _scrollToBottom();
        },
      ),
    );
  }

  void _startVoiceRecording() {
    _recordingTimer?.cancel();
    setState(() {
      _isRecordingVoice = true;
      _recordingSec = 0;
    });
    _recordingTimer = Timer.periodic(const Duration(seconds: 1), (_) {
      if (mounted) setState(() => _recordingSec++);
    });
  }

  void _stopVoiceRecording(AppState appState, {required bool send}) {
    _recordingTimer?.cancel();
    _recordingTimer = null;
    final dur = _recordingSec < 1 ? 1 : _recordingSec;
    setState(() {
      _isRecordingVoice = false;
      _recordingSec = 0;
    });
    if (send) {
      appState.sendMessage(
        '',
        attachment: ChatAttachment(
          type: ChatAttachmentType.voice,
          title: 'Voice message',
          subtitle: _formatDuration(dur),
          durationSec: dur,
        ),
      );
      _scrollToBottom();
    }
  }

  Widget _buildTicks(ChatMessageStatus? status) {
    final IconData iconData =
        status == ChatMessageStatus.sent || status == null
            ? Icons.done
            : Icons.done_all;
    final Color tickColor = status == ChatMessageStatus.read
        ? const Color(0xFF0284C7) // Double blue tick when read
        : const Color(0xFF111827); // Single/double black tick on sent/delivered
    return Container(
      margin: const EdgeInsets.only(left: 5),
      padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 1.5),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.90),
        borderRadius: BorderRadius.circular(10),
      ),
      child: Icon(iconData, size: 13.5, color: tickColor),
    );
  }

  Widget _buildAttachmentPreview(ChatMessage msg) {
    final att = msg.attachment!;
    final isYou = msg.isFromYou;

    if (att.type == ChatAttachmentType.image && att.imageBytes != null) {
      return Padding(
        padding: const EdgeInsets.only(bottom: 6),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(12),
          child: Image.memory(
            att.imageBytes!,
            width: 220,
            height: 170,
            fit: BoxFit.cover,
          ),
        ),
      );
    }

    if (att.type == ChatAttachmentType.video) {
      return Container(
        margin: const EdgeInsets.only(bottom: 6),
        padding: const EdgeInsets.all(10),
        decoration: BoxDecoration(
          color: isYou ? Colors.white.withOpacity(0.18) : const Color(0xFFF3E8FF),
          borderRadius: BorderRadius.circular(12),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.play_circle_fill, color: AppTheme.secondary, size: 28),
            const SizedBox(width: 8),
            Flexible(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    att.title,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: 12.5,
                      fontWeight: FontWeight.w700,
                      color: isYou ? Colors.white : AppTheme.textPrimary,
                    ),
                  ),
                  Text(
                    att.subtitle ?? 'Video clip',
                    style: TextStyle(
                      fontSize: 10.5,
                      color: isYou ? Colors.white70 : AppTheme.textSecondary,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      );
    }

    if (att.type == ChatAttachmentType.document) {
      return Container(
        margin: const EdgeInsets.only(bottom: 6),
        padding: const EdgeInsets.all(10),
        decoration: BoxDecoration(
          color:
              isYou ? Colors.white.withOpacity(0.18) : const Color(0xFFEEF0FF),
          borderRadius: BorderRadius.circular(12),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            const CircleAvatar(
              radius: 16,
              backgroundColor: Color(0xFF5F6CE2),
              child:
                  Icon(Icons.description_rounded, color: Colors.white, size: 17),
            ),
            const SizedBox(width: 8),
            Flexible(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    att.title,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: 12.5,
                      fontWeight: FontWeight.w700,
                      color: isYou ? Colors.white : AppTheme.textPrimary,
                    ),
                  ),
                  Text(
                    att.subtitle ?? 'Document',
                    style: TextStyle(
                      fontSize: 10.5,
                      color: isYou ? Colors.white70 : AppTheme.textSecondary,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      );
    }

    if (att.type == ChatAttachmentType.music) {
      return Container(
        margin: const EdgeInsets.only(bottom: 6),
        padding: const EdgeInsets.all(10),
        decoration: BoxDecoration(
          color: isYou ? Colors.white.withOpacity(0.18) : const Color(0xFFFFF8E1),
          borderRadius: BorderRadius.circular(12),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            const CircleAvatar(
              radius: 16,
              backgroundColor: AppTheme.warning,
              child: Icon(Icons.music_note, color: Colors.white, size: 17),
            ),
            const SizedBox(width: 8),
            Flexible(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    att.title,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: 12.5,
                      fontWeight: FontWeight.w700,
                      color: isYou ? Colors.white : AppTheme.textPrimary,
                    ),
                  ),
                  Text(
                    att.subtitle ?? 'Audio track',
                    style: TextStyle(
                      fontSize: 10.5,
                      color: isYou ? Colors.white70 : AppTheme.textSecondary,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      );
    }

    if (att.type == ChatAttachmentType.contact) {
      return Container(
        margin: const EdgeInsets.only(bottom: 6),
        padding: const EdgeInsets.all(10),
        decoration: BoxDecoration(
          color: isYou ? Colors.white.withOpacity(0.18) : const Color(0xFFE8F8F0),
          borderRadius: BorderRadius.circular(12),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            const CircleAvatar(
              radius: 17,
              backgroundColor: AppTheme.success,
              child: Icon(Icons.person, color: Colors.white, size: 18),
            ),
            const SizedBox(width: 10),
            Flexible(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    att.title,
                    style: TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w700,
                      color: isYou ? Colors.white : AppTheme.textPrimary,
                    ),
                  ),
                  Text(
                    att.subtitle ?? '',
                    style: TextStyle(
                      fontSize: 11,
                      color: isYou ? Colors.white70 : AppTheme.textSecondary,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      );
    }

    // Voice recording bubble
    final isPlaying = _playingVoiceId == msg.id;
    return InkWell(
      onTap: () => setState(() => _playingVoiceId = isPlaying ? null : msg.id),
      borderRadius: BorderRadius.circular(12),
      child: Container(
        margin: const EdgeInsets.only(bottom: 4),
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
        decoration: BoxDecoration(
          color: isYou ? Colors.white.withOpacity(0.18) : const Color(0xFFFFEFF2),
          borderRadius: BorderRadius.circular(12),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              isPlaying ? Icons.pause_circle_filled : Icons.play_circle_filled,
              color: isYou ? Colors.white : AppTheme.primary,
              size: 28,
            ),
            const SizedBox(width: 8),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  att.title,
                  style: TextStyle(
                    fontSize: 12.5,
                    fontWeight: FontWeight.w700,
                    color: isYou ? Colors.white : AppTheme.textPrimary,
                  ),
                ),
                Text(
                  '${isPlaying ? 'Playing · ' : ''}${att.subtitle ?? '0:01'}',
                  style: TextStyle(
                    fontSize: 10.5,
                    color: isYou ? Colors.white70 : AppTheme.textSecondary,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final appState = context.watch<AppState>();
    final l10n = context.l10n;
    String lastDateKey = '';

    final timelineWidgets = <Widget>[];
    for (final msg in appState.messages) {
      final key = _dateKey(msg.sentAt);
      if (key != lastDateKey) {
        lastDateKey = key;
        timelineWidgets.add(
          Center(
            child: Container(
              margin: const EdgeInsets.symmetric(vertical: 10),
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 5),
              decoration: BoxDecoration(
                color: const Color(0xFFE5E7EB),
                borderRadius: BorderRadius.circular(14),
              ),
              child: Text(
                _formatDateRecord(msg.sentAt),
                style: const TextStyle(
                  fontSize: 11.5,
                  fontWeight: FontWeight.w700,
                  color: Color(0xFF4B5563),
                ),
              ),
            ),
          ),
        );
      }

      timelineWidgets.add(
        Align(
          alignment:
              msg.isFromYou ? Alignment.centerRight : Alignment.centerLeft,
          child: Container(
            margin: const EdgeInsets.only(bottom: 10),
            constraints: BoxConstraints(
              maxWidth: MediaQuery.of(context).size.width * 0.74,
            ),
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
            decoration: BoxDecoration(
              color: msg.isFromYou
                  ? AppTheme.primary
                  : AppTheme.secondary.withOpacity(0.18),
              borderRadius: BorderRadius.circular(16),
            ),
            child: Column(
              crossAxisAlignment: msg.isFromYou
                  ? CrossAxisAlignment.end
                  : CrossAxisAlignment.start,
              children: [
                if (msg.attachment != null) _buildAttachmentPreview(msg),
                if (msg.text.isNotEmpty)
                  Text(
                    msg.text,
                    style: TextStyle(
                      color: msg.isFromYou ? Colors.white : AppTheme.textPrimary,
                      fontSize: 14,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                const SizedBox(height: 4),
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      msg.timestamp,
                      style: TextStyle(
                        fontSize: 10,
                        color:
                            msg.isFromYou ? Colors.white70 : AppTheme.textMuted,
                      ),
                    ),
                    if (msg.isFromYou) _buildTicks(msg.status),
                  ],
                ),
              ],
            ),
          ),
        ),
      );
    }

    final topInset = MediaQuery.of(context).padding.top;
    final bottomInset = MediaQuery.of(context).padding.bottom;

    return Scaffold(
      backgroundColor: AppTheme.background,
      body: Column(
        children: [
          // Pink Header matching ds2
          Container(
            padding: EdgeInsets.only(top: topInset),
            decoration: BoxDecoration(
              color: AppTheme.primary,
              boxShadow: [
                BoxShadow(
                  color: AppTheme.primary.withOpacity(0.18),
                  blurRadius: 8,
                  offset: const Offset(0, 2),
                ),
              ],
            ),
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 860),
                child: SizedBox(
                  height: 58,
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 10),
                    child: Row(
                      children: [
                        Material(
                          color: Colors.transparent,
                          shape: const CircleBorder(),
                          child: InkWell(
                            customBorder: const CircleBorder(),
                            onTap: () => appState.navigate(AppRoute.home),
                            child: const SizedBox(
                              width: 38,
                              height: 38,
                              child: Icon(Icons.arrow_back_rounded,
                                  color: Colors.white, size: 22),
                            ),
                          ),
                        ),
                        const SizedBox(width: 6),
                        Stack(
                          children: [
                            CircleAvatar(
                              radius: 18,
                              backgroundImage:
                                  const NetworkImage(SeedData.partnerAvatarUrl),
                              onBackgroundImageError: (_, __) {},
                            ),
                            Positioned(
                              right: 0,
                              bottom: 0,
                              child: Container(
                                width: 11,
                                height: 11,
                                decoration: BoxDecoration(
                                  color: AppTheme.success,
                                  shape: BoxShape.circle,
                                  border: Border.all(
                                      color: Colors.white, width: 1.8),
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                appState.connectedPartnerName,
                                overflow: TextOverflow.ellipsis,
                                style: const TextStyle(
                                  fontSize: 15.5,
                                  fontWeight: FontWeight.w700,
                                  color: Colors.white,
                                ),
                              ),
                              Text(
                                l10n.activeNow,
                                style: const TextStyle(
                                  fontSize: 11.5,
                                  color: Colors.white70,
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                            ],
                          ),
                        ),
                        Material(
                          color: Colors.white.withOpacity(0.16),
                          shape: const CircleBorder(),
                          child: InkWell(
                            customBorder: const CircleBorder(),
                            onTap: () =>
                                _startCall(appState, LiveKitCallMode.audio),
                            child: const SizedBox(
                              width: 36,
                              height: 36,
                              child: Icon(Icons.call_outlined,
                                  color: Colors.white, size: 18),
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),
                        Material(
                          color: Colors.white.withOpacity(0.16),
                          shape: const CircleBorder(),
                          child: InkWell(
                            customBorder: const CircleBorder(),
                            onTap: () =>
                                _startCall(appState, LiveKitCallMode.video),
                            child: const SizedBox(
                              width: 36,
                              height: 36,
                              child: Icon(Icons.videocam_outlined,
                                  color: Colors.white, size: 19),
                            ),
                          ),
                        ),
                        const SizedBox(width: 6),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),

          Expanded(
            child: Align(
              alignment: Alignment.topCenter,
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 860),
                child: Column(
                  children: [
                    Expanded(
                      child: ListView(
                        controller: _scrollController,
                        padding: const EdgeInsets.fromLTRB(16, 12, 16, 16),
                        children: timelineWidgets,
                      ),
                    ),

                    // Floating Share Attachment card directly above input bar (ds2)
                    if (_showAttachMenu)
                      Padding(
                        padding: const EdgeInsets.fromLTRB(14, 0, 14, 10),
                        child: Container(
                          padding: const EdgeInsets.fromLTRB(18, 14, 14, 16),
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(18),
                            border: Border.all(color: const Color(0xFFF0F0F0)),
                            boxShadow: [
                              BoxShadow(
                                color: Colors.black.withOpacity(0.10),
                                blurRadius: 24,
                                offset: const Offset(0, 8),
                              ),
                            ],
                          ),
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Row(
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceBetween,
                                children: [
                                  Text(
                                    l10n.shareAttachment,
                                    style: const TextStyle(
                                      fontSize: 12.5,
                                      fontWeight: FontWeight.w700,
                                      color: AppTheme.textPrimary,
                                    ),
                                  ),
                                  InkWell(
                                    onTap: () =>
                                        setState(() => _showAttachMenu = false),
                                    borderRadius: BorderRadius.circular(14),
                                    child: const Padding(
                                      padding: EdgeInsets.all(4),
                                      child: Icon(
                                        Icons.close,
                                        size: 17,
                                        color: AppTheme.textMuted,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 12),
                              Row(
                                children: [
                                  Expanded(
                                    child: Center(
                                      child: _AttachOption(
                                        label: l10n.camera,
                                        icon: Icons.camera_alt_outlined,
                                        color: AppTheme.primary,
                                        onTap: () {
                                          setState(
                                              () => _showAttachMenu = false);
                                          _pickCamera(appState);
                                        },
                                      ),
                                    ),
                                  ),
                                  Expanded(
                                    child: Center(
                                      child: _AttachOption(
                                        label: l10n.gallery,
                                        icon: Icons.image_outlined,
                                        color: AppTheme.secondary,
                                        onTap: () {
                                          setState(
                                              () => _showAttachMenu = false);
                                          _pickImageOrVideo(appState);
                                        },
                                      ),
                                    ),
                                  ),
                                  Expanded(
                                    child: Center(
                                      child: _AttachOption(
                                        label: l10n.document,
                                        icon: Icons.description_outlined,
                                        color: const Color(0xFF5F6CE2),
                                        onTap: () {
                                          setState(
                                              () => _showAttachMenu = false);
                                          _pickDocumentFile(appState);
                                        },
                                      ),
                                    ),
                                  ),
                                  Expanded(
                                    child: Center(
                                      child: _AttachOption(
                                        label: l10n.audio,
                                        icon: Icons.audiotrack_outlined,
                                        color: AppTheme.warning,
                                        onTap: () {
                                          setState(
                                              () => _showAttachMenu = false);
                                          _pickAudioFile(appState);
                                        },
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 8),
                              Row(
                                children: [
                                  Expanded(
                                    child: Center(
                                      child: _AttachOption(
                                        label: l10n.contact,
                                        icon: Icons.person_outline_rounded,
                                        color: AppTheme.success,
                                        onTap: () {
                                          setState(
                                              () => _showAttachMenu = false);
                                          _openContactSheet(appState);
                                        },
                                      ),
                                    ),
                                  ),
                                  const Expanded(child: SizedBox.shrink()),
                                  const Expanded(child: SizedBox.shrink()),
                                  const Expanded(child: SizedBox.shrink()),
                                ],
                              ),
                            ],
                          ),
                        ),
                      ),
                  ],
                ),
              ),
            ),
          ),

          // Full-width bottom Composer Bar matching ds2
          Container(
            width: double.infinity,
            decoration: const BoxDecoration(
              color: Colors.white,
              border: Border(
                top: BorderSide(color: Color(0xFFE5E7EB), width: 1),
              ),
            ),
            padding: EdgeInsets.fromLTRB(
              14,
              10,
              14,
              12 + (bottomInset > 0 ? bottomInset : 4),
            ),
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 860),
                child: _isRecordingVoice
                    ? Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 14, vertical: 8),
                        decoration: BoxDecoration(
                          color: const Color(0xFFFFF5F6),
                          borderRadius: BorderRadius.circular(28),
                          border: Border.all(
                              color: AppTheme.primary.withOpacity(0.3)),
                        ),
                        child: Row(
                          children: [
                            const Icon(Icons.fiber_manual_record,
                                color: AppTheme.primary, size: 14),
                            const SizedBox(width: 8),
                            Text(
                              '${l10n.recording} ${_formatDuration(_recordingSec)}',
                              style: const TextStyle(
                                fontSize: 13,
                                fontWeight: FontWeight.w700,
                                color: AppTheme.textPrimary,
                              ),
                            ),
                            const Spacer(),
                            IconButton(
                              onPressed: () =>
                                  _stopVoiceRecording(appState, send: false),
                              icon: const Icon(Icons.delete_outline,
                                  color: AppTheme.danger),
                              tooltip: 'Cancel voice note',
                            ),
                            ElevatedButton(
                              onPressed: () =>
                                  _stopVoiceRecording(appState, send: true),
                              style: ElevatedButton.styleFrom(
                                backgroundColor: AppTheme.primary,
                                foregroundColor: Colors.white,
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(20),
                                ),
                              ),
                              child: Text(l10n.send),
                            ),
                          ],
                        ),
                      )
                    : Row(
                        children: [
                          InkWell(
                            onTap: () => setState(
                                () => _showAttachMenu = !_showAttachMenu),
                            borderRadius: BorderRadius.circular(22),
                            child: Container(
                              width: 40,
                              height: 40,
                              decoration: BoxDecoration(
                                color: _showAttachMenu
                                    ? AppTheme.primary.withOpacity(0.14)
                                    : const Color(0xFFF3F4F6),
                                shape: BoxShape.circle,
                              ),
                              child: Icon(
                                Icons.attach_file_rounded,
                                color: _showAttachMenu
                                    ? AppTheme.primary
                                    : AppTheme.textSecondary,
                                size: 20,
                              ),
                            ),
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: TextField(
                              controller: _inputController,
                              onSubmitted: (_) => _send(),
                              style: const TextStyle(fontSize: 14),
                              decoration: InputDecoration(
                                hintText: l10n.typeMessageHint,
                                hintStyle: const TextStyle(
                                  fontSize: 13.5,
                                  color: AppTheme.textMuted,
                                ),
                                filled: true,
                                fillColor: const Color(0xFFF3F4F6),
                                contentPadding: const EdgeInsets.symmetric(
                                    horizontal: 18, vertical: 11),
                                border: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(24),
                                  borderSide: BorderSide.none,
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(width: 8),
                          InkWell(
                            onTap: _startVoiceRecording,
                            borderRadius: BorderRadius.circular(22),
                            child: Container(
                              width: 40,
                              height: 40,
                              decoration: BoxDecoration(
                                color: AppTheme.secondary.withOpacity(0.12),
                                shape: BoxShape.circle,
                              ),
                              child: const Icon(Icons.mic_none_rounded,
                                  color: AppTheme.secondary, size: 20),
                            ),
                          ),
                          const SizedBox(width: 8),
                          InkWell(
                            onTap: _send,
                            borderRadius: BorderRadius.circular(22),
                            child: Container(
                              width: 40,
                              height: 40,
                              decoration: const BoxDecoration(
                                color: AppTheme.primary,
                                shape: BoxShape.circle,
                              ),
                              child: const Icon(Icons.send_rounded,
                                  color: Colors.white, size: 18),
                            ),
                          ),
                        ],
                      ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _AttachOption extends StatelessWidget {
  final String label;
  final IconData icon;
  final Color color;
  final VoidCallback onTap;

  const _AttachOption({
    required this.label,
    required this.icon,
    required this.color,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(14),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 44,
              height: 44,
              decoration: BoxDecoration(
                color: color,
                shape: BoxShape.circle,
                boxShadow: [
                  BoxShadow(
                    color: color.withOpacity(0.25),
                    blurRadius: 8,
                    offset: const Offset(0, 3),
                  ),
                ],
              ),
              child: Icon(icon, color: Colors.white, size: 21),
            ),
            const SizedBox(height: 6),
            Text(
              label,
              style: const TextStyle(
                fontSize: 11.5,
                fontWeight: FontWeight.w600,
                color: AppTheme.textPrimary,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ContactPickerDialog extends StatefulWidget {
  final void Function(String name, String phone) onSendContact;

  const _ContactPickerDialog({required this.onSendContact});

  @override
  State<_ContactPickerDialog> createState() => _ContactPickerDialogState();
}

class _ContactPickerDialogState extends State<_ContactPickerDialog> {
  static const _contactsChannel = MethodChannel('com.couplemadness.app/contacts');
  static List<({String name, String phone})>? _cachedContacts;

  final _searchCtrl = TextEditingController();
  bool _loading = true;
  bool _permissionDenied = false;
  List<({String name, String phone})> _contacts = [];
  String _query = '';

  @override
  void initState() {
    super.initState();
    final cached = _cachedContacts;
    if (cached != null && cached.isNotEmpty) {
      _contacts = cached;
      _loading = false;
    } else {
      _loadContacts();
    }
  }

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
  }

  Future<void> _loadContacts() async {
    setState(() {
      _loading = true;
      _permissionDenied = false;
    });
    try {
      final parsed = <({String name, String phone})>[];
      final nonPhoneChars = RegExp(r'[^0-9+]');
      final hasLetterRegex = RegExp(r'[A-Za-z\u00C0-\u024F\u0900-\u097F]');
      bool isPhoneOnlyLabel(String label, String normPhone) {
        final t = label.trim();
        if (t.isEmpty) return true;
        final normLabel = t.replaceAll(nonPhoneChars, '');
        if (normLabel.isNotEmpty && normLabel == normPhone) return true;
        return !hasLetterRegex.hasMatch(t) && RegExp(r'\d').hasMatch(t);
      }

      if (!kIsWeb && defaultTargetPlatform == TargetPlatform.android) {
        final rawList = await _contactsChannel
            .invokeMethod<List<dynamic>>('getPhoneContacts')
            .timeout(const Duration(seconds: 15));
        if (rawList != null) {
          for (final item in rawList) {
            if (item is Map) {
              final name = (item['name'] ?? '').toString().trim();
              final phone = (item['phone'] ?? '').toString().trim();
              if (phone.isEmpty || name.isEmpty) continue;
              parsed.add((name: name, phone: phone));
            }
          }
        }
      } else {
        final granted = await FlutterContacts.requestPermission(readonly: true)
            .timeout(const Duration(seconds: 15));
        if (!granted) {
          if (mounted) {
            setState(() {
              _loading = false;
              _permissionDenied = true;
            });
          }
          return;
        }
        final raw = await FlutterContacts.getContacts(
          withProperties: true,
          withThumbnail: false,
          withPhoto: false,
        ).timeout(const Duration(seconds: 15));
        final seen = <String>{};
        for (final c in raw) {
          if (c.phones.isEmpty) continue;
          final phone = c.phones.first.number.trim();
          final normPhone = phone.replaceAll(nonPhoneChars, '');
          if (phone.isEmpty || normPhone.isEmpty) continue;
          final structured =
              '${c.name.first.trim()} ${c.name.last.trim()}'.trim();
          final candidate =
              structured.isNotEmpty ? structured : c.displayName.trim();
          if (isPhoneOnlyLabel(candidate, normPhone)) continue;
          final key = '${candidate.toLowerCase()}|$normPhone';
          if (seen.add(key)) {
            parsed.add((name: candidate, phone: phone));
          }
        }
        parsed.sort(
            (a, b) => a.name.toLowerCase().compareTo(b.name.toLowerCase()));
      }
      _cachedContacts = parsed;
      if (mounted) {
        setState(() {
          _contacts = parsed;
          _loading = false;
        });
      }
    } catch (_) {
      if (mounted) {
        setState(() {
          _loading = false;
          _permissionDenied = true;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final q = _query.trim().toLowerCase();
    final filtered = q.isEmpty
        ? _contacts
        : _contacts
            .where((c) =>
                c.name.toLowerCase().contains(q) ||
                c.phone.toLowerCase().contains(q))
            .toList();

    return Dialog(
      backgroundColor: Colors.white,
      elevation: 0,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
      insetPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 24),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 420, maxHeight: 520),
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Row(
                    children: [
                      Icon(Icons.person_pin_rounded,
                          color: AppTheme.success, size: 20),
                      SizedBox(width: 8),
                      Text(
                        'Share Contact',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w700,
                          color: AppTheme.textPrimary,
                        ),
                      ),
                    ],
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
              const SizedBox(height: 12),
              TextField(
                controller: _searchCtrl,
                onChanged: (v) => setState(() => _query = v),
                style: const TextStyle(fontSize: 13),
                decoration: InputDecoration(
                  hintText: 'Search contacts...',
                  hintStyle: const TextStyle(
                      fontSize: 12.5, color: AppTheme.textMuted),
                  prefixIcon: const Icon(Icons.search_rounded,
                      size: 18, color: AppTheme.textMuted),
                  suffixIcon: _query.isNotEmpty
                      ? IconButton(
                          icon: const Icon(Icons.close_rounded,
                              size: 16, color: AppTheme.textMuted),
                          onPressed: () {
                            _searchCtrl.clear();
                            setState(() => _query = '');
                          },
                        )
                      : null,
                  filled: true,
                  fillColor: Colors.white,
                  contentPadding: const EdgeInsets.symmetric(
                      horizontal: 12, vertical: 10),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: const BorderSide(color: Color(0xFFE0E0E0)),
                  ),
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: const BorderSide(color: Color(0xFFE0E0E0)),
                  ),
                ),
              ),
              const SizedBox(height: 12),
              Flexible(
                child: _loading
                    ? const Padding(
                        padding: EdgeInsets.symmetric(vertical: 32),
                        child: Center(
                          child: CircularProgressIndicator(
                            strokeWidth: 2.5,
                            color: AppTheme.success,
                          ),
                        ),
                      )
                    : _permissionDenied
                        ? Padding(
                            padding: const EdgeInsets.symmetric(vertical: 24),
                            child: Column(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                const Text(
                                  'Allow contacts permission to view and share your contacts.',
                                  textAlign: TextAlign.center,
                                  style: TextStyle(
                                    fontSize: 13,
                                    color: AppTheme.textSecondary,
                                  ),
                                ),
                                const SizedBox(height: 12),
                                Material(
                                  color: AppTheme.success,
                                  borderRadius: BorderRadius.circular(12),
                                  child: InkWell(
                                    borderRadius: BorderRadius.circular(12),
                                    onTap: _loadContacts,
                                    child: const Padding(
                                      padding: EdgeInsets.symmetric(
                                          horizontal: 18, vertical: 10),
                                      child: Text(
                                        'Allow Access',
                                        style: TextStyle(
                                          color: Colors.white,
                                          fontSize: 13,
                                          fontWeight: FontWeight.w700,
                                        ),
                                      ),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          )
                        : filtered.isEmpty
                            ? const Padding(
                                padding: EdgeInsets.symmetric(vertical: 28),
                                child: Center(
                                  child: Text(
                                    'No matching contacts found.',
                                    style: TextStyle(
                                      fontSize: 13,
                                      color: AppTheme.textSecondary,
                                    ),
                                  ),
                                ),
                              )
                            : ListView.separated(
                                shrinkWrap: true,
                                itemCount: filtered.length,
                                separatorBuilder: (_, __) =>
                                    const SizedBox(height: 8),
                                itemBuilder: (_, idx) {
                                  final c = filtered[idx];
                                  return InkWell(
                                    borderRadius: BorderRadius.circular(12),
                                    onTap: () =>
                                        widget.onSendContact(c.name, c.phone),
                                    child: Container(
                                      padding: const EdgeInsets.all(10),
                                      decoration: BoxDecoration(
                                        borderRadius: BorderRadius.circular(12),
                                        border: Border.all(
                                            color: const Color(0xFFF0F0F0)),
                                      ),
                                      child: Row(
                                        children: [
                                          const CircleAvatar(
                                            radius: 18,
                                            backgroundColor: Color(0xFFE8F8F0),
                                            child: Icon(Icons.person,
                                                color: AppTheme.success,
                                                size: 18),
                                          ),
                                          const SizedBox(width: 10),
                                          Expanded(
                                            child: Column(
                                              crossAxisAlignment:
                                                  CrossAxisAlignment.start,
                                              children: [
                                                Text(
                                                  c.name,
                                                  maxLines: 1,
                                                  overflow:
                                                      TextOverflow.ellipsis,
                                                  style: const TextStyle(
                                                    fontSize: 13,
                                                    fontWeight: FontWeight.w700,
                                                    color: AppTheme.textPrimary,
                                                  ),
                                                ),
                                                Text(
                                                  c.phone,
                                                  maxLines: 1,
                                                  overflow:
                                                      TextOverflow.ellipsis,
                                                  style: const TextStyle(
                                                    fontSize: 11,
                                                    color:
                                                        AppTheme.textSecondary,
                                                  ),
                                                ),
                                              ],
                                            ),
                                          ),
                                          const Icon(Icons.send_rounded,
                                              color: AppTheme.success,
                                              size: 17),
                                        ],
                                      ),
                                    ),
                                  );
                                },
                              ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

