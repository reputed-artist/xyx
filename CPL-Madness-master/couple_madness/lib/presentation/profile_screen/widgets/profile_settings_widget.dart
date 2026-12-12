import 'package:flutter/material.dart';
import '../../../theme/app_theme.dart';

class _SettingItem {
  final String label;
  final IconData icon;
  final Color iconColor;
  final Color iconBg;
  final bool hasToggle;
  final bool? toggleValue;
  final String? subtitle;
  final bool isDanger;

  const _SettingItem({
    required this.label,
    required this.icon,
    required this.iconColor,
    required this.iconBg,
    this.hasToggle = false,
    this.toggleValue,
    this.subtitle,
    this.isDanger = false,
  });
}

class ProfileSettingsWidget extends StatefulWidget {
  final VoidCallback onLogout;

  const ProfileSettingsWidget({super.key, required this.onLogout});

  @override
  State<ProfileSettingsWidget> createState() => _ProfileSettingsWidgetState();
}

class _ProfileSettingsWidgetState extends State<ProfileSettingsWidget> {
  // TODO: Replace with Riverpod/Bloc for production
  bool _heartNotifs = true;
  bool _activityNotifs = true;
  bool _momentNotifs = true;

  void _confirmLogout() {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: const Text(
          'Sign Out',
          style: TextStyle(fontWeight: FontWeight.w700, fontSize: 18),
        ),
        content: const Text(
          'Are you sure you want to sign out? Your data will remain safe.',
          style: TextStyle(fontSize: 14, height: 1.5),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text(
              'Cancel',
              style: TextStyle(color: AppTheme.textSecondary),
            ),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(ctx);
              widget.onLogout();
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: AppTheme.error,
              foregroundColor: Colors.white,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(10),
              ),
              elevation: 0,
            ),
            child: const Text('Sign Out'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Settings',
            style: TextStyle(
              fontSize: 15,
              fontWeight: FontWeight.w700,
              color: AppTheme.textPrimary,
            ),
          ),
          const SizedBox(height: 10),
          // Notifications section
          _SettingsSection(
            title: 'Notifications',
            children: [
              _ToggleSettingRow(
                icon: Icons.favorite_rounded,
                iconColor: AppTheme.primary,
                iconBg: AppTheme.primary.withAlpha(26),
                label: 'Heart pulse alerts',
                subtitle: 'When your partner sends a heart',
                value: _heartNotifs,
                onChanged: (v) => setState(() => _heartNotifs = v),
              ),
              _ToggleSettingRow(
                icon: Icons.event_rounded,
                iconColor: AppTheme.success,
                iconBg: AppTheme.success.withAlpha(26),
                label: 'Activity reminders',
                subtitle: '30 min before a planned activity',
                value: _activityNotifs,
                onChanged: (v) => setState(() => _activityNotifs = v),
              ),
              _ToggleSettingRow(
                icon: Icons.photo_camera_rounded,
                iconColor: AppTheme.secondary,
                iconBg: AppTheme.secondary.withAlpha(26),
                label: 'New moment posted',
                subtitle: 'When partner adds to timeline',
                value: _momentNotifs,
                onChanged: (v) => setState(() => _momentNotifs = v),
              ),
            ],
          ),
          const SizedBox(height: 12),
          // Privacy section
          _SettingsSection(
            title: 'Privacy & Account',
            children: [
              _TapSettingRow(
                icon: Icons.lock_outline_rounded,
                iconColor: const Color(0xFF2980B9),
                iconBg: const Color(0xFF2980B9).withAlpha(26),
                label: 'Change password',
                onTap: () {},
              ),
              _TapSettingRow(
                icon: Icons.privacy_tip_outlined,
                iconColor: const Color(0xFFF39C12),
                iconBg: const Color(0xFFF39C12).withAlpha(26),
                label: 'Privacy settings',
                onTap: () {},
              ),
              _TapSettingRow(
                icon: Icons.download_rounded,
                iconColor: AppTheme.textSecondary,
                iconBg: const Color(0xFFF0F0F0),
                label: 'Export my data',
                onTap: () {},
              ),
            ],
          ),
          const SizedBox(height: 12),
          // Danger zone
          _SettingsSection(
            title: 'Danger Zone',
            children: [
              _TapSettingRow(
                icon: Icons.logout_rounded,
                iconColor: AppTheme.error,
                iconBg: AppTheme.error.withAlpha(26),
                label: 'Sign out',
                isDanger: true,
                onTap: _confirmLogout,
              ),
              _TapSettingRow(
                icon: Icons.person_remove_rounded,
                iconColor: AppTheme.error,
                iconBg: AppTheme.error.withAlpha(26),
                label: 'Delete account',
                isDanger: true,
                onTap: () {
                  showDialog(
                    context: context,
                    builder: (ctx) => AlertDialog(
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(20),
                      ),
                      title: const Text(
                        'Delete Account?',
                        style: TextStyle(
                          fontWeight: FontWeight.w700,
                          fontSize: 18,
                        ),
                      ),
                      content: const Text(
                        'This will permanently delete your account and all shared moments. This cannot be undone.',
                        style: TextStyle(fontSize: 14, height: 1.5),
                      ),
                      actions: [
                        TextButton(
                          onPressed: () => Navigator.pop(ctx),
                          child: const Text(
                            'Cancel',
                            style: TextStyle(color: AppTheme.textSecondary),
                          ),
                        ),
                        ElevatedButton(
                          onPressed: () => Navigator.pop(ctx),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: AppTheme.error,
                            foregroundColor: Colors.white,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(10),
                            ),
                            elevation: 0,
                          ),
                          child: const Text('Delete'),
                        ),
                      ],
                    ),
                  );
                },
              ),
            ],
          ),
          const SizedBox(height: 8),
          Center(
            child: Text(
              'CoupleMadness v1.0.0 · Made with ❤️',
              style: TextStyle(fontSize: 11, color: Colors.grey[400]),
            ),
          ),
          const SizedBox(height: 8),
        ],
      ),
    );
  }
}

class _SettingsSection extends StatelessWidget {
  final String title;
  final List<Widget> children;

  const _SettingsSection({required this.title, required this.children});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.only(left: 4, bottom: 8),
          child: Text(
            title.toUpperCase(),
            style: const TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.w600,
              color: AppTheme.textMuted,
              letterSpacing: 0.8,
            ),
          ),
        ),
        Container(
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(16),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withAlpha(13),
                blurRadius: 10,
                offset: const Offset(0, 3),
              ),
            ],
          ),
          child: Column(
            children: List.generate(children.length, (index) {
              return Column(
                children: [
                  children[index],
                  if (index < children.length - 1)
                    Divider(
                      height: 1,
                      indent: 56,
                      endIndent: 16,
                      color: Colors.grey[100],
                    ),
                ],
              );
            }),
          ),
        ),
      ],
    );
  }
}

class _ToggleSettingRow extends StatelessWidget {
  final IconData icon;
  final Color iconColor;
  final Color iconBg;
  final String label;
  final String? subtitle;
  final bool value;
  final ValueChanged<bool> onChanged;

  const _ToggleSettingRow({
    required this.icon,
    required this.iconColor,
    required this.iconBg,
    required this.label,
    this.subtitle,
    required this.value,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      child: Row(
        children: [
          Container(
            width: 36,
            height: 36,
            decoration: BoxDecoration(
              color: iconBg,
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(icon, color: iconColor, size: 18),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w500,
                    color: AppTheme.textPrimary,
                  ),
                ),
                if (subtitle != null)
                  Text(
                    subtitle!,
                    style: const TextStyle(
                      fontSize: 11,
                      color: AppTheme.textMuted,
                    ),
                  ),
              ],
            ),
          ),
          Switch(
            value: value,
            onChanged: onChanged,
            activeThumbColor: AppTheme.primary,
            activeTrackColor: AppTheme.primary.withAlpha(77),
            inactiveThumbColor: Colors.grey[400],
            inactiveTrackColor: Colors.grey[200],
            materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
          ),
        ],
      ),
    );
  }
}

class _TapSettingRow extends StatelessWidget {
  final IconData icon;
  final Color iconColor;
  final Color iconBg;
  final String label;
  final VoidCallback onTap;
  final bool isDanger;

  const _TapSettingRow({
    required this.icon,
    required this.iconColor,
    required this.iconBg,
    required this.label,
    required this.onTap,
    this.isDanger = false,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(16),
      splashColor: AppTheme.primary.withAlpha(15),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
        child: Row(
          children: [
            Container(
              width: 36,
              height: 36,
              decoration: BoxDecoration(
                color: iconBg,
                borderRadius: BorderRadius.circular(10),
              ),
              child: Icon(icon, color: iconColor, size: 18),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                label,
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w500,
                  color: isDanger ? AppTheme.error : AppTheme.textPrimary,
                ),
              ),
            ),
            Icon(
              Icons.chevron_right_rounded,
              size: 18,
              color: isDanger
                  ? AppTheme.error.withAlpha(128)
                  : Colors.grey[400],
            ),
          ],
        ),
      ),
    );
  }
}