import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:provider/provider.dart';
import '../data/seed_data.dart';
import '../models/app_models.dart';
import '../state/app_state.dart';
import '../theme/app_theme.dart';
import '../widgets/status_badge.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  final ImagePicker _picker = ImagePicker();
  final GlobalKey _settingsKey = GlobalKey();

  Future<void> _pickImage(AppState appState, {required bool isAvatar}) async {
    try {
      final file = await _picker.pickImage(
        source: ImageSource.gallery,
        maxWidth: 1200,
        imageQuality: 85,
      );
      if (file == null) return;
      final bytes = await file.readAsBytes();
      if (isAvatar) {
        appState.updateProfile(avatarBytes: bytes);
      } else {
        appState.updateProfile(coverBytes: bytes);
      }
      appState.showToast('Photo updated!', AppTheme.success);
    } catch (_) {}
  }

  void _openPinDialog(BuildContext context, AppState appState,
      {required String mode}) {
    final currentCtrl = TextEditingController();
    final newCtrl = TextEditingController();
    final confirmCtrl = TextEditingController();
    String localError = '';

    showDialog(
      context: context,
      builder: (_) => StatefulBuilder(
        builder: (ctx, setLocal) => AlertDialog(
          shape:
              RoundedRectangleBorder(borderRadius: BorderRadius.circular(22)),
          title: Text(
            mode == 'enable'
                ? 'Set 4-Digit App PIN'
                : mode == 'change'
                    ? 'Change 4-Digit PIN'
                    : 'Disable App PIN Lock',
            style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
          ),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (mode != 'enable') ...[
                TextField(
                  controller: currentCtrl,
                  keyboardType: TextInputType.number,
                  maxLength: 4,
                  obscureText: true,
                  decoration:
                      const InputDecoration(labelText: 'Current 4-digit PIN'),
                ),
                const SizedBox(height: 8),
              ],
              if (mode != 'disable') ...[
                TextField(
                  controller: newCtrl,
                  keyboardType: TextInputType.number,
                  maxLength: 4,
                  obscureText: true,
                  decoration:
                      const InputDecoration(labelText: 'New 4-digit PIN'),
                ),
                const SizedBox(height: 8),
                TextField(
                  controller: confirmCtrl,
                  keyboardType: TextInputType.number,
                  maxLength: 4,
                  obscureText: true,
                  decoration:
                      const InputDecoration(labelText: 'Confirm 4-digit PIN'),
                ),
              ],
              if (localError.isNotEmpty)
                Padding(
                  padding: const EdgeInsets.only(top: 6),
                  child: Text(
                    localError,
                    style: const TextStyle(
                      color: AppTheme.danger,
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(ctx).pop(),
              child: const Text('Cancel'),
            ),
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor:
                    mode == 'disable' ? AppTheme.danger : AppTheme.primary,
                foregroundColor: Colors.white,
              ),
              onPressed: () async {
                final pinRegex = RegExp(r'^\d{4}$');
                if (mode == 'enable') {
                  if (!pinRegex.hasMatch(newCtrl.text)) {
                    setLocal(() => localError = 'Enter exactly 4 digits.');
                    return;
                  }
                  if (newCtrl.text != confirmCtrl.text) {
                    setLocal(() => localError = 'PINs do not match.');
                    return;
                  }
                  await appState.enablePinLock(newCtrl.text);
                  if (ctx.mounted) Navigator.of(ctx).pop();
                } else if (mode == 'change') {
                  if (!pinRegex.hasMatch(newCtrl.text) ||
                      newCtrl.text != confirmCtrl.text) {
                    setLocal(
                        () => localError = 'Enter matching 4-digit new PIN.');
                    return;
                  }
                  final ok = await appState.changePinLock(
                      currentCtrl.text, newCtrl.text);
                  if (!ok) {
                    setLocal(() => localError = 'Current PIN is incorrect.');
                    return;
                  }
                  if (ctx.mounted) Navigator.of(ctx).pop();
                } else {
                  final ok = await appState.disablePinLock(currentCtrl.text);
                  if (!ok) {
                    setLocal(() => localError = 'Current PIN is incorrect.');
                    return;
                  }
                  if (ctx.mounted) Navigator.of(ctx).pop();
                }
              },
              child: Text(mode == 'disable' ? 'Disable PIN' : 'Save PIN'),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final appState = context.watch<AppState>();
    final user = appState.user;
    final stats = appState.coupleGameStats;
    final daysTogether = appState.isPartnerConnected
        ? DateTime.now().difference(appState.connectedSinceDate).inDays
        : 0;
    final topInset = MediaQuery.of(context).padding.top;

    return Scaffold(
      backgroundColor: AppTheme.background,
      body: Column(
        children: [
          // Top Gradient App Bar matching ProfileScreen.tsx
          Container(
            padding: EdgeInsets.only(top: topInset),
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                colors: [AppTheme.primary, AppTheme.primaryDark],
                begin: Alignment.centerLeft,
                end: Alignment.centerRight,
              ),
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
                constraints: const BoxConstraints(maxWidth: 760),
                child: SizedBox(
                  height: 56,
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text(
                          'My Profile',
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 18,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        Material(
                          color: Colors.transparent,
                          shape: const CircleBorder(),
                          clipBehavior: Clip.antiAlias,
                          child: InkWell(
                            onTap: () {
                              final ctx = _settingsKey.currentContext;
                              if (ctx != null) {
                                Scrollable.ensureVisible(
                                  ctx,
                                  duration: const Duration(milliseconds: 350),
                                  curve: Curves.easeOutCubic,
                                );
                              }
                            },
                            child: const SizedBox(
                              width: 36,
                              height: 36,
                              child: Icon(Icons.settings_outlined,
                                  color: Colors.white, size: 22),
                            ),
                          ),
                        ),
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
                constraints: const BoxConstraints(maxWidth: 760),
                child: ListView(
                  padding: const EdgeInsets.only(bottom: 112),
                  children: [
                    // Hero Cover + Centered Overlapping Avatar
                    Stack(
                      clipBehavior: Clip.none,
                      children: [
                        GestureDetector(
                          onTap: () => _pickImage(appState, isAvatar: false),
                          child: SizedBox(
                            height: 164,
                            width: double.infinity,
                            child: Stack(
                              fit: StackFit.expand,
                              children: [
                                user.coverBytes != null
                                    ? Image.memory(user.coverBytes!,
                                        fit: BoxFit.cover)
                                    : Image.network(
                                        user.backgroundPictureUrl,
                                        fit: BoxFit.cover,
                                        errorBuilder: (_, __, ___) => Container(
                                          color:
                                              AppTheme.primary.withOpacity(0.22),
                                        ),
                                      ),
                                DecoratedBox(
                                  decoration: BoxDecoration(
                                    gradient: LinearGradient(
                                      colors: [
                                        Colors.transparent,
                                        Colors.black.withOpacity(0.32),
                                      ],
                                      begin: Alignment.topCenter,
                                      end: Alignment.bottomCenter,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                        // Compact circular edit cover button (replaces bulky ElevatedButton)
                        Positioned(
                          right: 12,
                          bottom: 12,
                          child: Material(
                            color: Colors.black.withOpacity(0.55),
                            shape: CircleBorder(
                              side: BorderSide(
                                  color: Colors.white.withOpacity(0.9),
                                  width: 1.5),
                            ),
                            clipBehavior: Clip.antiAlias,
                            child: InkWell(
                              onTap: () =>
                                  _pickImage(appState, isAvatar: false),
                              child: const SizedBox(
                                width: 32,
                                height: 32,
                                child: Icon(Icons.edit_outlined,
                                    color: Colors.white, size: 15),
                              ),
                            ),
                          ),
                        ),
                        // Centered Avatar
                        Positioned(
                          bottom: -42,
                          left: 0,
                          right: 0,
                          child: Center(
                            child: Stack(
                              clipBehavior: Clip.none,
                              children: [
                                GestureDetector(
                                  onTap: () =>
                                      _pickImage(appState, isAvatar: true),
                                  child: Container(
                                    width: 88,
                                    height: 88,
                                    decoration: BoxDecoration(
                                      shape: BoxShape.circle,
                                      color: Colors.white,
                                      border: Border.all(
                                          color: Colors.white, width: 3),
                                      boxShadow: [
                                        BoxShadow(
                                          color: Colors.black.withOpacity(0.14),
                                          blurRadius: 12,
                                          offset: const Offset(0, 4),
                                        ),
                                      ],
                                    ),
                                    child: CircleAvatar(
                                      radius: 41,
                                      backgroundImage: user.avatarBytes != null
                                          ? MemoryImage(user.avatarBytes!)
                                          : NetworkImage(user.avatarUrl)
                                              as ImageProvider,
                                    ),
                                  ),
                                ),
                                Positioned(
                                  right: -2,
                                  bottom: -2,
                                  child: Material(
                                    color: Colors.black.withOpacity(0.65),
                                    shape: const CircleBorder(
                                      side: BorderSide(
                                          color: Colors.white, width: 2),
                                    ),
                                    clipBehavior: Clip.antiAlias,
                                    child: InkWell(
                                      onTap: () =>
                                          _pickImage(appState, isAvatar: true),
                                      child: const SizedBox(
                                        width: 28,
                                        height: 28,
                                        child: Icon(Icons.camera_alt_outlined,
                                            color: Colors.white, size: 13),
                                      ),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ],
                    ),

                    const SizedBox(height: 50),

                    // Centered Profile Bio & Badges
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 18),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.center,
                        children: [
                          Text(
                            user.displayName,
                            textAlign: TextAlign.center,
                            style: const TextStyle(
                              fontSize: 20,
                              fontWeight: FontWeight.w700,
                              color: AppTheme.textPrimary,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            '@${user.username}',
                            style: const TextStyle(
                              fontSize: 13,
                              color: AppTheme.textMuted,
                            ),
                          ),
                          const SizedBox(height: 6),
                          Text(
                            user.bio,
                            textAlign: TextAlign.center,
                            style: const TextStyle(
                              fontSize: 13,
                              color: AppTheme.textSecondary,
                            ),
                          ),
                          const SizedBox(height: 14),
                          // Days Together Gradient Pill
                          Container(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 16, vertical: 8),
                            decoration: BoxDecoration(
                              gradient: const LinearGradient(
                                colors: [AppTheme.primary, AppTheme.secondary],
                              ),
                              borderRadius: BorderRadius.circular(24),
                              boxShadow: [
                                BoxShadow(
                                  color: AppTheme.primary.withOpacity(0.28),
                                  blurRadius: 10,
                                  offset: const Offset(0, 4),
                                ),
                              ],
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                const Icon(Icons.favorite_rounded,
                                    color: Colors.white, size: 14),
                                const SizedBox(width: 6),
                                Flexible(
                                  child: Text(
                                    appState.isPartnerConnected
                                        ? '$daysTogether Days Together · Since ${appState.connectedSinceLabel}'
                                        : 'Not Connected Yet',
                                    style: const TextStyle(
                                      fontSize: 12.5,
                                      fontWeight: FontWeight.w700,
                                      color: Colors.white,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(height: 8),
                          // Clickable Lv.X Power Couple Pill
                          Material(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(20),
                            child: InkWell(
                              onTap: () =>
                                  appState.navigate(AppRoute.coupleLevel),
                              borderRadius: BorderRadius.circular(20),
                              child: Container(
                                padding: const EdgeInsets.symmetric(
                                    horizontal: 14, vertical: 7),
                                decoration: BoxDecoration(
                                  borderRadius: BorderRadius.circular(20),
                                  border: Border.all(
                                    color: AppTheme.secondary.withOpacity(0.25),
                                  ),
                                ),
                                child: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Text(
                                      'Lv.${stats.level} · ${stats.rankTitle}',
                                      style: const TextStyle(
                                        fontSize: 12,
                                        fontWeight: FontWeight.w700,
                                        color: AppTheme.secondary,
                                      ),
                                    ),
                                    const SizedBox(width: 8),
                                    Text(
                                      '${stats.compatibilityPercent}% Match',
                                      style: const TextStyle(
                                        fontSize: 12,
                                        fontWeight: FontWeight.w700,
                                        color: AppTheme.success,
                                      ),
                                    ),
                                    const SizedBox(width: 2),
                                    const Icon(
                                      Icons.chevron_right_rounded,
                                      size: 16,
                                      color: AppTheme.secondary,
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),

                    const SizedBox(height: 18),

                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 16),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          // 3-Column Overview Stats Card matching ProfileScreen.tsx
                          Container(
                            padding: const EdgeInsets.symmetric(
                                vertical: 16, horizontal: 8),
                            decoration: BoxDecoration(
                              color: Colors.white,
                              borderRadius: BorderRadius.circular(18),
                              boxShadow: [
                                BoxShadow(
                                  color: Colors.black.withOpacity(0.06),
                                  blurRadius: 12,
                                  offset: const Offset(0, 4),
                                ),
                              ],
                            ),
                            child: Row(
                              children: [
                                Expanded(
                                  child: _IconStatTile(
                                    icon: Icons.photo_outlined,
                                    iconColor: AppTheme.primary,
                                    value: '${appState.moments.length}',
                                    label: 'Moments Shared',
                                  ),
                                ),
                                Expanded(
                                  child: _IconStatTile(
                                    icon: Icons.favorite_rounded,
                                    iconColor: AppTheme.secondary,
                                    value: '${appState.totalHeartPulses}',
                                    label: 'Heart Pulses',
                                  ),
                                ),
                                Expanded(
                                  child: _IconStatTile(
                                    icon: Icons.calendar_today_rounded,
                                    iconColor: AppTheme.success,
                                    value: '${appState.plans.length}',
                                    label: 'Plans Made',
                                  ),
                                ),
                              ],
                            ),
                          ),

                          const SizedBox(height: 18),
                          const Text(
                            'Partner',
                            style: TextStyle(
                              fontSize: 15,
                              fontWeight: FontWeight.w700,
                              color: AppTheme.textPrimary,
                            ),
                          ),
                          const SizedBox(height: 10),

                          // Partner Quick Card
                          Container(
                            decoration: BoxDecoration(
                              color: Colors.white,
                              borderRadius: BorderRadius.circular(18),
                              boxShadow: [
                                BoxShadow(
                                  color: Colors.black.withOpacity(0.06),
                                  blurRadius: 12,
                                  offset: const Offset(0, 4),
                                ),
                              ],
                            ),
                            child: ClipRRect(
                              borderRadius: BorderRadius.circular(18),
                              child: Container(
                                padding: const EdgeInsets.all(14),
                                decoration: const BoxDecoration(
                                  border: Border(
                                    left: BorderSide(
                                        color: AppTheme.primary, width: 3),
                                  ),
                                ),
                                child: Row(
                                  children: [
                                Stack(
                                  children: [
                                    CircleAvatar(
                                      radius: 25,
                                      backgroundImage: const NetworkImage(
                                          SeedData.partnerAvatarUrl),
                                      onBackgroundImageError: (_, __) {},
                                    ),
                                    if (appState.isPartnerConnected)
                                      Positioned(
                                        right: 0,
                                        bottom: 0,
                                        child: Container(
                                          width: 13,
                                          height: 13,
                                          decoration: BoxDecoration(
                                            color: AppTheme.success,
                                            shape: BoxShape.circle,
                                            border: Border.all(
                                                color: Colors.white, width: 2),
                                          ),
                                        ),
                                      ),
                                  ],
                                ),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        appState.connectedPartnerName,
                                        style: const TextStyle(
                                          fontWeight: FontWeight.w700,
                                          fontSize: 14.5,
                                        ),
                                      ),
                                      const SizedBox(height: 2),
                                      Text(
                                        appState.isPartnerConnected
                                            ? 'Connected since ${appState.connectedSinceLabel}'
                                            : 'Disconnected',
                                        style: const TextStyle(
                                          fontSize: 12,
                                          color: AppTheme.textSecondary,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                                InkWell(
                                  onTap: () =>
                                      appState.navigate(AppRoute.connect),
                                  borderRadius: BorderRadius.circular(12),
                                  child: Container(
                                    padding: const EdgeInsets.symmetric(
                                        horizontal: 12, vertical: 7),
                                    decoration: BoxDecoration(
                                      color:
                                          AppTheme.primary.withOpacity(0.10),
                                      borderRadius: BorderRadius.circular(12),
                                    ),
                                    child: const Text(
                                      'Manage',
                                      style: TextStyle(
                                        fontSize: 12,
                                        fontWeight: FontWeight.w700,
                                        color: AppTheme.primary,
                                      ),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                              ),
                            ),
                          ),

                          const SizedBox(height: 18),
                          // App Suggests Header
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              const Text(
                                'App Suggests',
                                style: TextStyle(
                                  fontSize: 15,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                              InkWell(
                                onTap: appState.shuffleProfileSuggestions,
                                borderRadius: BorderRadius.circular(10),
                                child: Padding(
                                  padding: const EdgeInsets.symmetric(
                                      horizontal: 8, vertical: 4),
                                  child: Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: const [
                                      Icon(Icons.refresh_rounded,
                                          size: 15, color: AppTheme.primary),
                                      SizedBox(width: 4),
                                      Text(
                                        'Refresh',
                                        style: TextStyle(
                                          fontSize: 12.5,
                                          fontWeight: FontWeight.w600,
                                          color: AppTheme.primary,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 8),
                          ...appState.profileSuggestions.map(
                            (item) => Container(
                              margin: const EdgeInsets.only(bottom: 10),
                              decoration: BoxDecoration(
                                color: Colors.white,
                                borderRadius: BorderRadius.circular(16),
                                boxShadow: [
                                  BoxShadow(
                                    color: Colors.black.withOpacity(0.05),
                                    blurRadius: 10,
                                    offset: const Offset(0, 3),
                                  ),
                                ],
                              ),
                              child: ClipRRect(
                                borderRadius: BorderRadius.circular(16),
                                child: Container(
                                  padding: const EdgeInsets.all(14),
                                  decoration: BoxDecoration(
                                    border: Border(
                                        left: BorderSide(
                                            color: item.color, width: 3)),
                                  ),
                                  child: Row(
                                    children: [
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Row(
                                          children: [
                                            Expanded(
                                              child: Text(
                                                item.title,
                                                style: const TextStyle(
                                                  fontWeight: FontWeight.w700,
                                                  fontSize: 13.5,
                                                ),
                                              ),
                                            ),
                                            StatusBadge(
                                                status: item.badgeStatus,
                                                label: item.badgeLabel),
                                          ],
                                        ),
                                        const SizedBox(height: 4),
                                        Text(
                                          '${item.description} (${item.duration})',
                                          style: const TextStyle(
                                            fontSize: 12,
                                            color: AppTheme.textSecondary,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                  const SizedBox(width: 10),
                                  InkWell(
                                    onTap: () => appState
                                        .toggleProfileSuggestion(item.id),
                                    borderRadius: BorderRadius.circular(12),
                                    child: Container(
                                      width: 34,
                                      height: 34,
                                      decoration: BoxDecoration(
                                        color: (item.isAdded
                                                ? AppTheme.success
                                                : AppTheme.primary)
                                            .withOpacity(0.10),
                                        borderRadius: BorderRadius.circular(10),
                                      ),
                                      child: Icon(
                                        item.isAdded
                                            ? Icons.check_rounded
                                            : Icons.add_rounded,
                                        color: item.isAdded
                                            ? AppTheme.success
                                            : AppTheme.primary,
                                        size: 19,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            ),
                            ),
                          ),

                          const SizedBox(height: 16),
                          // Settings & Privacy
                          Text(
                            'Settings & Privacy',
                            key: _settingsKey,
                            style: const TextStyle(
                              fontSize: 15,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          const SizedBox(height: 8),
                          Container(
                            padding: const EdgeInsets.all(14),
                            decoration: BoxDecoration(
                              color: Colors.white,
                              borderRadius: BorderRadius.circular(18),
                              boxShadow: [
                                BoxShadow(
                                  color: Colors.black.withOpacity(0.05),
                                  blurRadius: 10,
                                  offset: const Offset(0, 3),
                                ),
                              ],
                            ),
                            child: Column(
                              children: [
                                SwitchListTile.adaptive(
                                  contentPadding: EdgeInsets.zero,
                                  title: const Text('Heart Notifications',
                                      style: TextStyle(
                                          fontSize: 13.5,
                                          fontWeight: FontWeight.w600)),
                                  value: appState.heartNotifs,
                                  activeColor: AppTheme.primary,
                                  onChanged: (v) =>
                                      appState.updateSettings(heartNotifs: v),
                                ),
                                SwitchListTile.adaptive(
                                  contentPadding: EdgeInsets.zero,
                                  title: const Text(
                                      'Activity & Challenge Updates',
                                      style: TextStyle(
                                          fontSize: 13.5,
                                          fontWeight: FontWeight.w600)),
                                  value: appState.activityNotifs,
                                  activeColor: AppTheme.primary,
                                  onChanged: (v) => appState.updateSettings(
                                      activityNotifs: v),
                                ),
                                SwitchListTile.adaptive(
                                  contentPadding: EdgeInsets.zero,
                                  title: const Text('Moment & Proof Alerts',
                                      style: TextStyle(
                                          fontSize: 13.5,
                                          fontWeight: FontWeight.w600)),
                                  value: appState.momentNotifs,
                                  activeColor: AppTheme.primary,
                                  onChanged: (v) =>
                                      appState.updateSettings(momentNotifs: v),
                                ),
                                const Divider(),
                                ListTile(
                                  contentPadding: EdgeInsets.zero,
                                  leading: Container(
                                    width: 38,
                                    height: 38,
                                    decoration: BoxDecoration(
                                      color:
                                          AppTheme.secondary.withOpacity(0.12),
                                      borderRadius: BorderRadius.circular(12),
                                    ),
                                    child: const Icon(Icons.lock_outline_rounded,
                                        color: AppTheme.secondary, size: 20),
                                  ),
                                  title: const Text(
                                    '4-Digit App PIN Lock',
                                    style: TextStyle(
                                      fontSize: 13.5,
                                      fontWeight: FontWeight.w700,
                                    ),
                                  ),
                                  subtitle: Text(
                                    appState.pinEnabled
                                        ? 'Enabled — asks for 4-digit PIN when opened'
                                        : 'Disabled — app opens directly without PIN',
                                    style: const TextStyle(
                                      fontSize: 11.5,
                                      color: AppTheme.textSecondary,
                                    ),
                                  ),
                                  trailing: InkWell(
                                    onTap: () => _openPinDialog(
                                      context,
                                      appState,
                                      mode: appState.pinEnabled
                                          ? 'disable'
                                          : 'enable',
                                    ),
                                    borderRadius: BorderRadius.circular(12),
                                    child: Container(
                                      padding: const EdgeInsets.symmetric(
                                          horizontal: 12, vertical: 7),
                                      decoration: BoxDecoration(
                                        color: appState.pinEnabled
                                            ? const Color(0xFFFFEBEE)
                                            : AppTheme.secondary,
                                        borderRadius: BorderRadius.circular(12),
                                      ),
                                      child: Text(
                                        appState.pinEnabled
                                            ? 'Disable'
                                            : 'Enable',
                                        style: TextStyle(
                                          fontSize: 12,
                                          fontWeight: FontWeight.w700,
                                          color: appState.pinEnabled
                                              ? AppTheme.danger
                                              : Colors.white,
                                        ),
                                      ),
                                    ),
                                  ),
                                ),
                                if (appState.pinEnabled) ...[
                                  const SizedBox(height: 8),
                                  Row(
                                    children: [
                                      Expanded(
                                        child: _SoftActionPill(
                                          icon: Icons.key_rounded,
                                          label: 'Change PIN',
                                          color: AppTheme.secondary,
                                          onTap: () => _openPinDialog(
                                              context, appState,
                                              mode: 'change'),
                                        ),
                                      ),
                                      const SizedBox(width: 8),
                                      Expanded(
                                        child: _SoftActionPill(
                                          icon: Icons.shield_outlined,
                                          label: 'Lock App Now',
                                          color: AppTheme.textPrimary,
                                          onTap: appState.lockAppNow,
                                        ),
                                      ),
                                    ],
                                  ),
                                ],
                                const SizedBox(height: 10),
                                SizedBox(
                                  width: double.infinity,
                                  child: _SoftActionPill(
                                    icon: Icons.logout_rounded,
                                    label: 'Sign Out',
                                    color: AppTheme.danger,
                                    onTap: appState.signOut,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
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

class _IconStatTile extends StatelessWidget {
  final IconData icon;
  final Color iconColor;
  final String value;
  final String label;

  const _IconStatTile({
    required this.icon,
    required this.iconColor,
    required this.value,
    required this.label,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Container(
          width: 40,
          height: 40,
          decoration: BoxDecoration(
            color: iconColor.withOpacity(0.10),
            borderRadius: BorderRadius.circular(12),
          ),
          child: Icon(icon, color: iconColor, size: 20),
        ),
        const SizedBox(height: 8),
        Text(
          value,
          style: const TextStyle(
            fontSize: 19,
            fontWeight: FontWeight.w800,
            color: AppTheme.textPrimary,
          ),
        ),
        const SizedBox(height: 2),
        Text(
          label,
          textAlign: TextAlign.center,
          style: const TextStyle(
            fontSize: 11,
            fontWeight: FontWeight.w500,
            color: AppTheme.textMuted,
          ),
        ),
      ],
    );
  }
}

class _SoftActionPill extends StatelessWidget {
  final IconData icon;
  final String label;
  final Color color;
  final VoidCallback onTap;

  const _SoftActionPill({
    required this.icon,
    required this.label,
    required this.color,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
        decoration: BoxDecoration(
          color: color.withOpacity(0.08),
          borderRadius: BorderRadius.circular(12),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, size: 16, color: color),
            const SizedBox(width: 6),
            Text(
              label,
              style: TextStyle(
                fontSize: 12.5,
                fontWeight: FontWeight.w600,
                color: color,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
