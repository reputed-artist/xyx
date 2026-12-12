import 'package:flutter/material.dart';
import '../../../theme/app_theme.dart';
import '../../../widgets/status_badge_widget.dart';

class _SuggestedActivity {
  final String title;
  final String description;
  final IconData icon;
  final Color color;
  final String duration;
  final BadgeStatus badgeStatus;
  final String badgeLabel;
  bool isAdded;

  _SuggestedActivity({
    required this.title,
    required this.description,
    required this.icon,
    required this.color,
    required this.duration,
    required this.badgeStatus,
    required this.badgeLabel,
    this.isAdded = false,
  });
}

class SuggestedActivitiesWidget extends StatefulWidget {
  const SuggestedActivitiesWidget({super.key});

  @override
  State<SuggestedActivitiesWidget> createState() =>
      _SuggestedActivitiesWidgetState();
}

class _SuggestedActivitiesWidgetState extends State<SuggestedActivitiesWidget> {
  // TODO: Replace with Riverpod/Bloc for production
  late List<_SuggestedActivity> _activities;

  @override
  void initState() {
    super.initState();
    _activities = [
      _SuggestedActivity(
        title: 'Sunrise yoga together',
        description:
            'Start the day with a 20-min yoga flow — great for both of you.',
        icon: Icons.self_improvement_rounded,
        color: const Color(0xFFF39C12),
        duration: '20 min',
        badgeStatus: BadgeStatus.pending,
        badgeLabel: 'Wellness',
      ),
      _SuggestedActivity(
        title: 'Cook a new recipe',
        description:
            'Pick a dish neither of you has tried before. Make it an adventure.',
        icon: Icons.restaurant_rounded,
        color: const Color(0xFFE8445A),
        duration: '1 hr',
        badgeStatus: BadgeStatus.info,
        badgeLabel: 'Food',
      ),
      _SuggestedActivity(
        title: 'Evening stargazing',
        description: 'Find a quiet spot away from city lights. Bring blankets.',
        icon: Icons.star_rounded,
        color: const Color(0xFF9B59B6),
        duration: '1.5 hr',
        badgeStatus: BadgeStatus.active,
        badgeLabel: 'Outdoors',
      ),
      _SuggestedActivity(
        title: 'Write letters to each other',
        description:
            'Old-fashioned but heartfelt — write what you love about each other.',
        icon: Icons.mail_rounded,
        color: const Color(0xFF2980B9),
        duration: '30 min',
        badgeStatus: BadgeStatus.completed,
        badgeLabel: 'Romantic',
      ),
    ];
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Text(
                'App Suggests',
                style: TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w700,
                  color: AppTheme.textPrimary,
                ),
              ),
              const SizedBox(width: 6),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                decoration: BoxDecoration(
                  color: AppTheme.secondary.withAlpha(26),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: const Text(
                  '✨ For You',
                  style: TextStyle(
                    fontSize: 10,
                    fontWeight: FontWeight.w600,
                    color: AppTheme.secondary,
                  ),
                ),
              ),
              const Spacer(),
              TextButton(
                onPressed: () {},
                style: TextButton.styleFrom(
                  foregroundColor: AppTheme.primary,
                  padding: EdgeInsets.zero,
                  minimumSize: Size.zero,
                  tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                ),
                child: const Text(
                  'Refresh',
                  style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          ...List.generate(_activities.length, (index) {
            return _SuggestedActivityCard(
              activity: _activities[index],
              onAdd: () {
                setState(
                  () =>
                      _activities[index].isAdded = !_activities[index].isAdded,
                );
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text(
                      _activities[index].isAdded
                          ? '📅 "${_activities[index].title}" added to your plans!'
                          : 'Activity removed from plans',
                    ),
                    backgroundColor: _activities[index].isAdded
                        ? AppTheme.success
                        : AppTheme.textMuted,
                    behavior: SnackBarBehavior.floating,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                    margin: const EdgeInsets.fromLTRB(16, 0, 16, 16),
                    duration: const Duration(seconds: 2),
                  ),
                );
              },
            );
          }),
        ],
      ),
    );
  }
}

class _SuggestedActivityCard extends StatelessWidget {
  final _SuggestedActivity activity;
  final VoidCallback onAdd;

  const _SuggestedActivityCard({required this.activity, required this.onAdd});

  @override
  Widget build(BuildContext context) {
    return Dismissible(
      key: ValueKey(activity.title),
      direction: DismissDirection.endToStart,
      background: Container(
        margin: const EdgeInsets.only(bottom: 10),
        decoration: BoxDecoration(
          color: AppTheme.error.withAlpha(217),
          borderRadius: BorderRadius.circular(14),
        ),
        alignment: Alignment.centerRight,
        padding: const EdgeInsets.only(right: 20),
        child: const Icon(
          Icons.delete_outline_rounded,
          color: Colors.white,
          size: 24,
        ),
      ),
      child: Container(
        margin: const EdgeInsets.only(bottom: 10),
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(14),
          border: Border(left: BorderSide(color: activity.color, width: 3)),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withAlpha(13),
              blurRadius: 10,
              offset: const Offset(0, 3),
            ),
          ],
        ),
        child: Row(
          children: [
            Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(
                color: activity.color.withAlpha(31),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(activity.icon, color: activity.color, size: 20),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          activity.title,
                          style: const TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.w600,
                            color: AppTheme.textPrimary,
                          ),
                        ),
                      ),
                      StatusBadgeWidget(
                        label: activity.badgeLabel,
                        status: activity.badgeStatus,
                        fontSize: 10,
                      ),
                    ],
                  ),
                  const SizedBox(height: 4),
                  Text(
                    activity.description,
                    style: const TextStyle(
                      fontSize: 11,
                      color: AppTheme.textSecondary,
                      height: 1.4,
                    ),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 6),
                  Row(
                    children: [
                      const Icon(
                        Icons.schedule_rounded,
                        size: 12,
                        color: AppTheme.textMuted,
                      ),
                      const SizedBox(width: 3),
                      Text(
                        activity.duration,
                        style: const TextStyle(
                          fontSize: 11,
                          color: AppTheme.textMuted,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(width: 8),
            InkWell(
              onTap: onAdd,
              borderRadius: BorderRadius.circular(10),
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 200),
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: activity.isAdded
                      ? AppTheme.success.withAlpha(31)
                      : AppTheme.primary.withAlpha(20),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Icon(
                  activity.isAdded ? Icons.check_rounded : Icons.add_rounded,
                  size: 18,
                  color: activity.isAdded ? AppTheme.success : AppTheme.primary,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}