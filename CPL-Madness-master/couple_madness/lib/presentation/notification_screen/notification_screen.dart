import 'package:flutter/material.dart';
import '../../theme/app_theme.dart';

class NotificationScreen extends StatelessWidget {
  const NotificationScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Notifications'),
        backgroundColor: AppTheme.primary,
        foregroundColor: Colors.white,
        elevation: 0,
      ),
      body: ListView.builder(
        itemCount: 8,
        itemBuilder: (context, index) => _buildNotificationItem(context, index),
      ),
    );
  }

  Widget _buildNotificationItem(BuildContext context, int index) {
    final notifications = [
      {
        'title': 'Sophia sent you a heart ping',
        'subtitle': 'Just now',
        'icon': Icons.favorite_rounded,
        'color': AppTheme.heartAccent,
      },
      {
        'title': 'New moment from Sophia',
        'subtitle': '2 minutes ago',
        'icon': Icons.camera_alt_rounded,
        'color': AppTheme.secondary,
      },
      {
        'title': 'Sophia liked your moment',
        'subtitle': '15 minutes ago',
        'icon': Icons.thumb_up_rounded,
        'color': AppTheme.primary,
      },
      {
        'title': 'Activity: Movie Night completed',
        'subtitle': '1 hour ago',
        'icon': Icons.local_activity_rounded,
        'color': Colors.orange,
      },
      {
        'title': 'Sophia sent you a message',
        'subtitle': '2 hours ago',
        'icon': Icons.message_rounded,
        'color': Colors.blue,
      },
      {
        'title': 'New moment from Sophia',
        'subtitle': '3 hours ago',
        'icon': Icons.camera_alt_rounded,
        'color': AppTheme.secondary,
      },
      {
        'title': 'Sophia sent you a heart ping',
        'subtitle': 'Yesterday',
        'icon': Icons.favorite_rounded,
        'color': AppTheme.heartAccent,
      },
      {
        'title': 'Connection anniversary: 247 days',
        'subtitle': '2 days ago',
        'icon': Icons.cake_rounded,
        'color': Colors.purple,
      },
    ];

    final notif = notifications[index];

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
      child: Card(
        margin: const EdgeInsets.symmetric(vertical: 4),
        child: ListTile(
          contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          leading: Container(
            width: 48,
            height: 48,
            decoration: BoxDecoration(
              color: (notif['color'] as Color).withOpacity(0.2),
              shape: BoxShape.circle,
            ),
            child: Icon(
              notif['icon'] as IconData,
              color: notif['color'] as Color,
              size: 24,
            ),
          ),
          title: Text(
            notif['title'] as String,
            style: const TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w600,
              color: AppTheme.textPrimary,
            ),
          ),
          subtitle: Padding(
            padding: const EdgeInsets.only(top: 4),
            child: Text(
              notif['subtitle'] as String,
              style: const TextStyle(
                fontSize: 12,
                color: AppTheme.textMuted,
              ),
            ),
          ),
          trailing: Container(
            width: 8,
            height: 8,
            decoration: const BoxDecoration(
              color: AppTheme.primary,
              shape: BoxShape.circle,
            ),
          ),
          onTap: () {
            // Handle notification tap - can navigate to relevant screen
          },
        ),
      ),
    );
  }
}
