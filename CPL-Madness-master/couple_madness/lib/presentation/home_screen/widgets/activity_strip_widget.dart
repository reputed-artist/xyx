import 'package:flutter/material.dart';
import '../../../theme/app_theme.dart';
import '../../../widgets/status_badge_widget.dart';

class _ActivityItem {
  final String title;
  final String time;
  final IconData icon;
  final Color color;
  final BadgeStatus status;
  final String statusLabel;

  const _ActivityItem({
    required this.title,
    required this.time,
    required this.icon,
    required this.color,
    required this.status,
    required this.statusLabel,
  });
}

class ActivityStripWidget extends StatelessWidget {
  final VoidCallback? onSeeAll;

  const ActivityStripWidget({super.key, this.onSeeAll});

  final List<_ActivityItem> _activities = const [
    _ActivityItem(
      title: 'Morning walk together',
      time: 'Today, 7:00 AM',
      icon: Icons.directions_walk_rounded,
      color: Color(0xFF27AE60),
      status: BadgeStatus.active,
      statusLabel: 'Upcoming',
    ),
    _ActivityItem(
      title: 'Cook dinner — pasta night',
      time: 'Today, 7:30 PM',
      icon: Icons.restaurant_rounded,
      color: Color(0xFFF39C12),
      status: BadgeStatus.pending,
      statusLabel: 'Planned',
    ),
    _ActivityItem(
      title: 'Movie: Interstellar rewatch',
      time: 'Tonight, 9:00 PM',
      icon: Icons.movie_rounded,
      color: Color(0xFF9B59B6),
      status: BadgeStatus.pending,
      statusLabel: 'Planned',
    ),
    _ActivityItem(
      title: 'Weekend hike — Blue Ridge',
      time: 'Sat, Apr 15',
      icon: Icons.terrain_rounded,
      color: Color(0xFF2980B9),
      status: BadgeStatus.info,
      statusLabel: 'This week',
    ),
  ];

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
          child: Row(
            children: [
              const Text(
                'Today\'s Plans',
                style: TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w700,
                  color: AppTheme.textPrimary,
                ),
              ),
              const Spacer(),
              TextButton(
                onPressed: onSeeAll,
                style: TextButton.styleFrom(
                  foregroundColor: AppTheme.primary,
                  padding: EdgeInsets.zero,
                  minimumSize: Size.zero,
                  tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                ),
                child: const Text(
                  'See all',
                  style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600),
                ),
              ),
            ],
          ),
        ),
        SizedBox(
          height: 88,
          child: ListView.builder(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 12),
            itemCount: _activities.length,
            itemBuilder: (context, index) {
              final item = _activities[index];
              return _ActivityCard(item: item);
            },
          ),
        ),
        const SizedBox(height: 4),
      ],
    );
  }
}

class _ActivityCard extends StatelessWidget {
  final _ActivityItem item;

  const _ActivityCard({required this.item});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 180,
      margin: const EdgeInsets.symmetric(horizontal: 4),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border(left: BorderSide(color: item.color, width: 3)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withAlpha(15),
            blurRadius: 10,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Row(
            children: [
              Container(
                width: 28,
                height: 28,
                decoration: BoxDecoration(
                  color: item.color.withAlpha(31),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Icon(item.icon, size: 15, color: item.color),
              ),
              const Spacer(),
              StatusBadgeWidget(
                label: item.statusLabel,
                status: item.status,
                fontSize: 10,
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            item.title,
            style: const TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w600,
              color: AppTheme.textPrimary,
            ),
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
          ),
          const SizedBox(height: 3),
          Text(
            item.time,
            style: const TextStyle(
              fontSize: 10,
              color: AppTheme.textMuted,
              fontWeight: FontWeight.w400,
            ),
          ),
        ],
      ),
    );
  }
}
