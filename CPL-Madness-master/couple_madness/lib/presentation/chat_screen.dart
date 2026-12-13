import 'dart:async';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:provider/provider.dart';
import '../data/seed_data.dart';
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
  int _recordingSec = 0;
  Timer? _recordingTimer;
  String? _playingVoiceId;

  static const _presetTracks = [
    (title: 'Sunset Slow Dance.mp3', subtitle: 'Romantic Lo-Fi · 3:24'),
    (title: 'Rainy Coffee Morning.mp3', subtitle: 'Acoustic Couple Mix · 2:58'),
    (title: 'Starlight Drive.mp3', subtitle: 'Chill Synthwave · 4:10'),
  ];

  static const _presetContacts = [
    (name: 'Priya Nair', phone: '+1 (555) 381-9204'),
    (name: 'Arjun Sharma', phone: '+1 (555) 602-8819'),
    (name: 'Chef Marco (Date Spot)', phone: '+1 (555) 219-4410'),
  ];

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

  Future<void> _pickImageOrVideo(AppState appState) async {
    final choice = await showDialog<String>(
      context: context,
      builder: (ctx) => SimpleDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: const Text('Choose Media Type',
            style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700)),
        children: [
          SimpleDialogOption(
            onPressed: () => Navigator.of(ctx).pop('image'),
            child: const Row(
              children: [
                Icon(Icons.photo_library, color: AppTheme.secondary),
                SizedBox(width: 10),
                Text('Photo from Gallery'),
              ],
            ),
          ),
          SimpleDialogOption(
            onPressed: () => Navigator.of(ctx).pop('video'),
            child: const Row(
              children: [
                Icon(Icons.video_library, color: AppTheme.primary),
                SizedBox(width: 10),
                Text('Video Clip'),
              ],
            ),
          ),
        ],
      ),
    );
    if (choice == null) return;

    try {
      if (choice == 'image') {
        final file = await _picker.pickImage(
          source: ImageSource.gallery,
          maxWidth: 1200,
          imageQuality: 85,
        );
        if (file == null) return;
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
      } else {
        final file = await _picker.pickVideo(source: ImageSource.gallery);
        if (file == null) return;
        appState.sendMessage(
          '🎬 ${file.name}',
          attachment: ChatAttachment(
            type: ChatAttachmentType.video,
            title: file.name,
            subtitle: 'Video clip ready to play',
          ),
        );
      }
      _scrollToBottom();
    } catch (_) {}
  }

  void _openMusicSheet(AppState appState) {
    final trackCtrl = TextEditingController();
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) => Container(
        decoration: const BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
        ),
        padding: EdgeInsets.fromLTRB(
            20, 20, 20, MediaQuery.of(ctx).viewInsets.bottom + 24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const Text(
              'Share Music Track',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
            ),
            const SizedBox(height: 12),
            ..._presetTracks.map(
              (t) => ListTile(
                contentPadding: EdgeInsets.zero,
                leading: const CircleAvatar(
                  backgroundColor: Color(0xFFFFF3E0),
                  child: Icon(Icons.music_note, color: AppTheme.warning),
                ),
                title: Text(t.title,
                    style: const TextStyle(
                        fontSize: 13.5, fontWeight: FontWeight.w700)),
                subtitle: Text(t.subtitle, style: const TextStyle(fontSize: 11.5)),
                trailing: const Icon(Icons.send, color: AppTheme.warning, size: 18),
                onTap: () {
                  appState.sendMessage(
                    '🎵 ${t.title}',
                    attachment: ChatAttachment(
                      type: ChatAttachmentType.music,
                      title: t.title,
                      subtitle: t.subtitle,
                    ),
                  );
                  Navigator.of(ctx).pop();
                  _scrollToBottom();
                },
              ),
            ),
            const Divider(),
            Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: trackCtrl,
                    decoration: const InputDecoration(
                      hintText: 'Or type song / audio name...',
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppTheme.warning,
                    foregroundColor: Colors.white,
                  ),
                  onPressed: () {
                    final title = trackCtrl.text.trim();
                    if (title.isEmpty) return;
                    appState.sendMessage(
                      '🎵 $title',
                      attachment: ChatAttachment(
                        type: ChatAttachmentType.music,
                        title: title,
                        subtitle: 'Shared audio track',
                      ),
                    );
                    Navigator.of(ctx).pop();
                    _scrollToBottom();
                  },
                  child: const Text('Send'),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  void _openContactSheet(AppState appState) {
    final nameCtrl = TextEditingController();
    final phoneCtrl = TextEditingController();
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) => Container(
        decoration: const BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
        ),
        padding: EdgeInsets.fromLTRB(
            20, 20, 20, MediaQuery.of(ctx).viewInsets.bottom + 24),
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const Text(
                'Share Contact',
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
              ),
              const SizedBox(height: 10),
              ..._presetContacts.map(
                (c) => ListTile(
                  contentPadding: EdgeInsets.zero,
                  leading: const CircleAvatar(
                    backgroundColor: Color(0xFFE8F8F0),
                    child: Icon(Icons.person, color: AppTheme.success),
                  ),
                  title: Text(c.name,
                      style: const TextStyle(
                          fontSize: 13.5, fontWeight: FontWeight.w700)),
                  subtitle: Text(c.phone, style: const TextStyle(fontSize: 11.5)),
                  trailing:
                      const Icon(Icons.send, color: AppTheme.success, size: 18),
                  onTap: () {
                    appState.sendMessage(
                      'Shared contact: ${c.name}',
                      attachment: ChatAttachment(
                        type: ChatAttachmentType.contact,
                        title: c.name,
                        subtitle: c.phone,
                      ),
                    );
                    Navigator.of(ctx).pop();
                    _scrollToBottom();
                  },
                ),
              ),
              const Divider(),
              TextField(
                controller: nameCtrl,
                decoration: const InputDecoration(labelText: 'Contact Name'),
              ),
              const SizedBox(height: 6),
              TextField(
                controller: phoneCtrl,
                keyboardType: TextInputType.phone,
                decoration: const InputDecoration(labelText: 'Phone Number'),
              ),
              const SizedBox(height: 12),
              ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppTheme.success,
                  foregroundColor: Colors.white,
                ),
                onPressed: () {
                  if (nameCtrl.text.trim().isEmpty ||
                      phoneCtrl.text.trim().isEmpty) {
                    return;
                  }
                  appState.sendMessage(
                    'Shared contact: ${nameCtrl.text.trim()}',
                    attachment: ChatAttachment(
                      type: ChatAttachmentType.contact,
                      title: nameCtrl.text.trim(),
                      subtitle: phoneCtrl.text.trim(),
                    ),
                  );
                  Navigator.of(ctx).pop();
                  _scrollToBottom();
                },
                child: const Text('Send Contact'),
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _openAttachmentMenu(AppState appState) {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (ctx) => Container(
        decoration: const BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
        ),
        padding: const EdgeInsets.fromLTRB(20, 20, 20, 28),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Share Attachment',
              style: TextStyle(fontSize: 15, fontWeight: FontWeight.w700),
            ),
            const SizedBox(height: 16),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [
                _AttachOption(
                  label: 'Camera',
                  icon: Icons.camera_alt,
                  color: AppTheme.primary,
                  onTap: () {
                    Navigator.of(ctx).pop();
                    _pickCamera(appState);
                  },
                ),
                _AttachOption(
                  label: 'Image / Video',
                  icon: Icons.perm_media,
                  color: AppTheme.secondary,
                  onTap: () {
                    Navigator.of(ctx).pop();
                    _pickImageOrVideo(appState);
                  },
                ),
                _AttachOption(
                  label: 'Music',
                  icon: Icons.music_note,
                  color: AppTheme.warning,
                  onTap: () {
                    Navigator.of(ctx).pop();
                    _openMusicSheet(appState);
                  },
                ),
                _AttachOption(
                  label: 'Contact',
                  icon: Icons.person_pin,
                  color: AppTheme.success,
                  onTap: () {
                    Navigator.of(ctx).pop();
                    _openContactSheet(appState);
                  },
                ),
              ],
            ),
          ],
        ),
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
              color: msg.isFromYou ? AppTheme.primary : Colors.white,
              borderRadius: BorderRadius.only(
                topLeft: const Radius.circular(18),
                topRight: const Radius.circular(18),
                bottomLeft: Radius.circular(msg.isFromYou ? 18 : 4),
                bottomRight: Radius.circular(msg.isFromYou ? 4 : 18),
              ),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.04),
                  blurRadius: 8,
                  offset: const Offset(0, 2),
                ),
              ],
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                if (msg.attachment != null) _buildAttachmentPreview(msg),
                if (msg.text.isNotEmpty)
                  Text(
                    msg.text,
                    style: TextStyle(
                      color: msg.isFromYou ? Colors.white : AppTheme.textPrimary,
                      fontSize: 14,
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

    return Scaffold(
      backgroundColor: AppTheme.background,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: AppTheme.textPrimary),
          onPressed: () => appState.navigate(AppRoute.home),
        ),
        title: Row(
          children: [
            CircleAvatar(
              radius: 18,
              backgroundImage: const NetworkImage(SeedData.partnerAvatarUrl),
              onBackgroundImageError: (_, __) {},
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    appState.connectedPartnerName,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w700,
                      color: AppTheme.textPrimary,
                    ),
                  ),
                  const Text(
                    'Online now',
                    style: TextStyle(
                      fontSize: 11,
                      color: AppTheme.success,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.call, color: AppTheme.primary),
            tooltip: 'Voice Call',
            onPressed: () => _startCall(appState, LiveKitCallMode.audio),
          ),
          IconButton(
            icon: const Icon(Icons.videocam, color: AppTheme.secondary),
            tooltip: 'Video Call',
            onPressed: () => _startCall(appState, LiveKitCallMode.video),
          ),
        ],
      ),
      body: Align(
        alignment: Alignment.topCenter,
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 760),
          child: Column(
            children: [
              Expanded(
                child: ListView(
                  controller: _scrollController,
                  padding: const EdgeInsets.fromLTRB(16, 12, 16, 16),
                  children: timelineWidgets,
                ),
              ),
              Container(
                padding: const EdgeInsets.fromLTRB(12, 10, 12, 92),
                color: Colors.white,
            child: _isRecordingVoice
                ? Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                    decoration: BoxDecoration(
                      color: const Color(0xFFFFF5F6),
                      borderRadius: BorderRadius.circular(28),
                      border:
                          Border.all(color: AppTheme.primary.withOpacity(0.3)),
                    ),
                    child: Row(
                      children: [
                        const Icon(Icons.fiber_manual_record,
                            color: AppTheme.primary, size: 14),
                        const SizedBox(width: 8),
                        Text(
                          'Recording ${_formatDuration(_recordingSec)}',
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
                          child: const Text('Send'),
                        ),
                      ],
                    ),
                  )
                : Row(
                    children: [
                      IconButton(
                        onPressed: () => _openAttachmentMenu(appState),
                        icon: const Icon(Icons.attach_file,
                            color: AppTheme.textSecondary),
                        tooltip: 'Attach Camera, Media, Music, Contact',
                      ),
                      Expanded(
                        child: TextField(
                          controller: _inputController,
                          onSubmitted: (_) => _send(),
                          decoration: InputDecoration(
                            hintText: 'Write a message...',
                            filled: true,
                            fillColor: AppTheme.background,
                            contentPadding: const EdgeInsets.symmetric(
                                horizontal: 16, vertical: 11),
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(24),
                              borderSide: BorderSide.none,
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 6),
                      InkWell(
                        onTap: _startVoiceRecording,
                        borderRadius: BorderRadius.circular(24),
                        child: Container(
                          width: 42,
                          height: 42,
                          decoration: BoxDecoration(
                            color: AppTheme.secondary.withOpacity(0.12),
                            shape: BoxShape.circle,
                          ),
                          child: const Icon(Icons.mic,
                              color: AppTheme.secondary, size: 20),
                        ),
                      ),
                      const SizedBox(width: 6),
                      InkWell(
                        onTap: _send,
                        borderRadius: BorderRadius.circular(24),
                        child: Container(
                          width: 42,
                          height: 42,
                          decoration: const BoxDecoration(
                            color: AppTheme.primary,
                            shape: BoxShape.circle,
                          ),
                          child: const Icon(Icons.send,
                              color: Colors.white, size: 18),
                        ),
                      ),
                    ],
                  ),
          ),
            ],
          ),
        ),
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
        padding: const EdgeInsets.all(6),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            CircleAvatar(
              radius: 24,
              backgroundColor: color,
              child: Icon(icon, color: Colors.white, size: 22),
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
