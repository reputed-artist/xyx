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
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(22)),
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
              if (mode != 'enable')
                TextField(
                  controller: currentCtrl,
                  keyboardType: TextInputType.number,
                  maxLength: 4,
                  obscureText: true,
                  decoration: const InputDecoration(labelText: 'Current 4-digit PIN'),
                ),
              if (mode != 'disable') ...[
                TextField(
                  controller: newCtrl,
                  keyboardType: TextInputType.number,
                  maxLength: 4,
                  obscureText: true,
                  decoration: const InputDecoration(labelText: 'New 4-digit PIN'),
                ),
                TextField(
                  controller: confirmCtrl,
                  keyboardType: TextInputType.number,
                  maxLength: 4,
                  obscureText: true,
                  decoration: const InputDecoration(labelText: 'Confirm 4-digit PIN'),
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
                backgroundColor: mode == 'disable' ? AppTheme.danger : AppTheme.primary,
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
                    setLocal(() => localError = 'Enter matching 4-digit new PIN.');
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

    return Scaffold(
      backgroundColor: AppTheme.background,
      body: ListView(
        padding: const EdgeInsets.only(bottom: 108),
        children: [
          // Hero Cover & Avatar
          Stack(
            clipBehavior: Clip.none,
            children: [
              GestureDetector(
                onTap: () => _pickImage(appState, isAvatar: false),
                child: SizedBox(
                  height: 175,
                  width: double.infinity,
                  child: user.coverBytes != null
                      ? Image.memory(user.coverBytes!, fit: BoxFit.cover)
                      : Image.network(
                          user.backgroundPictureUrl,
                          fit: BoxFit.cover,
                          errorBuilder: (_, __, ___) => Container(
                            color: AppTheme.primary.withOpacity(0.25),
                          ),
                        ),
                ),
              ),
              Positioned(
                top: MediaQuery.of(context).padding.top + 8,
                left: 12,
                child: CircleAvatar(
                  backgroundColor: Colors.black45,
                  child: IconButton(
                    icon: const Icon(Icons.arrow_back, color: Colors.white),
                    onPressed: () => appState.navigate(AppRoute.home),
                  ),
                ),
              ),
              Positioned(
                top: MediaQuery.of(context).padding.top + 8,
                right: 12,
                child: ElevatedButton.icon(
                  onPressed: () => _pickImage(appState, isAvatar: false),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.black54,
                    foregroundColor: Colors.white,
                    padding:
                        const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                  ),
                  icon: const Icon(Icons.camera_alt, size: 14),
                  label: const Text('Cover', style: TextStyle(fontSize: 11)),
                ),
              ),
              Positioned(
                left: 18,
                bottom: -38,
                child: GestureDetector(
                  onTap: () => _pickImage(appState, isAvatar: true),
                  child: Container(
                    padding: const EdgeInsets.all(4),
                    decoration: const BoxDecoration(
                      color: Colors.white,
                      shape: BoxShape.circle,
                    ),
                    child: CircleAvatar(
                      radius: 40,
                      backgroundImage: user.avatarBytes != null
                          ? MemoryImage(user.avatarBytes!)
                          : NetworkImage(user.avatarUrl) as ImageProvider,
                    ),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 46),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 18),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  user.displayName,
                  style: const TextStyle(
                    fontSize: 21,
                    fontWeight: FontWeight.w800,
                    color: AppTheme.textPrimary,
                  ),
                ),
                Text(
                  '@${user.username} · ${user.statusLine}',
                  style: const TextStyle(
                    fontSize: 13,
                    color: AppTheme.textSecondary,
                  ),
                ),
                const SizedBox(height: 10),
                Wrap(
                  spacing: 8,
                  runSpacing: 6,
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 14, vertical: 7),
                      decoration: BoxDecoration(
                        gradient: const LinearGradient(
                          colors: [AppTheme.primary, AppTheme.secondary],
                        ),
                        borderRadius: BorderRadius.circular(20),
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
                          const Icon(Icons.favorite,
                              color: Colors.white, size: 14),
                          const SizedBox(width: 6),
                          Text(
                            appState.isPartnerConnected
                                ? '$daysTogether Days Together · Since ${appState.connectedSinceLabel}'
                                : 'Not Connected Yet',
                            style: const TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w700,
                              color: Colors.white,
                            ),
                          ),
                        ],
                      ),
                    ),
                    InkWell(
                      onTap: () => appState.navigate(AppRoute.coupleLevel),
                      borderRadius: BorderRadius.circular(20),
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 12, vertical: 6),
                        decoration: BoxDecoration(
                          color: Colors.white,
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
                            const SizedBox(width: 6),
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
                              Icons.chevron_right,
                              size: 16,
                              color: AppTheme.secondary,
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                // Overview Stats Row
                Container(
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(20),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withOpacity(0.04),
                        blurRadius: 10,
                        offset: const Offset(0, 3),
                      ),
                    ],
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceAround,
                    children: [
                      _StatTile(
                          value: '${appState.moments.length}', label: 'Moments'),
                      _StatTile(
                          value: '${appState.totalHeartPulses}',
                          label: 'Pulses'),
                      _StatTile(
                          value: '${stats.activitiesCompleted}',
                          label: 'Completed'),
                      _StatTile(value: '$daysTogether', label: 'Days'),
                    ],
                  ),
                ),
                const SizedBox(height: 16),
                // Partner Quick Card
                Container(
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Row(
                    children: [
                      CircleAvatar(
                        radius: 22,
                        backgroundImage:
                            const NetworkImage(SeedData.partnerAvatarUrl),
                        onBackgroundImageError: (_, __) {},
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              appState.connectedPartnerName,
                              style: const TextStyle(
                                  fontWeight: FontWeight.w700, fontSize: 14),
                            ),
                            Text(
                              appState.isPartnerConnected
                                  ? 'Connected since ${appState.connectedSinceLabel}'
                                  : 'Disconnected',
                              style: const TextStyle(
                                  fontSize: 12, color: AppTheme.textSecondary),
                            ),
                          ],
                        ),
                      ),
                      TextButton(
                        onPressed: () => appState.navigate(AppRoute.connect),
                        child: const Text('Manage'),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 16),
                // App Suggests
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text(
                      'App Suggests',
                      style:
                          TextStyle(fontSize: 15, fontWeight: FontWeight.w700),
                    ),
                    TextButton.icon(
                      onPressed: appState.shuffleProfileSuggestions,
                      icon: const Icon(Icons.refresh, size: 17),
                      label: const Text('Refresh'),
                    ),
                  ],
                ),
                ...appState.profileSuggestions.map(
                  (item) => Container(
                    margin: const EdgeInsets.only(bottom: 10),
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(18),
                      border:
                          Border(left: BorderSide(color: item.color, width: 3)),
                    ),
                    child: Row(
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  Expanded(
                                    child: Text(
                                      item.title,
                                      style: const TextStyle(
                                          fontWeight: FontWeight.w700,
                                          fontSize: 14),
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
                                    color: AppTheme.textSecondary),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(width: 8),
                        IconButton(
                          onPressed: () =>
                              appState.toggleProfileSuggestion(item.id),
                          icon: Icon(
                            item.isAdded
                                ? Icons.check_circle
                                : Icons.add_circle_outline,
                            color: item.isAdded
                                ? AppTheme.success
                                : AppTheme.primary,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                // Settings & Privacy (with 4-Digit App PIN Lock)
                const Text(
                  'Settings & Privacy',
                  style: TextStyle(fontSize: 15, fontWeight: FontWeight.w700),
                ),
                const SizedBox(height: 8),
                Container(
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Column(
                    children: [
                      SwitchListTile(
                        contentPadding: EdgeInsets.zero,
                        title: const Text('Heart Notifications',
                            style: TextStyle(
                                fontSize: 14, fontWeight: FontWeight.w600)),
                        value: appState.heartNotifs,
                        activeColor: AppTheme.primary,
                        onChanged: (v) =>
                            appState.updateSettings(heartNotifs: v),
                      ),
                      SwitchListTile(
                        contentPadding: EdgeInsets.zero,
                        title: const Text('Activity & Challenge Updates',
                            style: TextStyle(
                                fontSize: 14, fontWeight: FontWeight.w600)),
                        value: appState.activityNotifs,
                        activeColor: AppTheme.primary,
                        onChanged: (v) =>
                            appState.updateSettings(activityNotifs: v),
                      ),
                      SwitchListTile(
                        contentPadding: EdgeInsets.zero,
                        title: const Text('Moment & Proof Alerts',
                            style: TextStyle(
                                fontSize: 14, fontWeight: FontWeight.w600)),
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
                            color: AppTheme.secondary.withOpacity(0.12),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: const Icon(Icons.lock,
                              color: AppTheme.secondary, size: 20),
                        ),
                        title: const Text(
                          '4-Digit App PIN Lock',
                          style: TextStyle(
                              fontSize: 14, fontWeight: FontWeight.w700),
                        ),
                        subtitle: Text(
                          appState.pinEnabled
                              ? 'Enabled — asks for 4-digit PIN when opened'
                              : 'Disabled — app opens directly without PIN',
                          style: const TextStyle(
                              fontSize: 12, color: AppTheme.textSecondary),
                        ),
                        trailing: ElevatedButton(
                          onPressed: () => _openPinDialog(
                            context,
                            appState,
                            mode: appState.pinEnabled ? 'disable' : 'enable',
                          ),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: appState.pinEnabled
                                ? const Color(0xFFFFEBEE)
                                : AppTheme.secondary,
                            foregroundColor: appState.pinEnabled
                                ? AppTheme.danger
                                : Colors.white,
                            elevation: 0,
                          ),
                          child: Text(appState.pinEnabled ? 'Disable' : 'Enable'),
                        ),
                      ),
                      if (appState.pinEnabled)
                        Row(
                          children: [
                            Expanded(
                              child: OutlinedButton.icon(
                                onPressed: () => _openPinDialog(
                                    context, appState,
                                    mode: 'change'),
                                icon: const Icon(Icons.key, size: 16),
                                label: const Text('Change PIN'),
                              ),
                            ),
                            const SizedBox(width: 8),
                            Expanded(
                              child: OutlinedButton.icon(
                                onPressed: appState.lockAppNow,
                                icon: const Icon(Icons.shield, size: 16),
                                label: const Text('Lock App Now'),
                              ),
                            ),
                          ],
                        ),
                      const SizedBox(height: 10),
                      SizedBox(
                        width: double.infinity,
                        child: OutlinedButton.icon(
                          onPressed: appState.signOut,
                          style: OutlinedButton.styleFrom(
                            foregroundColor: AppTheme.danger,
                            side: const BorderSide(color: AppTheme.danger),
                          ),
                          icon: const Icon(Icons.logout, size: 17),
                          label: const Text('Sign Out (Open Auth Screen)'),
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
    );
  }
}

class _StatTile extends StatelessWidget {
  final String value;
  final String label;

  const _StatTile({required this.value, required this.label});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Text(
          value,
          style: const TextStyle(
            fontSize: 17,
            fontWeight: FontWeight.w800,
            color: AppTheme.textPrimary,
          ),
        ),
        Text(
          label,
          style: const TextStyle(
            fontSize: 11,
            color: AppTheme.textSecondary,
          ),
        ),
      ],
    );
  }
}
