import 'package:flutter/material.dart';
import '../l10n/app_localizations.dart';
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
          constraints: const BoxConstraints(maxWidth: 460),
          child: Container(
            height: 64,
            margin: const EdgeInsets.fromLTRB(20, 0, 20, 12),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(32),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.12),
                  blurRadius: 24,
                  offset: const Offset(0, 8),
                ),
                BoxShadow(
                  color: AppTheme.primary.withOpacity(0.08),
                  blurRadius: 12,
                  offset: const Offset(0, 4),
                ),
              ],
            ),
            child: Material(
              color: Colors.transparent,
              borderRadius: BorderRadius.circular(32),
              clipBehavior: Clip.antiAlias,
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 8),
                child: Row(
                  children: [
                    Expanded(
                      child: _NavItem(
                        label: context.l10n.navHome,
                        icon: Icons.home_outlined,
                        activeIcon: Icons.home_rounded,
                        isActive: currentRoute == AppRoute.home ||
                            currentRoute == AppRoute.plans ||
                            currentRoute == AppRoute.notifications,
                        onTap: () => onSelect(AppRoute.home),
                      ),
                    ),
                    Expanded(
                      child: _NavItem(
                        label: context.l10n.navConnect,
                        icon: Icons.favorite_outline_rounded,
                        activeIcon: Icons.favorite_rounded,
                        isActive: currentRoute == AppRoute.connect,
                        onTap: () => onSelect(AppRoute.connect),
                      ),
                    ),
                    Expanded(
                      child: _NavItem(
                        label: context.l10n.navChat,
                        icon: Icons.chat_bubble_outline_rounded,
                        activeIcon: Icons.chat_bubble_rounded,
                        isActive: currentRoute == AppRoute.chat,
                        onTap: () => onSelect(AppRoute.chat),
                      ),
                    ),
                    Expanded(
                      child: _NavItem(
                        label: context.l10n.navProfile,
                        icon: Icons.person_outline_rounded,
                        activeIcon: Icons.person_rounded,
                        isActive: currentRoute == AppRoute.profile,
                        onTap: () => onSelect(AppRoute.profile),
                      ),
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
    final color = isActive ? AppTheme.primary : const Color(0xFFBDBDBD);
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(28),
      splashColor: AppTheme.primary.withOpacity(0.08),
      highlightColor: Colors.transparent,
      child: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            AnimatedScale(
              scale: isActive ? 1.06 : 1.0,
              duration: const Duration(milliseconds: 180),
              child: Icon(isActive ? activeIcon : icon, color: color, size: 22),
            ),
            const SizedBox(height: 2),
            Text(
              label,
              style: TextStyle(
                color: color,
                fontSize: 11,
                fontWeight: isActive ? FontWeight.w600 : FontWeight.w400,
              ),
            ),
            const SizedBox(height: 2),
            AnimatedContainer(
              duration: const Duration(milliseconds: 200),
              height: 3,
              width: isActive ? 20 : 0,
              decoration: BoxDecoration(
                color: AppTheme.primary,
                borderRadius: BorderRadius.circular(2),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
