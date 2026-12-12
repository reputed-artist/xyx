import 'dart:math';

import 'package:flutter/material.dart';
import '../../core/app_export.dart';
import '../../widgets/status_badge_widget.dart';

class _PlanItem {
  final String title;
  final String time;
  final String description;
  final String details;
  final IconData icon;
  final Color color;
  final BadgeStatus status;
  final String statusLabel;

  const _PlanItem({
    required this.title,
    required this.time,
    required this.description,
    required this.details,
    required this.icon,
    required this.color,
    required this.status,
    required this.statusLabel,
  });
}

class TodaysPlansScreen extends StatefulWidget {
  const TodaysPlansScreen({super.key});

  @override
  State<TodaysPlansScreen> createState() => _TodaysPlansScreenState();
}

class _TodaysPlansScreenState extends State<TodaysPlansScreen> {
  final Random _random = Random();
  int _selectedTabIndex = 0;

  final List<_PlanItem> _plans = [
    _PlanItem(
      title: 'Morning walk together',
      time: 'Today, 7:00 AM',
      description: 'Start the day with a refreshing walk and some quality time.',
      details: 'Choose a nearby park or a quiet neighbourhood route that feels relaxing for both of you.',
      icon: Icons.directions_walk_rounded,
      color: const Color(0xFF27AE60),
      status: BadgeStatus.active,
      statusLabel: 'Upcoming',
    ),
    _PlanItem(
      title: 'Cook dinner — pasta night',
      time: 'Today, 7:30 PM',
      description: 'Homemade pasta with your favorite sauce. Don\'t forget the garlic bread!',
      details: 'Pick a simple recipe, play music while you cook, and use this as a cozy shared activity.',
      icon: Icons.restaurant_rounded,
      color: const Color(0xFFF39C12),
      status: BadgeStatus.pending,
      statusLabel: 'Planned',
    ),
    _PlanItem(
      title: 'Movie: Interstellar rewatch',
      time: 'Tonight, 9:00 PM',
      description: 'Cozy up on the couch and experience the cosmos together again.',
      details: 'Create a little movie snack board with popcorn and drinks before the film starts.',
      icon: Icons.movie_rounded,
      color: const Color(0xFF9B59B6),
      status: BadgeStatus.pending,
      statusLabel: 'Planned',
    ),
    _PlanItem(
      title: 'Weekend hike — Blue Ridge',
      time: 'Sat, Apr 15',
      description: 'Pack your bags! A scenic hike with breathtaking views awaits.',
      details: 'Check the weather ahead of time and bring a picnic to make the hike feel extra special.',
      icon: Icons.terrain_rounded,
      color: const Color(0xFF2980B9),
      status: BadgeStatus.info,
      statusLabel: 'This week',
    ),
    _PlanItem(
      title: 'Stargazing night',
      time: 'Sun, Apr 16',
      description: 'Drive to the lookout point and watch the stars with a thermos of hot cocoa.',
      details: 'Choose a dark sky area, bring blankets, and pick a constellation to spot together.',
      icon: Icons.nightlight_round,
      color: const Color(0xFF8E44AD),
      status: BadgeStatus.info,
      statusLabel: 'This week',
    ),
    _PlanItem(
      title: 'Brunch at Cafe M',
      time: 'Mon, Apr 17',
      description: 'Try their new seasonal menu. The pancakes are a must-try!',
      details: 'Reserve a table early and pick one sweet and one savory dish to share.',
      icon: Icons.local_cafe_rounded,
      color: const Color(0xFFE67E22),
      status: BadgeStatus.info,
      statusLabel: 'Next week',
    ),
  ];

  List<_PlanItem> _suggestions = [
    const _PlanItem(
      title: 'Sunrise coffee date',
      time: 'Suggested',
      description: 'Wake up early and enjoy coffee while watching the sunrise together.',
      details: 'Pack your favorite thermos, bring a cozy blanket, and pick a lookout spot nearby.',
      icon: Icons.wb_sunny_rounded,
      color: Color(0xFFF1C40F),
      status: BadgeStatus.info,
      statusLabel: 'Suggested',
    ),
    const _PlanItem(
      title: 'Paint together',
      time: 'Suggested',
      description: 'Create art side by side and compare your favorite parts afterwards.',
      details: 'Choose a simple canvas or paper, pick a color palette, and enjoy a relaxed creative hour.',
      icon: Icons.brush_rounded,
      color: Color(0xFF8E44AD),
      status: BadgeStatus.info,
      statusLabel: 'Suggested',
    ),
    const _PlanItem(
      title: 'Memory lane walk',
      time: 'Suggested',
      description: 'Walk through the places that mean something to your relationship.',
      details: 'Share a favorite story at each stop and take a few photos to capture the moment.',
      icon: Icons.landscape_rounded,
      color: Color(0xFF2980B9),
      status: BadgeStatus.info,
      statusLabel: 'Suggested',
    ),
    const _PlanItem(
      title: 'Puzzle night',
      time: 'Suggested',
      description: 'Work on a puzzle together with snacks and good music.',
      details: 'Pick a puzzle that fits your mood and spend the evening chatting while you build it.',
      icon: Icons.extension_rounded,
      color: Color(0xFF2ECC71),
      status: BadgeStatus.info,
      statusLabel: 'Suggested',
    ),
  ];

  final Map<int, bool> _flippedSuggestion = {};

  void _showCreatePlanSheet() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => _CreatePlanSheet(onCreate: _addPlan),
    );
  }

  void _addPlan(_PlanItem plan) {
    setState(() {
      _plans.insert(0, plan);
      _selectedTabIndex = 0;
    });
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Row(
          children: [
            const Icon(Icons.event_available_rounded, color: Colors.white, size: 18),
            const SizedBox(width: 10),
            Expanded(child: Text('✨ "${plan.title}" added to your schedule.')),
          ],
        ),
        backgroundColor: AppTheme.primary,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        margin: const EdgeInsets.fromLTRB(16, 0, 16, 16),
        duration: const Duration(seconds: 3),
      ),
    );
  }

  void _refreshSuggestions() {
    setState(() {
      _suggestions.shuffle(_random);
      _flippedSuggestion.clear();
    });
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Row(
          children: const [
            Icon(Icons.refresh_rounded, color: Colors.white, size: 18),
            SizedBox(width: 10),
            Expanded(child: Text('Suggestions refreshed. Swipe or flip to explore new ideas.')),
          ],
        ),
        backgroundColor: AppTheme.primary,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        margin: const EdgeInsets.fromLTRB(16, 0, 16, 16),
        duration: const Duration(seconds: 2),
      ),
    );
  }

  void _addSuggestionToSchedule(_PlanItem suggestion) {
    final scheduledPlan = _PlanItem(
      title: suggestion.title,
      time: 'Planned',
      description: suggestion.description,
      details: suggestion.details,
      icon: suggestion.icon,
      color: suggestion.color,
      status: BadgeStatus.pending,
      statusLabel: 'Planned',
    );
    _addPlan(scheduledPlan);
  }

  void _toggleFlip(int index) {
    setState(() {
      _flippedSuggestion[index] = !(_flippedSuggestion[index] ?? false);
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.background,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        scrolledUnderElevation: 1,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_rounded, color: AppTheme.textPrimary),
          onPressed: () => Navigator.pop(context),
        ),
        title: const Text(
          'Today\'s Plans',
          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.w700,
            color: AppTheme.textPrimary,
          ),
        ),
        centerTitle: true,
        actions: [
          if (_selectedTabIndex == 0)
            IconButton(
              icon: const Icon(Icons.add_rounded, color: AppTheme.primary),
              onPressed: _showCreatePlanSheet,
              tooltip: 'Create plan',
            ),
        ],
      ),
      body: Column(
        children: [
          const SizedBox(height: 12),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Row(
              children: [
                _SegmentButton(
                  label: 'Scheduled',
                  selected: _selectedTabIndex == 0,
                  onTap: () => setState(() => _selectedTabIndex = 0),
                ),
                const SizedBox(width: 10),
                _SegmentButton(
                  label: 'Suggestions',
                  selected: _selectedTabIndex == 1,
                  onTap: () => setState(() => _selectedTabIndex = 1),
                ),
                const Spacer(),
                if (_selectedTabIndex == 1)
                  TextButton.icon(
                    onPressed: _refreshSuggestions,
                    icon: const Icon(Icons.refresh_rounded, size: 18),
                    label: const Text('Refresh'),
                    style: TextButton.styleFrom(
                      foregroundColor: AppTheme.primary,
                      textStyle: const TextStyle(fontWeight: FontWeight.w600),
                    ),
                  ),
              ],
            ),
          ),
          const SizedBox(height: 8),
          Expanded(
            child: _selectedTabIndex == 0 ? _buildPlanList() : _buildSuggestionList(),
          ),
        ],
      ),
    );
  }

  Widget _buildPlanList() {
    return ListView.builder(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 100),
      itemCount: _plans.length,
      itemBuilder: (context, index) {
        final plan = _plans[index];
        return _PlanCard(plan: plan);
      },
    );
  }

  Widget _buildSuggestionList() {
    return ListView.separated(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 100),
      itemCount: _suggestions.length,
      separatorBuilder: (_, __) => const SizedBox(height: 12),
      itemBuilder: (context, index) {
        final suggestion = _suggestions[index];
        final flipped = _flippedSuggestion[index] ?? false;
        return _SuggestionCard(
          suggestion: suggestion,
          flipped: flipped,
          onFlip: () => _toggleFlip(index),
          onAdd: () => _addSuggestionToSchedule(suggestion),
        );
      },
    );
  }
}

class _SegmentButton extends StatelessWidget {
  final String label;
  final bool selected;
  final VoidCallback onTap;

  const _SegmentButton({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: GestureDetector(
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 12),
          decoration: BoxDecoration(
            color: selected ? AppTheme.primary.withAlpha(20) : Colors.white,
            borderRadius: BorderRadius.circular(14),
            border: Border.all(
              color: selected ? AppTheme.primary : AppTheme.surfaceVariant,
            ),
          ),
          alignment: Alignment.center,
          child: Text(
            label,
            style: TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w700,
              color: selected ? AppTheme.primary : AppTheme.textPrimary,
            ),
          ),
        ),
      ),
    );
  }
}

class _SuggestionCard extends StatelessWidget {
  final _PlanItem suggestion;
  final bool flipped;
  final VoidCallback onFlip;
  final VoidCallback onAdd;

  const _SuggestionCard({
    required this.suggestion,
    required this.flipped,
    required this.onFlip,
    required this.onAdd,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: AppTheme.surfaceVariant),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withAlpha(12),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  width: 42,
                  height: 42,
                  decoration: BoxDecoration(
                    color: suggestion.color.withAlpha(30),
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: Icon(suggestion.icon, size: 22, color: suggestion.color),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    suggestion.title,
                    style: const TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w700,
                      color: AppTheme.textPrimary,
                    ),
                  ),
                ),
                StatusBadgeWidget(
                  label: suggestion.statusLabel,
                  status: suggestion.status,
                  fontSize: 10,
                ),
              ],
            ),
            const SizedBox(height: 10),
            Text(
              flipped ? suggestion.details : suggestion.description,
              style: const TextStyle(
                fontSize: 13,
                color: AppTheme.textSecondary,
                height: 1.5,
              ),
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                TextButton.icon(
                  onPressed: onFlip,
                  icon: const Icon(Icons.flip_rounded, size: 16),
                  label: Text(
                    flipped ? 'Summary' : 'Flip',
                    style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600),
                  ),
                  style: TextButton.styleFrom(
                    foregroundColor: AppTheme.primary,
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                    minimumSize: const Size(0, 0),
                    tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                  ),
                ),
                const Spacer(),
                InkWell(
                  onTap: onAdd,
                  borderRadius: BorderRadius.circular(12),
                  child: Container(
                    height: 40,
                    width: 40,
                    decoration: BoxDecoration(
                      color: AppTheme.primary.withAlpha(20),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: const Icon(
                      Icons.add_rounded,
                      size: 20,
                      color: AppTheme.primary,
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _CreatePlanSheet extends StatefulWidget {
  final ValueChanged<_PlanItem> onCreate;

  const _CreatePlanSheet({required this.onCreate});

  @override
  State<_CreatePlanSheet> createState() => _CreatePlanSheetState();
}

class _CreatePlanSheetState extends State<_CreatePlanSheet> {
  final TextEditingController _titleController = TextEditingController();
  final TextEditingController _descriptionController = TextEditingController();
  DateTime _selectedDate = DateTime.now();
  TimeOfDay _selectedTime = TimeOfDay.now();

  @override
  void dispose() {
    _titleController.dispose();
    _descriptionController.dispose();
    super.dispose();
  }

  Future<void> _pickDate() async {
    final date = await showDatePicker(
      context: context,
      initialDate: _selectedDate,
      firstDate: DateTime.now(),
      lastDate: DateTime.now().add(const Duration(days: 90)),
    );
    if (date != null) setState(() => _selectedDate = date);
  }

  Future<void> _pickTime() async {
    final time = await showTimePicker(
      context: context,
      initialTime: _selectedTime,
    );
    if (time != null) setState(() => _selectedTime = time);
  }

  void _submit() {
    final title = _titleController.text.trim();
    final description = _descriptionController.text.trim();
    if (title.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please enter a title for your plan.')),
      );
      return;
    }

    final dateLabel = '${_selectedDate.month}/${_selectedDate.day}/${_selectedDate.year}';
    final timeLabel = _selectedTime.format(context);
    final plan = _PlanItem(
      title: title,
      time: '$dateLabel • $timeLabel',
      description: description.isEmpty ? 'Created from your plan request.' : description,
      details: 'Created plan details. Update it later from your schedule.',
      icon: Icons.event_rounded,
      color: AppTheme.primary,
      status: BadgeStatus.pending,
      statusLabel: 'Planned',
    );

    Navigator.pop(context);
    widget.onCreate(plan);
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      padding: EdgeInsets.only(
        left: 20,
        right: 20,
        top: 20,
        bottom: MediaQuery.of(context).viewInsets.bottom + 20,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Center(
            child: Container(
              width: 40,
              height: 4,
              decoration: BoxDecoration(
                color: Colors.grey.shade300,
                borderRadius: BorderRadius.circular(2),
              ),
            ),
          ),
          const SizedBox(height: 16),
          const Text(
            'Create a plan',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.w700,
              color: AppTheme.textPrimary,
            ),
          ),
          const SizedBox(height: 12),
          TextField(
            controller: _titleController,
            decoration: InputDecoration(
              labelText: 'Plan title',
              hintText: 'e.g. Picnic at the lake',
              border: OutlineInputBorder(borderRadius: BorderRadius.circular(14)),
            ),
          ),
          const SizedBox(height: 12),
          TextField(
            controller: _descriptionController,
            minLines: 2,
            maxLines: 4,
            decoration: InputDecoration(
              labelText: 'Description',
              hintText: 'Add details or an idea for the activity',
              border: OutlineInputBorder(borderRadius: BorderRadius.circular(14)),
            ),
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: OutlinedButton(
                  onPressed: _pickDate,
                  style: OutlinedButton.styleFrom(
                    foregroundColor: AppTheme.textPrimary,
                    side: BorderSide(color: AppTheme.surfaceVariant),
                    padding: const EdgeInsets.symmetric(vertical: 14),
                  ),
                  child: Text('Date: ${_selectedDate.month}/${_selectedDate.day}/${_selectedDate.year}'),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: OutlinedButton(
                  onPressed: _pickTime,
                  style: OutlinedButton.styleFrom(
                    foregroundColor: AppTheme.textPrimary,
                    side: BorderSide(color: AppTheme.surfaceVariant),
                    padding: const EdgeInsets.symmetric(vertical: 14),
                  ),
                  child: Text('Time: ${_selectedTime.format(context)}'),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              onPressed: _submit,
              style: ElevatedButton.styleFrom(
                backgroundColor: AppTheme.primary,
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(vertical: 16),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
              ),
              child: const Text('Create plan', style: TextStyle(fontWeight: FontWeight.w700)),
            ),
          ),
        ],
      ),
    );
  }
}

class _PlanCard extends StatelessWidget {
  final _PlanItem plan;

  const _PlanCard({required this.plan});

  void _showActionSheet(BuildContext context) {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (_) => _PlanActionSheet(plan: plan),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border(
          left: BorderSide(color: plan.color, width: 3),
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withAlpha(15),
            blurRadius: 10,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        borderRadius: BorderRadius.circular(16),
        child: InkWell(
          borderRadius: BorderRadius.circular(16),
          onTap: () => _showActionSheet(context),
          child: Padding(
            padding: const EdgeInsets.all(14),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  width: 44,
                  height: 44,
                  decoration: BoxDecoration(
                    color: plan.color.withAlpha(31),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Icon(plan.icon, size: 22, color: plan.color),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: Text(
                              plan.title,
                              style: const TextStyle(
                                fontSize: 14,
                                fontWeight: FontWeight.w600,
                                color: AppTheme.textPrimary,
                              ),
                            ),
                          ),
                          const SizedBox(width: 8),
                          StatusBadgeWidget(
                            label: plan.statusLabel,
                            status: plan.status,
                            fontSize: 10,
                          ),
                        ],
                      ),
                      const SizedBox(height: 4),
                      Text(
                        plan.time,
                        style: const TextStyle(
                          fontSize: 12,
                          color: AppTheme.textMuted,
                        ),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        plan.description,
                        style: const TextStyle(
                          fontSize: 12,
                          color: AppTheme.textSecondary,
                          height: 1.4,
                        ),
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _PlanActionSheet extends StatefulWidget {
  final _PlanItem plan;

  const _PlanActionSheet({required this.plan});

  @override
  State<_PlanActionSheet> createState() => _PlanActionSheetState();
}

class _PlanActionSheetState extends State<_PlanActionSheet> {
  final _reasonController = TextEditingController();
  bool _showReasonField = false;

  @override
  void dispose() {
    _reasonController.dispose();
    super.dispose();
  }

  void _markDone() {
    Navigator.pop(context);
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Row(
          children: [
            const Icon(Icons.check_circle, color: Colors.white, size: 18),
            const SizedBox(width: 10),
            Text('✅ "${widget.plan.title}" marked as done!'),
          ],
        ),
        backgroundColor: widget.plan.color,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        margin: const EdgeInsets.fromLTRB(16, 0, 16, 16),
        duration: const Duration(seconds: 2),
      ),
    );
  }

  void _reschedule() {
    final navigator = Navigator.of(context);
    Navigator.pop(context);
    showDatePicker(
      context: navigator.context,
      initialDate: DateTime.now().add(const Duration(days: 1)),
      firstDate: DateTime.now(),
      lastDate: DateTime.now().add(const Duration(days: 30)),
    ).then((date) {
      if (date != null) {
        showTimePicker(
          context: navigator.context,
          initialTime: TimeOfDay.fromDateTime(DateTime.now().add(const Duration(hours: 2))),
        ).then((time) {
          if (time != null && navigator.context.mounted) {
            final newTime = DateTime(date.year, date.month, date.day, time.hour, time.minute);
            final formatted = '${_monthDay(newTime)}, ${time.format(context)}';
            ScaffoldMessenger.of(navigator.context).showSnackBar(
              SnackBar(
                content: Row(
                  children: [
                    const Icon(Icons.schedule, color: Colors.white, size: 18),
                    const SizedBox(width: 10),
                    Expanded(child: Text('🔄 "${widget.plan.title}" rescheduled to $formatted')),
                  ],
                ),
                backgroundColor: AppTheme.primary,
                behavior: SnackBarBehavior.floating,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                margin: const EdgeInsets.fromLTRB(16, 0, 16, 16),
                duration: const Duration(seconds: 3),
              ),
            );
          }
        });
      }
    });
  }

  void _giveReason() {
    setState(() => _showReasonField = !_showReasonField);
  }

  void _submitReason() {
    final reason = _reasonController.text.trim();
    if (reason.isEmpty) return;
    Navigator.pop(context);
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Row(
          children: [
            const Icon(Icons.message_rounded, color: Colors.white, size: 18),
            const SizedBox(width: 10),
            Expanded(child: Text('💬 Reason sent: "$reason"')),
          ],
        ),
        backgroundColor: AppTheme.primary,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        margin: const EdgeInsets.fromLTRB(16, 0, 16, 16),
        duration: const Duration(seconds: 3),
      ),
    );
  }

  String _monthDay(DateTime dt) {
    const months = ['Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun', 'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'];
    return '${months[dt.month - 1]} ${dt.day}';
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      padding: EdgeInsets.only(
        bottom: MediaQuery.of(context).viewInsets.bottom,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          // Handle bar
          Container(
            margin: const EdgeInsets.only(top: 12),
            width: 40,
            height: 4,
            decoration: BoxDecoration(
              color: Colors.grey.shade300,
              borderRadius: BorderRadius.circular(2),
            ),
          ),
          // Title
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 16, 20, 4),
            child: Text(
              widget.plan.title,
              style: const TextStyle(
                fontSize: 17,
                fontWeight: FontWeight.w700,
                color: AppTheme.textPrimary,
              ),
              textAlign: TextAlign.center,
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 0, 20, 12),
            child: Text(
              widget.plan.time,
              style: const TextStyle(
                fontSize: 13,
                color: AppTheme.textMuted,
              ),
            ),
          ),
          const Divider(height: 1),
          // Action: Mark as done
          _ActionTile(
            icon: Icons.check_circle_outline_rounded,
            iconColor: const Color(0xFF27AE60),
            title: 'Mark as done',
            subtitle: 'Complete this activity',
            onTap: _markDone,
          ),
          // Action: Reschedule
          _ActionTile(
            icon: Icons.schedule_rounded,
            iconColor: const Color(0xFF2980B9),
            title: 'Reschedule',
            subtitle: 'Pick a new date & time',
            onTap: _reschedule,
          ),
          // Action: Give reason
          _ActionTile(
            icon: Icons.message_rounded,
            iconColor: const Color(0xFFE67E22),
            title: 'Give a reason',
            subtitle: 'Tell your partner why',
            onTap: _giveReason,
          ),
          // Reason text field (appears when tapped)
          if (_showReasonField)
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 4, 20, 12),
              child: Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: _reasonController,
                      autofocus: true,
                      maxLines: 2,
                      decoration: InputDecoration(
                        hintText: 'Type your reason...',
                        hintStyle: const TextStyle(fontSize: 13, color: AppTheme.textMuted),
                        filled: true,
                        fillColor: AppTheme.surfaceVariant,
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                          borderSide: BorderSide.none,
                        ),
                        contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                      ),
                      style: const TextStyle(fontSize: 14),
                    ),
                  ),
                  const SizedBox(width: 8),
                  IconButton(
                    onPressed: _submitReason,
                    icon: const Icon(Icons.send_rounded, color: AppTheme.primary),
                  ),
                ],
              ),
            ),
          const SizedBox(height: 8),
        ],
      ),
    );
  }
}

class _ActionTile extends StatelessWidget {
  final IconData icon;
  final Color iconColor;
  final String title;
  final String subtitle;
  final VoidCallback onTap;

  const _ActionTile({
    required this.icon,
    required this.iconColor,
    required this.title,
    required this.subtitle,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return ListTile(
      leading: Container(
        width: 40,
        height: 40,
        decoration: BoxDecoration(
          color: iconColor.withAlpha(31),
          borderRadius: BorderRadius.circular(10),
        ),
        child: Icon(icon, color: iconColor, size: 22),
      ),
      title: Text(
        title,
        style: const TextStyle(
          fontSize: 14,
          fontWeight: FontWeight.w600,
          color: AppTheme.textPrimary,
        ),
      ),
      subtitle: Text(
        subtitle,
        style: const TextStyle(
          fontSize: 12,
          color: AppTheme.textMuted,
        ),
      ),
      trailing: const Icon(Icons.chevron_right_rounded, color: AppTheme.textMuted, size: 20),
      onTap: onTap,
    );
  }
}

