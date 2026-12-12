import 'package:flutter/material.dart';
import '../theme/app_theme.dart';
import 'package:couplemadness/models/connection_status.dart' as models;

enum BadgeStatus { active, pending, completed, warning, info }

class StatusBadgeWidget extends StatelessWidget {
  final String label;
  final BadgeStatus status;
  final double fontSize;

  

  const StatusBadgeWidget({
    super.key,
    required this.label,
    required this.status,
    this.fontSize = 11,
  });

  Color get _bgColor {
    switch (status) {
      case BadgeStatus.active:
        return AppTheme.success.withAlpha(31);
      case BadgeStatus.pending:
        return AppTheme.warning.withAlpha(31);
      case BadgeStatus.completed:
        return AppTheme.primary.withAlpha(26);
      case BadgeStatus.warning:
        return AppTheme.error.withAlpha(26);
      case BadgeStatus.info:
        return AppTheme.secondary.withAlpha(26);
    }
  }

  Color get _textColor {
    switch (status) {
      case BadgeStatus.active:
        return AppTheme.success;
      case BadgeStatus.pending:
        return AppTheme.warning;
      case BadgeStatus.completed:
        return AppTheme.primary;
      case BadgeStatus.warning:
        return AppTheme.error;
      case BadgeStatus.info:
        return AppTheme.secondary;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: _bgColor,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        label,
        style: TextStyle(
          fontSize: fontSize,
          fontWeight: FontWeight.w600,
          color: _textColor,
          letterSpacing: 0.2,
        ),
      ),
    );
  }
}
