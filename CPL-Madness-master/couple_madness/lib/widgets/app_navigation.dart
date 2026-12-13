import 'package:flutter/material.dart';
import '../models/app_models.dart';
import '../theme/app_theme.dart';

class AppBottomNav extends StatelessWidget {
  final AppRoute currentRoute;
  final ValueChanged<AppRoute> onSelect;

  const AppBottomNav({
    super.key,
    required this.currentRoute,
    required this.onSelect,
  });

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      top: false,
      child: Center(
        heightFactor: 1,
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 480),
          child: Container(
            margin: const EdgeInsets.fromLTRB(16, 0, 16, 12),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(30),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.10),
                  blurRadius: 20,
                  offset: const Offset(0, 6),
                ),
              ],
            ),
            child: Material(
              color: Colors.transparent,
              borderRadius: BorderRadius.circular(30),
              clipBehavior: Clip.antiAlias,
              child: Padding(
                padding:
                    const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceAround,
                  children: [
                    _NavItem(
                      label: 'Home',
                      icon: Icons.home_outlined,
                      activeIcon: Icons.home,
                      isActive: currentRoute == AppRoute.home ||
                          currentRoute == AppRoute.plans ||
                          currentRoute == AppRoute.notifications,
                      onTap: () => onSelect(AppRoute.home),
                    ),
                    _NavItem(
                      label: 'Connect',
                      icon: Icons.people_outline,
                      activeIcon: Icons.people,
                      isActive: currentRoute == AppRoute.connect,
                      onTap: () => onSelect(AppRoute.connect),
                    ),
                    _NavItem(
                      label: 'Chat',
                      icon: Icons.chat_bubble_outline,
                      activeIcon: Icons.chat_bubble,
                      isActive: currentRoute == AppRoute.chat,
                      onTap: () => onSelect(AppRoute.chat),
                    ),
                    _NavItem(
                      label: 'Profile',
                      icon: Icons.person_outline,
                      activeIcon: Icons.person,
                      isActive: currentRoute == AppRoute.profile,
                      onTap: () => onSelect(AppRoute.profile),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _NavItem extends StatelessWidget {
  final String label;
  final IconData icon;
  final IconData activeIcon;
  final bool isActive;
  final VoidCallback onTap;

  const _NavItem({
    required this.label,
    required this.icon,
    required this.activeIcon,
    required this.isActive,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final color = isActive ? AppTheme.primary : AppTheme.textMuted;
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(20),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(isActive ? activeIcon : icon, color: color, size: 22),
            const SizedBox(height: 2),
            Text(
              label,
              style: TextStyle(
                color: color,
                fontSize: 11,
                fontWeight: isActive ? FontWeight.w700 : FontWeight.w500,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
