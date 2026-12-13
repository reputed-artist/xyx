import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/app_models.dart';
import '../state/app_state.dart';
import '../theme/app_theme.dart';
import '../widgets/proof_check_dialog.dart';
import '../widgets/status_badge.dart';
import '../widgets/submit_proof_sheet.dart';

class TodaysPlansScreen extends StatefulWidget {
  const TodaysPlansScreen({super.key});

  @override
  State<TodaysPlansScreen> createState() => _TodaysPlansScreenState();
}

class _TodaysPlansScreenState extends State<TodaysPlansScreen> {
  Future<void> _openSuggestionScheduleDialog(
    BuildContext context,
    AppState appState,
    PlanItem sug,
  ) async {
    DateTime selectedDate = DateTime.now();
    TimeOfDay selectedTime = const TimeOfDay(hour: 19, minute: 0);
    final noteCtrl = TextEditingController();

    String formatDate(DateTime d) {
      return '${d.year}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';
    }

    String formatTime(TimeOfDay t) {
      return '${t.hour.toString().padLeft(2, '0')}:${t.minute.toString().padLeft(2, '0')}';
    }

    await showDialog(
      context: context,
      builder: (_) => StatefulBuilder(
        builder: (ctx, setLocal) => AlertDialog(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(22)),
          title: Text(
            sug.title,
            style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
          ),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  'Pick day & time to request ${appState.activeRole == PartnerRole.male ? 'Priya (Female)' : 'Arjun (Male)'}',
                  style: const TextStyle(
                    fontSize: 12,
                    color: AppTheme.textSecondary,
                  ),
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(
                      child: OutlinedButton.icon(
                        onPressed: () async {
                          final picked = await showDatePicker(
                            context: ctx,
                            initialDate: selectedDate,
                            firstDate: DateTime.now()
                                .subtract(const Duration(days: 1)),
                            lastDate:
                                DateTime.now().add(const Duration(days: 365)),
                          );
                          if (picked != null) {
                            setLocal(() => selectedDate = picked);
                          }
                        },
                        icon: const Icon(Icons.calendar_today, size: 15),
                        label: Text(formatDate(selectedDate),
                            style: const TextStyle(fontSize: 12)),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: OutlinedButton.icon(
                        onPressed: () async {
                          final picked = await showTimePicker(
                            context: ctx,
                            initialTime: selectedTime,
                          );
                          if (picked != null) {
                            setLocal(() => selectedTime = picked);
                          }
                        },
                        icon: const Icon(Icons.access_time, size: 15),
                        label: Text(formatTime(selectedTime),
                            style: const TextStyle(fontSize: 12)),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                TextField(
                  controller: noteCtrl,
                  maxLines: 2,
                  decoration: InputDecoration(
                    labelText: 'Note (Optional)',
                    hintText: sug.description,
                  ),
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(ctx).pop(),
              child: const Text('Cancel'),
            ),
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: AppTheme.primary,
                foregroundColor: Colors.white,
              ),
              onPressed: () {
                appState.requestPlanSchedule(
                  title: sug.title,
                  time: '${formatDate(selectedDate)} • ${formatTime(selectedTime)}',
                  description: noteCtrl.text.trim().isEmpty
                      ? sug.description
                      : noteCtrl.text.trim(),
                  details: sug.details,
                  iconName: sug.iconName,
                  color: sug.color,
                );
                Navigator.of(ctx).pop();
                appState.setPlansSubTab(PlansSubTab.requests);
              },
              child: const Text('Request',
                  style: TextStyle(fontWeight: FontWeight.w700)),
            ),
          ],
        ),
      ),
    );
    noteCtrl.dispose();
  }

  MomentItem? _findProofMoment(AppState appState, String? momentId,
      LinkedActivityType type, String activityId) {
    if (momentId != null) {
      final byId = appState.moments.where((m) => m.id == momentId).toList();
      if (byId.isNotEmpty) return byId.first;
    }
    final byLink = appState.moments
        .where((m) => m.linkedType == type && m.linkedId == activityId)
        .toList();
    return byLink.isNotEmpty ? byLink.first : null;
  }

  void _openProofUpload(
    BuildContext context,
    AppState appState, {
    required LinkedActivityType type,
    required String id,
    required String title,
    required String typeLabel,
  }) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => SubmitProofSheet(
        activityTitle: title,
        activityTypeLabel: typeLabel,
        onSubmit: ({required text, imageBytes, locationTag}) {
          appState.submitActivityProof(
            linkedType: type,
            linkedId: id,
            text: text,
            imageBytes: imageBytes,
            locationTag: locationTag,
          );
        },
      ),
    );
  }

  void _openProofCheck(
    BuildContext context,
    AppState appState, {
    required String title,
    required String scheduledOrTarget,
    required LinkedActivityType type,
    required String id,
    required ProofStatus proofStatus,
    String? momentId,
    required String typeLabel,
  }) {
    final proofMoment = _findProofMoment(appState, momentId, type, id);
    showDialog(
      context: context,
      builder: (_) => ProofCheckDialog(
        title: title,
        scheduledOrTarget: scheduledOrTarget,
        proofMoment: proofMoment,
        proofStatus: proofStatus,
        onUploadProof: () => _openProofUpload(
          context,
          appState,
          type: type,
          id: id,
          title: title,
          typeLabel: typeLabel,
        ),
        onVerify: (mId, approved, [reason]) {
          appState.verifyProofMoment(mId, approved, reason);
        },
      ),
    );
  }

  void _openDeclineDialog(
    BuildContext context, {
    required String title,
    required ValueChanged<String> onConfirm,
  }) {
    final ctrl = TextEditingController();
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: Text(title, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700)),
        content: TextField(
          controller: ctrl,
          maxLines: 2,
          decoration: const InputDecoration(
            hintText: 'Share reason (e.g. Busy at work, let us do Sunday)',
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: AppTheme.danger,
              foregroundColor: Colors.white,
            ),
            onPressed: () {
              onConfirm(ctrl.text);
              Navigator.of(context).pop();
            },
            child: const Text('Decline'),
          ),
        ],
      ),
    );
  }

  void _openPlanActionSheet(
    BuildContext context,
    AppState appState,
    PlanItem plan,
  ) {
    final timeCtrl = TextEditingController(text: plan.time);
    final reasonCtrl = TextEditingController(text: plan.reasonNote ?? '');
    bool showReschedule = false;
    bool showReason = false;

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setLocal) => Container(
          decoration: const BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
          ),
          padding: EdgeInsets.fromLTRB(
              20, 20, 20, MediaQuery.of(ctx).viewInsets.bottom + 24),
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  plan.title,
                  style: const TextStyle(
                      fontSize: 16, fontWeight: FontWeight.w700),
                ),
                const SizedBox(height: 4),
                Text(
                  plan.time,
                  style: const TextStyle(
                      fontSize: 12.5,
                      fontWeight: FontWeight.w600,
                      color: AppTheme.primary),
                ),
                const SizedBox(height: 8),
                Text(
                  plan.details,
                  style: const TextStyle(
                      fontSize: 13, color: AppTheme.textSecondary),
                ),
                const SizedBox(height: 14),
                if (showReschedule) ...[
                  TextField(
                    controller: timeCtrl,
                    decoration: const InputDecoration(
                        labelText: 'New Date & Time'),
                  ),
                  const SizedBox(height: 8),
                  ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppTheme.primary,
                      foregroundColor: Colors.white,
                    ),
                    onPressed: () {
                      if (timeCtrl.text.trim().isEmpty) return;
                      appState.reschedulePlan(plan.id, timeCtrl.text.trim());
                      Navigator.of(ctx).pop();
                    },
                    child: const Text('Save New Time'),
                  ),
                ] else if (showReason) ...[
                  TextField(
                    controller: reasonCtrl,
                    maxLines: 2,
                    decoration: const InputDecoration(
                        labelText: 'Reason / Note for Partner'),
                  ),
                  const SizedBox(height: 8),
                  ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppTheme.warning,
                      foregroundColor: Colors.white,
                    ),
                    onPressed: () {
                      if (reasonCtrl.text.trim().isEmpty) return;
                      appState.givePlanReason(
                          plan.id, reasonCtrl.text.trim());
                      Navigator.of(ctx).pop();
                    },
                    child: const Text('Send Note'),
                  ),
                ] else ...[
                  ElevatedButton.icon(
                    onPressed: () {
                      appState.markPlanDone(plan.id);
                      Navigator.of(ctx).pop();
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppTheme.success,
                      foregroundColor: Colors.white,
                    ),
                    icon: const Icon(Icons.check_circle_outline, size: 18),
                    label: const Text('Mark Done'),
                  ),
                  const SizedBox(height: 8),
                  OutlinedButton.icon(
                    onPressed: () =>
                        setLocal(() => showReschedule = true),
                    icon: const Icon(Icons.schedule, size: 18),
                    label: const Text('Reschedule'),
                  ),
                  const SizedBox(height: 8),
                  OutlinedButton.icon(
                    onPressed: () => setLocal(() => showReason = true),
                    icon: const Icon(Icons.chat_bubble_outline, size: 18),
                    label: const Text('Give Reason'),
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }

  void _openNewPlanRequestDialog(BuildContext context, AppState appState) {
    final titleCtrl = TextEditingController();
    final timeCtrl = TextEditingController(text: 'Tomorrow, 7:00 PM');
    final descCtrl = TextEditingController();
    bool isDirect = false;

    showDialog(
      context: context,
      builder: (_) => StatefulBuilder(
        builder: (ctx, setLocal) => AlertDialog(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(22)),
          title: Text(
            isDirect ? 'Add Direct Scheduled Plan' : 'Request Plan Schedule',
            style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
          ),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                SwitchListTile(
                  contentPadding: EdgeInsets.zero,
                  title: const Text('Direct Schedule (No approval needed)',
                      style: TextStyle(fontSize: 12.5, fontWeight: FontWeight.w600)),
                  value: isDirect,
                  onChanged: (v) => setLocal(() => isDirect = v),
                ),
                TextField(
                  controller: titleCtrl,
                  decoration: const InputDecoration(labelText: 'Plan Title'),
                ),
                const SizedBox(height: 8),
                TextField(
                  controller: timeCtrl,
                  decoration: const InputDecoration(labelText: 'Date & Time'),
                ),
                const SizedBox(height: 8),
                TextField(
                  controller: descCtrl,
                  maxLines: 2,
                  decoration: const InputDecoration(labelText: 'Notes / Details'),
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(ctx).pop(),
              child: const Text('Cancel'),
            ),
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: AppTheme.primary,
                foregroundColor: Colors.white,
              ),
              onPressed: () {
                if (titleCtrl.text.trim().isEmpty) return;
                if (isDirect) {
                  appState.addPlan(
                    PlanItem(
                      id: 'plan-${DateTime.now().millisecondsSinceEpoch}',
                      title: titleCtrl.text.trim(),
                      time: timeCtrl.text.trim(),
                      description: descCtrl.text.trim().isEmpty
                          ? 'Scheduled together.'
                          : descCtrl.text.trim(),
                      details: 'Added directly to schedule.',
                      iconName: 'event',
                      color: AppTheme.primary,
                      status: BadgeStatus.pending,
                      statusLabel: 'Planned',
                    ),
                  );
                } else {
                  appState.requestPlanSchedule(
                    title: titleCtrl.text.trim(),
                    time: timeCtrl.text.trim(),
                    description: descCtrl.text.trim(),
                  );
                }
                Navigator.of(ctx).pop();
              },
              child: Text(isDirect ? 'Add Plan' : 'Send Request'),
            ),
          ],
        ),
      ),
    );
  }

  void _openChallengeDialog(
    BuildContext context,
    AppState appState, {
    String prefillTitle = '',
    String prefillDesc = '',
    String prefillStake = '',
  }) {
    final titleCtrl = TextEditingController(text: prefillTitle);
    final descCtrl = TextEditingController(text: prefillDesc);
    final timeCtrl = TextEditingController(text: 'This Weekend, 6:00 PM');
    final stakeCtrl = TextEditingController(text: prefillStake);

    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(22)),
        title: const Text('Schedule a Couple Challenge',
            style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700)),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: titleCtrl,
                decoration: const InputDecoration(labelText: 'Challenge Title'),
              ),
              const SizedBox(height: 8),
              TextField(
                controller: timeCtrl,
                decoration: const InputDecoration(labelText: 'Scheduled Time'),
              ),
              const SizedBox(height: 8),
              TextField(
                controller: stakeCtrl,
                decoration:
                    const InputDecoration(labelText: 'Reward / Fun Stake'),
              ),
              const SizedBox(height: 8),
              TextField(
                controller: descCtrl,
                maxLines: 3,
                decoration: const InputDecoration(labelText: 'Rules / Details'),
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: AppTheme.secondary,
              foregroundColor: Colors.white,
            ),
            onPressed: () {
              if (titleCtrl.text.trim().isEmpty) return;
              appState.createChallenge(
                title: titleCtrl.text.trim(),
                description: descCtrl.text.trim().isEmpty
                    ? 'Complete together and post proof!'
                    : descCtrl.text.trim(),
                scheduledTime: timeCtrl.text.trim(),
                rewardOrStake: stakeCtrl.text.trim(),
              );
              Navigator.of(context).pop();
            },
            child: const Text('Send Challenge'),
          ),
        ],
      ),
    );
  }

  void _openCreateGoalDialog(BuildContext context, AppState appState) {
    final titleCtrl = TextEditingController();
    final targetCtrl = TextEditingController(text: 'Dec 2026');
    final descCtrl = TextEditingController();
    String category = 'Travel';
    GoalVisibility visibility = GoalVisibility.open;

    showDialog(
      context: context,
      builder: (_) => StatefulBuilder(
        builder: (ctx, setLocal) => AlertDialog(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(22)),
          title: const Text('Create Shared Life Goal',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700)),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                TextField(
                  controller: titleCtrl,
                  decoration: const InputDecoration(labelText: 'Life Goal Title'),
                ),
                const SizedBox(height: 8),
                DropdownButtonFormField<String>(
                  value: category,
                  decoration: const InputDecoration(labelText: 'Category'),
                  items: const [
                    DropdownMenuItem(value: 'Travel', child: Text('Travel')),
                    DropdownMenuItem(value: 'Adventure', child: Text('Adventure')),
                    DropdownMenuItem(value: 'Finance', child: Text('Finance')),
                    DropdownMenuItem(value: 'Milestone', child: Text('Milestone')),
                    DropdownMenuItem(value: 'Habit', child: Text('Habit')),
                  ],
                  onChanged: (v) {
                    if (v != null) setLocal(() => category = v);
                  },
                ),
                const SizedBox(height: 8),
                TextField(
                  controller: targetCtrl,
                  decoration: const InputDecoration(labelText: 'Target Date'),
                ),
                const SizedBox(height: 8),
                TextField(
                  controller: descCtrl,
                  maxLines: 2,
                  decoration: const InputDecoration(labelText: 'Description'),
                ),
                const SizedBox(height: 12),
                const Text(
                  'Goal Visibility',
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                    color: AppTheme.textSecondary,
                  ),
                ),
                const SizedBox(height: 6),
                Row(
                  children: [
                    Expanded(
                      child: ChoiceChip(
                        label: const Text('Open (Both)'),
                        selected: visibility == GoalVisibility.open,
                        selectedColor: AppTheme.success.withOpacity(0.18),
                        onSelected: (_) =>
                            setLocal(() => visibility = GoalVisibility.open),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: ChoiceChip(
                        label: const Text('Keep Surprise'),
                        selected: visibility == GoalVisibility.surprise,
                        selectedColor: AppTheme.secondary.withOpacity(0.18),
                        onSelected: (_) =>
                            setLocal(() => visibility = GoalVisibility.surprise),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(ctx).pop(),
              child: const Text('Cancel'),
            ),
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: AppTheme.success,
                foregroundColor: Colors.white,
              ),
              onPressed: () {
                if (titleCtrl.text.trim().isEmpty) return;
                appState.createLifeGoal(
                  title: titleCtrl.text.trim(),
                  category: category,
                  targetDate: targetCtrl.text.trim(),
                  description: descCtrl.text.trim(),
                  visibility: visibility,
                );
                Navigator.of(ctx).pop();
              },
              child: const Text('Save Goal'),
            ),
          ],
        ),
      ),
    );
  }

  IconData _planIcon(String name) {
    switch (name) {
      case 'walk':
        return Icons.directions_walk_rounded;
      case 'dinner':
        return Icons.restaurant_rounded;
      case 'movie':
        return Icons.movie_outlined;
      case 'hike':
        return Icons.explore_outlined;
      case 'stars':
        return Icons.nightlight_round;
      case 'coffee':
        return Icons.coffee_rounded;
      case 'sun':
        return Icons.wb_sunny_outlined;
      case 'brush':
        return Icons.brush_outlined;
      case 'puzzle':
        return Icons.extension_outlined;
      default:
        return Icons.calendar_today_rounded;
    }
  }

  String _partnerLabel(PartnerRole? role) {
    if (role == null) return 'Partner';
    return role == PartnerRole.female ? 'Priya (Female)' : 'Arjun (Male)';
  }

  @override
  Widget build(BuildContext context) {
    final appState = context.watch<AppState>();
    final scheduledPlans = appState.plans.where((p) => !p.isRequest).toList();
    final acceptedChallenges = appState.challenges
        .where((c) =>
            c.status == ChallengeStatus.accepted ||
            c.status == ChallengeStatus.proofSubmitted ||
            c.status == ChallengeStatus.completed)
        .toList();
    final requestPlans = appState.plans
        .where(
            (p) => p.isRequest || p.requestStatus == PlanRequestStatus.rejected)
        .toList();
    final pendingReqCount = requestPlans
        .where((p) => p.requestStatus == PlanRequestStatus.pending)
        .length;

    final headerTitle = appState.plansSubTab == PlansSubTab.challenges
        ? 'Challenges'
        : appState.plansSubTab == PlansSubTab.goals
            ? 'Life Goals'
            : "Today's Plans";

    final topInset = MediaQuery.of(context).padding.top;

    return Scaffold(
      backgroundColor: AppTheme.background,
      body: Column(
        children: [
          // Clean White Top Bar matching TodaysPlansScreen.tsx
          Container(
            padding: EdgeInsets.only(top: topInset),
            decoration: const BoxDecoration(
              color: Colors.white,
              border: Border(
                bottom: BorderSide(color: Color(0xFFF0F0F0), width: 1),
              ),
            ),
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 760),
                child: SizedBox(
                  height: 56,
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 10),
                    child: Row(
                      children: [
                        IconButton(
                          icon: const Icon(Icons.arrow_back_rounded,
                              color: AppTheme.textPrimary, size: 21),
                          onPressed: () => appState.navigate(AppRoute.home),
                        ),
                        Expanded(
                          child: Text(
                            headerTitle,
                            textAlign: TextAlign.center,
                            style: const TextStyle(
                              fontSize: 17.5,
                              fontWeight: FontWeight.w700,
                              color: AppTheme.textPrimary,
                            ),
                          ),
                        ),
                        if (appState.plansSubTab != PlansSubTab.suggestions)
                          IconButton(
                            icon: const Icon(Icons.add_rounded,
                                color: AppTheme.primary, size: 23),
                            tooltip:
                                appState.plansSubTab == PlansSubTab.challenges
                                    ? 'Create Challenge'
                                    : appState.plansSubTab == PlansSubTab.goals
                                        ? 'Create Life Goal'
                                        : 'New Plan or Request',
                            onPressed: () {
                              if (appState.plansSubTab ==
                                  PlansSubTab.challenges) {
                                _openChallengeDialog(context, appState);
                              } else if (appState.plansSubTab ==
                                  PlansSubTab.goals) {
                                _openCreateGoalDialog(context, appState);
                              } else {
                                _openNewPlanRequestDialog(context, appState);
                              }
                            },
                          )
                        else
                          const SizedBox(width: 40),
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
                  padding: const EdgeInsets.fromLTRB(16, 12, 16, 108),
                  children: [
                    // Segment Tabs matching React TodaysPlansScreen.tsx
                    SingleChildScrollView(
                      scrollDirection: Axis.horizontal,
                      child: Row(
                        children: [
                          _SubTabButton(
                            label: 'Scheduled',
                            active:
                                appState.plansSubTab == PlansSubTab.scheduled,
                            onTap: () =>
                                appState.setPlansSubTab(PlansSubTab.scheduled),
                          ),
                          _SubTabButton(
                            label: 'Requests',
                            badgeCount: pendingReqCount,
                            active:
                                appState.plansSubTab == PlansSubTab.requests,
                            onTap: () =>
                                appState.setPlansSubTab(PlansSubTab.requests),
                          ),
                          _SubTabButton(
                            label: 'Challenges',
                            active:
                                appState.plansSubTab == PlansSubTab.challenges,
                            onTap: () =>
                                appState.setPlansSubTab(PlansSubTab.challenges),
                          ),
                          _SubTabButton(
                            label: 'Life Goals',
                            active: appState.plansSubTab == PlansSubTab.goals,
                            onTap: () =>
                                appState.setPlansSubTab(PlansSubTab.goals),
                          ),
                          _SubTabButton(
                            label: 'Suggestions',
                            active:
                                appState.plansSubTab == PlansSubTab.suggestions,
                            onTap: () => appState
                                .setPlansSubTab(PlansSubTab.suggestions),
                          ),
                          if (appState.plansSubTab == PlansSubTab.suggestions)
                            Padding(
                              padding: const EdgeInsets.only(left: 4),
                              child: InkWell(
                                onTap: appState.shuffleSuggestions,
                                borderRadius: BorderRadius.circular(12),
                                child: const Padding(
                                  padding: EdgeInsets.symmetric(
                                      horizontal: 10, vertical: 8),
                                  child: Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      Icon(Icons.refresh_rounded,
                                          size: 14, color: AppTheme.primary),
                                      SizedBox(width: 4),
                                      Text(
                                        'Refresh',
                                        style: TextStyle(
                                          fontSize: 12,
                                          fontWeight: FontWeight.w600,
                                          color: AppTheme.primary,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 12),

                    // SCHEDULED PLANS & ACCEPTED CHALLENGES
                    if (appState.plansSubTab == PlansSubTab.scheduled) ...[
                      ...scheduledPlans.map((plan) {
                        final linkedMoment = _findProofMoment(appState,
                            plan.proofMomentId, LinkedActivityType.plan, plan.id);
                        final isVerifier =
                            plan.proofStatus == ProofStatus.pendingVerification &&
                                linkedMoment?.proofSubmittedBy !=
                                    appState.activeRole;

                        return _CardShell(
                          accent: plan.color,
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              InkWell(
                                onTap: () => _openPlanActionSheet(
                                    context, appState, plan),
                                borderRadius: BorderRadius.circular(10),
                                child: Row(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    _TintedIconBox(
                                      icon: _planIcon(plan.iconName),
                                      color: plan.color,
                                      size: 44,
                                    ),
                                    const SizedBox(width: 12),
                                    Expanded(
                                      child: Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          Row(
                                            children: [
                                              Expanded(
                                                child: Text(
                                                  plan.title,
                                                  overflow:
                                                      TextOverflow.ellipsis,
                                                  style: const TextStyle(
                                                    fontSize: 14,
                                                    fontWeight: FontWeight.w600,
                                                    color: AppTheme.textPrimary,
                                                  ),
                                                ),
                                              ),
                                              const SizedBox(width: 8),
                                              StatusBadge(
                                                  status: plan.status,
                                                  label: plan.statusLabel),
                                            ],
                                          ),
                                          const SizedBox(height: 2),
                                          Text(
                                            plan.time,
                                            style: const TextStyle(
                                              fontSize: 12,
                                              color: AppTheme.textMuted,
                                            ),
                                          ),
                                          const SizedBox(height: 5),
                                          Text(
                                            plan.description,
                                            maxLines: 2,
                                            overflow: TextOverflow.ellipsis,
                                            style: const TextStyle(
                                              fontSize: 12,
                                              color: AppTheme.textSecondary,
                                              height: 1.35,
                                            ),
                                          ),
                                          if (plan.reasonNote != null &&
                                              plan.reasonNote!.isNotEmpty) ...[
                                            const SizedBox(height: 5),
                                            Text(
                                              'Note: ${plan.reasonNote}',
                                              style: const TextStyle(
                                                fontSize: 11,
                                                fontWeight: FontWeight.w600,
                                                color: Color(0xFFE67E22),
                                              ),
                                            ),
                                          ],
                                        ],
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              const SizedBox(height: 10),
                              Container(
                                padding: const EdgeInsets.only(top: 10),
                                decoration: const BoxDecoration(
                                  border: Border(
                                    top: BorderSide(
                                        color: Color(0xFFF5F5F5), width: 1),
                                  ),
                                ),
                                child: Wrap(
                                  alignment: WrapAlignment.spaceBetween,
                                  crossAxisAlignment: WrapCrossAlignment.center,
                                  spacing: 8,
                                  runSpacing: 6,
                                  children: [
                                    _ProofStatusLine(
                                      proofStatus: plan.proofStatus,
                                      isVerifier: isVerifier,
                                      isSelfMarkedDone:
                                          plan.status == BadgeStatus.completed,
                                    ),
                                    Row(
                                      mainAxisSize: MainAxisSize.min,
                                      children: [
                                        if (linkedMoment != null ||
                                            plan.proofStatus !=
                                                ProofStatus.none) ...[
                                          _CompactPillButton(
                                            icon: Icons.visibility_outlined,
                                            label: isVerifier
                                                ? 'Verify Proof'
                                                : 'Check Proof',
                                            bg: isVerifier
                                                ? AppTheme.success
                                                : AppTheme.secondary
                                                    .withOpacity(0.10),
                                            fg: isVerifier
                                                ? Colors.white
                                                : AppTheme.secondary,
                                            onTap: () => _openProofCheck(
                                              context,
                                              appState,
                                              title: plan.title,
                                              scheduledOrTarget: plan.time,
                                              type: LinkedActivityType.plan,
                                              id: plan.id,
                                              proofStatus: plan.proofStatus,
                                              momentId: plan.proofMomentId,
                                              typeLabel: 'Plan',
                                            ),
                                          ),
                                          const SizedBox(width: 6),
                                        ],
                                        if (plan.proofStatus !=
                                            ProofStatus.verified)
                                          _CompactPillButton(
                                            icon: Icons.camera_alt_outlined,
                                            label: 'Submit Proof',
                                            bg: AppTheme.primary
                                                .withOpacity(0.09),
                                            fg: AppTheme.primary,
                                            onTap: () => _openProofUpload(
                                              context,
                                              appState,
                                              type: LinkedActivityType.plan,
                                              id: plan.id,
                                              title: plan.title,
                                              typeLabel: 'Plan',
                                            ),
                                          ),
                                      ],
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        );
                      }),
                      if (acceptedChallenges.isNotEmpty) ...[
                        const Padding(
                          padding: EdgeInsets.only(top: 6, bottom: 8, left: 2),
                          child: Row(
                            children: [
                              Icon(Icons.local_fire_department_rounded,
                                  size: 16, color: AppTheme.secondary),
                              SizedBox(width: 6),
                              Text(
                                'Accepted Challenges in Schedule',
                                style: TextStyle(
                                  fontSize: 12.5,
                                  fontWeight: FontWeight.w700,
                                  color: AppTheme.secondary,
                                ),
                              ),
                            ],
                          ),
                        ),
                        ...acceptedChallenges.map((ch) {
                          final linkedMoment = _findProofMoment(
                              appState,
                              ch.proofMomentId,
                              LinkedActivityType.challenge,
                              ch.id);
                          final isVerifier = ch.proofStatus ==
                                  ProofStatus.pendingVerification &&
                              linkedMoment?.proofSubmittedBy !=
                                  appState.activeRole;

                          return _CardShell(
                            accent: ch.color,
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    _TintedIconBox(
                                      icon: Icons.local_fire_department_rounded,
                                      color: ch.color,
                                      size: 44,
                                    ),
                                    const SizedBox(width: 12),
                                    Expanded(
                                      child: Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          Row(
                                            children: [
                                              Container(
                                                padding:
                                                    const EdgeInsets.symmetric(
                                                        horizontal: 6,
                                                        vertical: 2),
                                                decoration: BoxDecoration(
                                                  color: AppTheme.secondary
                                                      .withOpacity(0.10),
                                                  borderRadius:
                                                      BorderRadius.circular(6),
                                                ),
                                                child: const Text(
                                                  'Challenge',
                                                  style: TextStyle(
                                                    fontSize: 10,
                                                    fontWeight: FontWeight.w700,
                                                    color: AppTheme.secondary,
                                                  ),
                                                ),
                                              ),
                                              const SizedBox(width: 6),
                                              Expanded(
                                                child: Text(
                                                  ch.title,
                                                  overflow:
                                                      TextOverflow.ellipsis,
                                                  style: const TextStyle(
                                                    fontSize: 14,
                                                    fontWeight: FontWeight.w600,
                                                    color: AppTheme.textPrimary,
                                                  ),
                                                ),
                                              ),
                                              const SizedBox(width: 6),
                                              StatusBadge(
                                                status: ch.status ==
                                                        ChallengeStatus
                                                            .completed
                                                    ? BadgeStatus.active
                                                    : ch.status ==
                                                            ChallengeStatus
                                                                .proofSubmitted
                                                        ? BadgeStatus.pending
                                                        : BadgeStatus.info,
                                                label: ch.status ==
                                                        ChallengeStatus
                                                            .completed
                                                    ? 'Verified Done'
                                                    : ch.status ==
                                                            ChallengeStatus
                                                                .proofSubmitted
                                                        ? 'Proof Pending'
                                                        : 'Scheduled',
                                              ),
                                            ],
                                          ),
                                          const SizedBox(height: 3),
                                          Text(
                                            '${ch.scheduledTime} · ${_partnerLabel(ch.createdBy)} → ${_partnerLabel(ch.targetPartner)}',
                                            style: const TextStyle(
                                              fontSize: 11.5,
                                              color: AppTheme.textMuted,
                                            ),
                                          ),
                                          const SizedBox(height: 5),
                                          Text(
                                            ch.description,
                                            maxLines: 2,
                                            overflow: TextOverflow.ellipsis,
                                            style: const TextStyle(
                                              fontSize: 12,
                                              color: AppTheme.textSecondary,
                                            ),
                                          ),
                                          const SizedBox(height: 5),
                                          Row(
                                            children: [
                                              const Icon(
                                                  Icons.emoji_events_outlined,
                                                  size: 13,
                                                  color: AppTheme.primary),
                                              const SizedBox(width: 4),
                                              Expanded(
                                                child: Text(
                                                  ch.rewardOrStake,
                                                  style: const TextStyle(
                                                    fontSize: 11,
                                                    fontWeight: FontWeight.w600,
                                                    color: AppTheme.primary,
                                                  ),
                                                ),
                                              ),
                                            ],
                                          ),
                                        ],
                                      ),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 10),
                                Container(
                                  padding: const EdgeInsets.only(top: 10),
                                  decoration: const BoxDecoration(
                                    border: Border(
                                      top: BorderSide(
                                          color: Color(0xFFF5F5F5), width: 1),
                                    ),
                                  ),
                                  child: Wrap(
                                    alignment: WrapAlignment.spaceBetween,
                                    crossAxisAlignment:
                                        WrapCrossAlignment.center,
                                    spacing: 8,
                                    runSpacing: 6,
                                    children: [
                                      _ProofStatusLine(
                                        proofStatus: ch.proofStatus,
                                        isVerifier: isVerifier,
                                        isSelfMarkedDone: ch.status ==
                                            ChallengeStatus.completed,
                                      ),
                                      Row(
                                        mainAxisSize: MainAxisSize.min,
                                        children: [
                                          if (linkedMoment != null ||
                                              ch.proofStatus !=
                                                  ProofStatus.none) ...[
                                            _CompactPillButton(
                                              icon: Icons.visibility_outlined,
                                              label: isVerifier
                                                  ? 'Verify Proof'
                                                  : 'Check Proof',
                                              bg: isVerifier
                                                  ? AppTheme.success
                                                  : AppTheme.secondary
                                                      .withOpacity(0.10),
                                              fg: isVerifier
                                                  ? Colors.white
                                                  : AppTheme.secondary,
                                              onTap: () => _openProofCheck(
                                                context,
                                                appState,
                                                title: ch.title,
                                                scheduledOrTarget:
                                                    ch.scheduledTime,
                                                type: LinkedActivityType
                                                    .challenge,
                                                id: ch.id,
                                                proofStatus: ch.proofStatus,
                                                momentId: ch.proofMomentId,
                                                typeLabel: 'Challenge',
                                              ),
                                            ),
                                            const SizedBox(width: 6),
                                          ],
                                          if (ch.proofStatus !=
                                              ProofStatus.verified)
                                            _CompactPillButton(
                                              icon: Icons.camera_alt_outlined,
                                              label: 'Submit Proof',
                                              bg: AppTheme.secondary
                                                  .withOpacity(0.10),
                                              fg: AppTheme.secondary,
                                              onTap: () => _openProofUpload(
                                                context,
                                                appState,
                                                type: LinkedActivityType
                                                    .challenge,
                                                id: ch.id,
                                                title: ch.title,
                                                typeLabel: 'Challenge',
                                              ),
                                            ),
                                        ],
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                          );
                        }),
                      ],
                    ]

                    // REQUESTS TAB
                    else if (appState.plansSubTab == PlansSubTab.requests) ...[
                      _SectionHeaderCard(
                        title: 'Request a Plan Schedule',
                        subtitle:
                            'Send a date/activity request for your partner to accept or reject with a reason.',
                        buttonLabel: '+ Request',
                        buttonColor: AppTheme.primary,
                        onPressed: () =>
                            _openNewPlanRequestDialog(context, appState),
                      ),
                      const SizedBox(height: 12),
                      ...requestPlans.map((req) {
                        final isRejected =
                            req.requestStatus == PlanRequestStatus.rejected;
                        final isAccepted =
                            req.requestStatus == PlanRequestStatus.accepted;
                        final isPending = !isRejected && !isAccepted;
                        final isReceiver = req.requestedTo == appState.activeRole;

                        return _CardShell(
                          accent: req.color,
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          '${_partnerLabel(req.requestedBy)} → ${_partnerLabel(req.requestedTo)}',
                                          style: const TextStyle(
                                            fontSize: 11,
                                            fontWeight: FontWeight.w600,
                                            color: AppTheme.secondary,
                                          ),
                                        ),
                                        const SizedBox(height: 2),
                                        Text(
                                          req.title,
                                          style: const TextStyle(
                                            fontSize: 15,
                                            fontWeight: FontWeight.w700,
                                            color: AppTheme.textPrimary,
                                          ),
                                        ),
                                        Text(
                                          req.time,
                                          style: const TextStyle(
                                            fontSize: 12,
                                            color: AppTheme.textMuted,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                  StatusBadge(
                                    status: isRejected
                                        ? BadgeStatus.warning
                                        : isAccepted
                                            ? BadgeStatus.active
                                            : BadgeStatus.pending,
                                    label: isRejected
                                        ? 'Rejected'
                                        : isAccepted
                                            ? 'Accepted'
                                            : 'Pending',
                                  ),
                                ],
                              ),
                              const SizedBox(height: 8),
                              Text(
                                req.description,
                                style: const TextStyle(
                                  fontSize: 12.5,
                                  color: AppTheme.textSecondary,
                                ),
                              ),
                              if (req.rejectionReason != null &&
                                  req.rejectionReason!.isNotEmpty) ...[
                                const SizedBox(height: 8),
                                Container(
                                  width: double.infinity,
                                  padding: const EdgeInsets.all(10),
                                  decoration: BoxDecoration(
                                    color: AppTheme.danger.withOpacity(0.08),
                                    borderRadius: BorderRadius.circular(10),
                                  ),
                                  child: Text(
                                    'Rejection reason: "${req.rejectionReason}"',
                                    style: const TextStyle(
                                      fontSize: 12,
                                      fontWeight: FontWeight.w500,
                                      color: AppTheme.danger,
                                    ),
                                  ),
                                ),
                              ],
                              if (isPending && isReceiver) ...[
                                const SizedBox(height: 10),
                                Row(
                                  children: [
                                    Expanded(
                                      child: _FullPillAction(
                                        icon: Icons.check_circle_outline_rounded,
                                        label: 'Accept Plan',
                                        bg: AppTheme.success,
                                        fg: Colors.white,
                                        onTap: () => appState
                                            .respondToPlanRequest(req.id, true),
                                      ),
                                    ),
                                    const SizedBox(width: 8),
                                    Expanded(
                                      child: _FullPillAction(
                                        icon: Icons.cancel_outlined,
                                        label: 'Reject with Reason',
                                        bg: AppTheme.danger.withOpacity(0.10),
                                        fg: AppTheme.danger,
                                        onTap: () => _openDeclineDialog(
                                          context,
                                          title: 'Reject Plan Request',
                                          onConfirm: (reason) =>
                                              appState.respondToPlanRequest(
                                                  req.id, false, reason),
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ] else if (isPending) ...[
                                const SizedBox(height: 8),
                                Text(
                                  'Waiting for ${_partnerLabel(req.requestedTo)} to respond.',
                                  style: const TextStyle(
                                    fontSize: 11,
                                    fontStyle: FontStyle.italic,
                                    color: AppTheme.textMuted,
                                  ),
                                ),
                              ],
                            ],
                          ),
                        );
                      }),
                    ]

                    // CHALLENGES TAB (exact match to ds_30e438d4.PNG!)
                    else if (appState.plansSubTab ==
                        PlansSubTab.challenges) ...[
                      _SectionHeaderCard(
                        title: 'Couple Challenges',
                        subtitle:
                            'Challenge each other, schedule a time, accept/reject with reason, & prove completion.',
                        buttonLabel: '+ Challenge',
                        buttonColor: AppTheme.secondary,
                        onPressed: () =>
                            _openChallengeDialog(context, appState),
                      ),
                      const SizedBox(height: 12),
                      ...appState.challenges.map((ch) {
                        final isReceiver =
                            ch.targetPartner == appState.activeRole;
                        final badge = ch.status == ChallengeStatus.completed
                            ? (label: 'Verified Done', status: BadgeStatus.active)
                            : ch.status == ChallengeStatus.proofSubmitted
                                ? (
                                    label: 'Proof Pending',
                                    status: BadgeStatus.pending
                                  )
                                : ch.status == ChallengeStatus.accepted
                                    ? (
                                        label: 'Scheduled',
                                        status: BadgeStatus.completed
                                      )
                                    : ch.status == ChallengeStatus.rejected
                                        ? (
                                            label: 'Declined',
                                            status: BadgeStatus.warning
                                          )
                                        : (
                                            label: 'Invited',
                                            status: BadgeStatus.pending
                                          );

                        return _CardShell(
                          accent: ch.color,
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  _TintedIconBox(
                                    icon: Icons.local_fire_department_rounded,
                                    color: ch.color,
                                    size: 40,
                                  ),
                                  const SizedBox(width: 12),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          '${_partnerLabel(ch.createdBy)} challenged ${_partnerLabel(ch.targetPartner)}',
                                          style: const TextStyle(
                                            fontSize: 11,
                                            fontWeight: FontWeight.w600,
                                            color: AppTheme.secondary,
                                          ),
                                        ),
                                        const SizedBox(height: 1),
                                        Text(
                                          ch.title,
                                          style: const TextStyle(
                                            fontSize: 15,
                                            fontWeight: FontWeight.w700,
                                            color: AppTheme.textPrimary,
                                          ),
                                        ),
                                        Text(
                                          ch.scheduledTime,
                                          style: const TextStyle(
                                            fontSize: 11,
                                            color: AppTheme.textMuted,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                  const SizedBox(width: 8),
                                  StatusBadge(
                                    status: badge.status,
                                    label: badge.label,
                                  ),
                                ],
                              ),
                              const SizedBox(height: 10),
                              Text(
                                ch.description,
                                style: const TextStyle(
                                  fontSize: 12.5,
                                  color: AppTheme.textSecondary,
                                  height: 1.4,
                                ),
                              ),
                              const SizedBox(height: 10),
                              Container(
                                width: double.infinity,
                                padding: const EdgeInsets.symmetric(
                                    horizontal: 12, vertical: 8),
                                decoration: BoxDecoration(
                                  color: const Color(0xFFFFF5F6),
                                  borderRadius: BorderRadius.circular(12),
                                ),
                                child: Row(
                                  children: [
                                    const Icon(Icons.emoji_events_outlined,
                                        size: 15, color: AppTheme.primary),
                                    const SizedBox(width: 6),
                                    Expanded(
                                      child: Text(
                                        'Reward / Stake: ${ch.rewardOrStake}',
                                        style: const TextStyle(
                                          fontSize: 11.5,
                                          fontWeight: FontWeight.w600,
                                          color: AppTheme.primary,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              if (ch.rejectionReason != null &&
                                  ch.rejectionReason!.isNotEmpty) ...[
                                const SizedBox(height: 8),
                                Container(
                                  width: double.infinity,
                                  padding: const EdgeInsets.all(10),
                                  decoration: BoxDecoration(
                                    color: AppTheme.danger.withOpacity(0.08),
                                    borderRadius: BorderRadius.circular(10),
                                  ),
                                  child: Text(
                                    'Decline reason: "${ch.rejectionReason}"',
                                    style: const TextStyle(
                                      fontSize: 12,
                                      color: AppTheme.danger,
                                      fontWeight: FontWeight.w500,
                                    ),
                                  ),
                                ),
                              ],
                              if (ch.status == ChallengeStatus.pending &&
                                  isReceiver) ...[
                                const SizedBox(height: 10),
                                Row(
                                  children: [
                                    Expanded(
                                      child: _FullPillAction(
                                        label: 'Accept Challenge',
                                        bg: AppTheme.success,
                                        fg: Colors.white,
                                        onTap: () => appState
                                            .respondToChallenge(ch.id, true),
                                      ),
                                    ),
                                    const SizedBox(width: 8),
                                    Expanded(
                                      child: _FullPillAction(
                                        label: 'Reject with Reason',
                                        bg: AppTheme.danger.withOpacity(0.10),
                                        fg: AppTheme.danger,
                                        onTap: () => _openDeclineDialog(
                                          context,
                                          title: 'Decline Challenge',
                                          onConfirm: (reason) =>
                                              appState.respondToChallenge(
                                                  ch.id, false, reason),
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ] else if (ch.status == ChallengeStatus.accepted) ...[
                                const SizedBox(height: 10),
                                Container(
                                  padding: const EdgeInsets.only(top: 10),
                                  decoration: const BoxDecoration(
                                    border: Border(
                                      top: BorderSide(
                                          color: Color(0xFFF5F5F5), width: 1),
                                    ),
                                  ),
                                  child: Row(
                                    mainAxisAlignment:
                                        MainAxisAlignment.spaceBetween,
                                    children: [
                                      const Expanded(
                                        child: Text(
                                          'Shown in Scheduled · Submit proof when done',
                                          style: TextStyle(
                                            fontSize: 11,
                                            fontWeight: FontWeight.w500,
                                            color: AppTheme.success,
                                          ),
                                        ),
                                      ),
                                      const SizedBox(width: 8),
                                      _CompactPillButton(
                                        icon: Icons.camera_alt_outlined,
                                        label: 'Submit Proof',
                                        bg: AppTheme.primary,
                                        fg: Colors.white,
                                        onTap: () => _openProofUpload(
                                          context,
                                          appState,
                                          type: LinkedActivityType.challenge,
                                          id: ch.id,
                                          title: ch.title,
                                          typeLabel: 'Challenge',
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ] else if (ch.status ==
                                      ChallengeStatus.proofSubmitted ||
                                  ch.status == ChallengeStatus.completed) ...[
                                const SizedBox(height: 10),
                                Container(
                                  padding: const EdgeInsets.only(top: 10),
                                  decoration: const BoxDecoration(
                                    border: Border(
                                      top: BorderSide(
                                          color: Color(0xFFF5F5F5), width: 1),
                                    ),
                                  ),
                                  child: Row(
                                    mainAxisAlignment:
                                        MainAxisAlignment.spaceBetween,
                                    children: [
                                      Expanded(
                                        child: Text(
                                          ch.status == ChallengeStatus.completed
                                              ? 'Completed & verified by partner ✓'
                                              : 'Proof posted — ready to check & verify',
                                          style: TextStyle(
                                            fontSize: 11,
                                            fontWeight: FontWeight.w600,
                                            color: ch.status ==
                                                    ChallengeStatus.completed
                                                ? AppTheme.success
                                                : AppTheme.warning,
                                          ),
                                        ),
                                      ),
                                      const SizedBox(width: 8),
                                      _CompactPillButton(
                                        icon: Icons.visibility_outlined,
                                        label: 'Check Proof',
                                        bg: AppTheme.secondary.withOpacity(0.10),
                                        fg: AppTheme.secondary,
                                        onTap: () => _openProofCheck(
                                          context,
                                          appState,
                                          title: ch.title,
                                          scheduledOrTarget: ch.scheduledTime,
                                          type: LinkedActivityType.challenge,
                                          id: ch.id,
                                          proofStatus: ch.proofStatus,
                                          momentId: ch.proofMomentId,
                                          typeLabel: 'Challenge',
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ],
                          ),
                        );
                      }),
                      const SizedBox(height: 10),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          const Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'Suggested Challenges (Flip & Schedule)',
                                  style: TextStyle(
                                    fontSize: 13,
                                    fontWeight: FontWeight.w700,
                                    color: AppTheme.textPrimary,
                                  ),
                                ),
                                Text(
                                  'Ice bath, mud bath & more — flip cards for rules or refresh ideas',
                                  style: TextStyle(
                                    fontSize: 11,
                                    color: AppTheme.textSecondary,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(width: 8),
                          InkWell(
                            onTap: appState.shuffleChallengeSuggestions,
                            borderRadius: BorderRadius.circular(12),
                            child: Container(
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 12, vertical: 7),
                              decoration: BoxDecoration(
                                color: Colors.white,
                                borderRadius: BorderRadius.circular(12),
                                border:
                                    Border.all(color: const Color(0xFFFFF5F6)),
                                boxShadow: [
                                  BoxShadow(
                                    color: Colors.black.withOpacity(0.04),
                                    blurRadius: 4,
                                    offset: const Offset(0, 1),
                                  ),
                                ],
                              ),
                              child: const Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Icon(Icons.refresh_rounded,
                                      size: 14, color: AppTheme.primary),
                                  SizedBox(width: 5),
                                  Text(
                                    'Refresh',
                                    style: TextStyle(
                                      fontSize: 12,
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
                      const SizedBox(height: 10),
                      ...appState.challengeSuggestions.take(4).map(
                            (sug) => _PlainCardShell(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Row(
                                    children: [
                                      _TintedIconBox(
                                        icon:
                                            Icons.local_fire_department_rounded,
                                        color: sug.color,
                                        size: 40,
                                      ),
                                      const SizedBox(width: 12),
                                      Expanded(
                                        child: Column(
                                          crossAxisAlignment:
                                              CrossAxisAlignment.start,
                                          children: [
                                            Text(
                                              sug.title,
                                              overflow: TextOverflow.ellipsis,
                                              style: const TextStyle(
                                                fontSize: 14,
                                                fontWeight: FontWeight.w700,
                                                color: AppTheme.textPrimary,
                                              ),
                                            ),
                                            Text(
                                              sug.rewardOrStake,
                                              style: const TextStyle(
                                                fontSize: 11,
                                                color: AppTheme.textMuted,
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),
                                      const SizedBox(width: 8),
                                      StatusBadge(
                                        status: BadgeStatus.info,
                                        label: sug.category,
                                      ),
                                    ],
                                  ),
                                  const SizedBox(height: 10),
                                  Text(
                                    sug.summary,
                                    style: const TextStyle(
                                      fontSize: 12.5,
                                      color: AppTheme.textSecondary,
                                      height: 1.4,
                                    ),
                                  ),
                                  const SizedBox(height: 4),
                                  Text(
                                    sug.details,
                                    style: const TextStyle(
                                      fontSize: 11.5,
                                      color: AppTheme.textMuted,
                                      height: 1.35,
                                    ),
                                  ),
                                  const SizedBox(height: 12),
                                  Row(
                                    mainAxisAlignment:
                                        MainAxisAlignment.spaceBetween,
                                    children: [
                                      InkWell(
                                        onTap: () => appState
                                            .flipChallengeSuggestion(sug.id),
                                        borderRadius: BorderRadius.circular(8),
                                        child: const Padding(
                                          padding: EdgeInsets.symmetric(
                                              horizontal: 8, vertical: 6),
                                          child: Row(
                                            mainAxisSize: MainAxisSize.min,
                                            children: [
                                              Icon(Icons.repeat_rounded,
                                                  size: 16,
                                                  color: AppTheme.primary),
                                              SizedBox(width: 5),
                                              Text(
                                                'Flip',
                                                style: TextStyle(
                                                  fontSize: 12,
                                                  fontWeight: FontWeight.w600,
                                                  color: AppTheme.primary,
                                                ),
                                              ),
                                            ],
                                          ),
                                        ),
                                      ),
                                      _CompactPillButton(
                                        icon: Icons.add_rounded,
                                        label: 'Schedule Challenge',
                                        bg: AppTheme.secondary.withOpacity(0.10),
                                        fg: AppTheme.secondary,
                                        onTap: () => _openChallengeDialog(
                                          context,
                                          appState,
                                          prefillTitle: sug.title,
                                          prefillDesc: sug.details,
                                          prefillStake: sug.rewardOrStake,
                                        ),
                                      ),
                                    ],
                                  ),
                                ],
                              ),
                            ),
                          ),
                    ]

                    // LIFE GOALS TAB
                    else if (appState.plansSubTab == PlansSubTab.goals) ...[
                      _SectionHeaderCard(
                        title: 'Shared Life Goals',
                        subtitle:
                            'Long-term couple dreams & milestones backed by proof in Moments.',
                        buttonLabel: '+ Goal',
                        buttonColor: AppTheme.success,
                        onPressed: () =>
                            _openCreateGoalDialog(context, appState),
                      ),
                      const SizedBox(height: 12),
                      ...appState.lifeGoals.map((goal) {
                        final isCreator = goal.createdBy == appState.activeRole;
                        final isHiddenSurprise =
                            goal.visibility == GoalVisibility.surprise &&
                                !isCreator &&
                                goal.status != LifeGoalStatus.achieved;

                        return _CardShell(
                          accent: isHiddenSurprise
                              ? AppTheme.secondary
                              : goal.color,
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  _TintedIconBox(
                                    icon: isHiddenSurprise
                                        ? Icons.card_giftcard_rounded
                                        : Icons.track_changes_rounded,
                                    color: isHiddenSurprise
                                        ? AppTheme.secondary
                                        : goal.color,
                                    size: 40,
                                  ),
                                  const SizedBox(width: 12),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Wrap(
                                          crossAxisAlignment:
                                              WrapCrossAlignment.center,
                                          spacing: 6,
                                          runSpacing: 4,
                                          children: [
                                            Text(
                                              isHiddenSurprise
                                                  ? 'Secret Goal'
                                                  : goal.category,
                                              style: const TextStyle(
                                                fontSize: 11,
                                                fontWeight: FontWeight.w600,
                                                color: AppTheme.textSecondary,
                                              ),
                                            ),
                                            Text(
                                              '· ${isHiddenSurprise ? 'Surprise for you' : 'Target: ${goal.targetDate}'}',
                                              style: const TextStyle(
                                                fontSize: 11,
                                                color: AppTheme.textMuted,
                                              ),
                                            ),
                                            Container(
                                              padding:
                                                  const EdgeInsets.symmetric(
                                                      horizontal: 6,
                                                      vertical: 2),
                                              decoration: BoxDecoration(
                                                color: (goal.visibility ==
                                                            GoalVisibility
                                                                .surprise
                                                        ? AppTheme.secondary
                                                        : AppTheme.success)
                                                    .withOpacity(0.10),
                                                borderRadius:
                                                    BorderRadius.circular(6),
                                              ),
                                              child: Row(
                                                mainAxisSize: MainAxisSize.min,
                                                children: [
                                                  Icon(
                                                    goal.visibility ==
                                                            GoalVisibility
                                                                .surprise
                                                        ? Icons.lock_outline
                                                        : Icons.public_rounded,
                                                    size: 10,
                                                    color: goal.visibility ==
                                                            GoalVisibility
                                                                .surprise
                                                        ? AppTheme.secondary
                                                        : AppTheme.success,
                                                  ),
                                                  const SizedBox(width: 3),
                                                  Text(
                                                    goal.visibility ==
                                                            GoalVisibility
                                                                .surprise
                                                        ? 'Surprise'
                                                        : 'Open',
                                                    style: TextStyle(
                                                      fontSize: 10,
                                                      fontWeight:
                                                          FontWeight.w700,
                                                      color: goal.visibility ==
                                                              GoalVisibility
                                                                  .surprise
                                                          ? AppTheme.secondary
                                                          : AppTheme.success,
                                                    ),
                                                  ),
                                                ],
                                              ),
                                            ),
                                          ],
                                        ),
                                        const SizedBox(height: 3),
                                        Text(
                                          isHiddenSurprise
                                              ? '🎁 Surprise Life Goal from ${_partnerLabel(goal.createdBy)}'
                                              : goal.title,
                                          style: const TextStyle(
                                            fontSize: 15,
                                            fontWeight: FontWeight.w700,
                                            color: AppTheme.textPrimary,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                  const SizedBox(width: 6),
                                  StatusBadge(
                                    status: goal.status ==
                                            LifeGoalStatus.achieved
                                        ? BadgeStatus.active
                                        : goal.status ==
                                                LifeGoalStatus.proofSubmitted
                                            ? BadgeStatus.pending
                                            : BadgeStatus.info,
                                    label: goal.status ==
                                            LifeGoalStatus.achieved
                                        ? 'Achieved ✓'
                                        : goal.status ==
                                                LifeGoalStatus.proofSubmitted
                                            ? 'Proof Pending'
                                            : isHiddenSurprise
                                                ? 'Surprise'
                                                : 'In Progress',
                                  ),
                                ],
                              ),
                              const SizedBox(height: 10),
                              Text(
                                isHiddenSurprise
                                    ? 'Shh! ${_partnerLabel(goal.createdBy)} kept this life goal as a surprise. It stays hidden until they switch it to Open or verify its milestone proof.'
                                    : goal.description,
                                style: const TextStyle(
                                  fontSize: 12.5,
                                  color: AppTheme.textSecondary,
                                  height: 1.4,
                                ),
                              ),
                              const SizedBox(height: 10),
                              Container(
                                padding: const EdgeInsets.only(top: 10),
                                decoration: const BoxDecoration(
                                  border: Border(
                                    top: BorderSide(
                                        color: Color(0xFFF5F5F5), width: 1),
                                  ),
                                ),
                                child: Wrap(
                                  alignment: WrapAlignment.spaceBetween,
                                  crossAxisAlignment: WrapCrossAlignment.center,
                                  spacing: 8,
                                  runSpacing: 6,
                                  children: [
                                    if (isCreator &&
                                        goal.status != LifeGoalStatus.achieved)
                                      _CompactPillButton(
                                        icon: goal.visibility ==
                                                GoalVisibility.surprise
                                            ? Icons.public_rounded
                                            : Icons.lock_outline_rounded,
                                        label: goal.visibility ==
                                                GoalVisibility.surprise
                                            ? 'Make Open'
                                            : 'Keep Surprise',
                                        bg: const Color(0xFFF5F5F5),
                                        fg: AppTheme.textPrimary,
                                        onTap: () => appState
                                            .toggleLifeGoalVisibility(goal.id),
                                      )
                                    else
                                      const SizedBox.shrink(),
                                    Row(
                                      mainAxisSize: MainAxisSize.min,
                                      children: [
                                        if (goal.status ==
                                            LifeGoalStatus.achieved) ...[
                                          const Icon(Icons.verified_user_outlined,
                                              size: 14,
                                              color: AppTheme.success),
                                          const SizedBox(width: 4),
                                          const Text(
                                            'Milestone verified',
                                            style: TextStyle(
                                              fontSize: 11,
                                              fontWeight: FontWeight.w600,
                                              color: AppTheme.success,
                                            ),
                                          ),
                                          if (goal.proofMomentId != null) ...[
                                            const SizedBox(width: 8),
                                            _CompactPillButton(
                                              icon: Icons.visibility_outlined,
                                              label: 'Check Proof',
                                              bg: AppTheme.success
                                                  .withOpacity(0.12),
                                              fg: AppTheme.success,
                                              onTap: () => _openProofCheck(
                                                context,
                                                appState,
                                                title: goal.title,
                                                scheduledOrTarget:
                                                    goal.targetDate,
                                                type: LinkedActivityType.goal,
                                                id: goal.id,
                                                proofStatus: goal.proofStatus,
                                                momentId: goal.proofMomentId,
                                                typeLabel: 'Life Goal',
                                              ),
                                            ),
                                          ],
                                        ] else if (goal.status ==
                                            LifeGoalStatus.proofSubmitted) ...[
                                          const Text(
                                            'Proof awaiting check',
                                            style: TextStyle(
                                              fontSize: 11,
                                              fontWeight: FontWeight.w600,
                                              color: AppTheme.warning,
                                            ),
                                          ),
                                          const SizedBox(width: 8),
                                          _CompactPillButton(
                                            icon: Icons.visibility_outlined,
                                            label: 'Verify / Check Proof',
                                            bg: AppTheme.secondary
                                                .withOpacity(0.10),
                                            fg: AppTheme.secondary,
                                            onTap: () => _openProofCheck(
                                              context,
                                              appState,
                                              title: goal.title,
                                              scheduledOrTarget: goal.targetDate,
                                              type: LinkedActivityType.goal,
                                              id: goal.id,
                                              proofStatus: goal.proofStatus,
                                              momentId: goal.proofMomentId,
                                              typeLabel: 'Life Goal',
                                            ),
                                          ),
                                        ] else if (isHiddenSurprise)
                                          Text(
                                            'Created by ${_partnerLabel(goal.createdBy)}',
                                            style: const TextStyle(
                                              fontSize: 11,
                                              fontWeight: FontWeight.w500,
                                              color: AppTheme.secondary,
                                            ),
                                          )
                                        else
                                          _CompactPillButton(
                                            icon: Icons.camera_alt_outlined,
                                            label: 'Upload Proof',
                                            bg: AppTheme.success
                                                .withOpacity(0.12),
                                            fg: AppTheme.success,
                                            onTap: () => _openProofUpload(
                                              context,
                                              appState,
                                              type: LinkedActivityType.goal,
                                              id: goal.id,
                                              title: goal.title,
                                              typeLabel: 'Life Goal',
                                            ),
                                          ),
                                      ],
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        );
                      }),
                    ]

                    // SUGGESTIONS TAB
                    else ...[
                      ...appState.suggestions.take(4).map(
                            (sug) => _PlainCardShell(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Row(
                                    children: [
                                      _TintedIconBox(
                                        icon: _planIcon(sug.iconName),
                                        color: sug.color,
                                        size: 40,
                                      ),
                                      const SizedBox(width: 12),
                                      Expanded(
                                        child: Text(
                                          sug.title,
                                          style: const TextStyle(
                                            fontSize: 14,
                                            fontWeight: FontWeight.w700,
                                            color: AppTheme.textPrimary,
                                          ),
                                        ),
                                      ),
                                      const SizedBox(width: 8),
                                      StatusBadge(
                                        status: sug.status,
                                        label: sug.statusLabel,
                                      ),
                                    ],
                                  ),
                                  const SizedBox(height: 10),
                                  Text(
                                    sug.description,
                                    style: const TextStyle(
                                      fontSize: 13,
                                      color: AppTheme.textSecondary,
                                      height: 1.4,
                                    ),
                                  ),
                                  const SizedBox(height: 12),
                                  Row(
                                    mainAxisAlignment:
                                        MainAxisAlignment.spaceBetween,
                                    children: [
                                      InkWell(
                                        onTap: () =>
                                            appState.flipSuggestion(sug.id),
                                        borderRadius: BorderRadius.circular(8),
                                        child: const Padding(
                                          padding: EdgeInsets.symmetric(
                                              horizontal: 8, vertical: 6),
                                          child: Row(
                                            mainAxisSize: MainAxisSize.min,
                                            children: [
                                              Icon(Icons.repeat_rounded,
                                                  size: 16,
                                                  color: AppTheme.primary),
                                              SizedBox(width: 5),
                                              Text(
                                                'Flip',
                                                style: TextStyle(
                                                  fontSize: 12,
                                                  fontWeight: FontWeight.w600,
                                                  color: AppTheme.primary,
                                                ),
                                              ),
                                            ],
                                          ),
                                        ),
                                      ),
                                      InkWell(
                                        onTap: () =>
                                            _openSuggestionScheduleDialog(
                                                context, appState, sug),
                                        borderRadius: BorderRadius.circular(12),
                                        child: Container(
                                          width: 40,
                                          height: 40,
                                          decoration: BoxDecoration(
                                            color: AppTheme.primary
                                                .withOpacity(0.08),
                                            borderRadius:
                                                BorderRadius.circular(12),
                                          ),
                                          child: const Icon(
                                            Icons.add_rounded,
                                            color: AppTheme.primary,
                                            size: 21,
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                ],
                              ),
                            ),
                          ),
                    ],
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

class _SubTabButton extends StatelessWidget {
  final String label;
  final int? badgeCount;
  final bool active;
  final VoidCallback onTap;

  const _SubTabButton({
    required this.label,
    this.badgeCount,
    required this.active,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(right: 8),
      child: Material(
        color: active ? AppTheme.primary.withOpacity(0.08) : Colors.white,
        borderRadius: BorderRadius.circular(14),
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(14),
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 9),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(14),
              border: Border.all(
                color: active ? AppTheme.primary : const Color(0xFFFFF5F6),
                width: 1,
              ),
              boxShadow: active
                  ? null
                  : [
                      BoxShadow(
                        color: Colors.black.withOpacity(0.04),
                        blurRadius: 6,
                        offset: const Offset(0, 2),
                      ),
                    ],
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  label,
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                    color: active ? AppTheme.primary : AppTheme.textPrimary,
                  ),
                ),
                if (badgeCount != null && badgeCount! > 0) ...[
                  const SizedBox(width: 6),
                  Container(
                    width: 18,
                    height: 18,
                    alignment: Alignment.center,
                    decoration: const BoxDecoration(
                      color: AppTheme.primary,
                      shape: BoxShape.circle,
                    ),
                    child: Text(
                      '$badgeCount',
                      style: const TextStyle(
                        fontSize: 10,
                        fontWeight: FontWeight.w700,
                        color: Colors.white,
                        height: 1,
                      ),
                    ),
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _SectionHeaderCard extends StatelessWidget {
  final String title;
  final String subtitle;
  final String buttonLabel;
  final Color buttonColor;
  final VoidCallback onPressed;

  const _SectionHeaderCard({
    required this.title,
    required this.subtitle,
    required this.buttonLabel,
    required this.buttonColor,
    required this.onPressed,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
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
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    fontSize: 13.5,
                    fontWeight: FontWeight.w700,
                    color: AppTheme.textPrimary,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  subtitle,
                  style: const TextStyle(
                    fontSize: 11,
                    color: AppTheme.textSecondary,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 10),
          Material(
            color: buttonColor,
            borderRadius: BorderRadius.circular(12),
            child: InkWell(
              onTap: onPressed,
              borderRadius: BorderRadius.circular(12),
              child: Padding(
                padding:
                    const EdgeInsets.symmetric(horizontal: 14, vertical: 9),
                child: Text(
                  buttonLabel,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _CardShell extends StatelessWidget {
  final Color accent;
  final Widget child;

  const _CardShell({required this.accent, required this.child});

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.06),
            blurRadius: 10,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(16),
        child: Container(
          decoration: BoxDecoration(
            border: Border(left: BorderSide(color: accent, width: 3.5)),
          ),
          padding: const EdgeInsets.all(14),
          child: child,
        ),
      ),
    );
  }
}

class _PlainCardShell extends StatelessWidget {
  final Widget child;

  const _PlainCardShell({required this.child});

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(15),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: const Color(0xFFFFF5F6)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: child,
    );
  }
}

class _TintedIconBox extends StatelessWidget {
  final IconData icon;
  final Color color;
  final double size;

  const _TintedIconBox({
    required this.icon,
    required this.color,
    this.size = 40,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: color.withOpacity(0.12),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Icon(icon, color: color, size: size * 0.5),
    );
  }
}

class _CompactPillButton extends StatelessWidget {
  final IconData icon;
  final String label;
  final Color bg;
  final Color fg;
  final VoidCallback onTap;

  const _CompactPillButton({
    required this.icon,
    required this.label,
    required this.bg,
    required this.fg,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: bg,
      borderRadius: BorderRadius.circular(12),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 6),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(icon, size: 13.5, color: fg),
              const SizedBox(width: 5),
              Text(
                label,
                style: TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.w600,
                  color: fg,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _FullPillAction extends StatelessWidget {
  final IconData? icon;
  final String label;
  final Color bg;
  final Color fg;
  final VoidCallback onTap;

  const _FullPillAction({
    this.icon,
    required this.label,
    required this.bg,
    required this.fg,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: bg,
      borderRadius: BorderRadius.circular(12),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 9),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              if (icon != null) ...[
                Icon(icon, size: 15, color: fg),
                const SizedBox(width: 5),
              ],
              Text(
                label,
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                  color: fg,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ProofStatusLine extends StatelessWidget {
  final ProofStatus proofStatus;
  final bool isVerifier;
  final bool isSelfMarkedDone;

  const _ProofStatusLine({
    required this.proofStatus,
    required this.isVerifier,
    required this.isSelfMarkedDone,
  });

  @override
  Widget build(BuildContext context) {
    if (proofStatus == ProofStatus.verified) {
      return const Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.verified_user_outlined, size: 14, color: AppTheme.success),
          SizedBox(width: 5),
          Text(
            'Completed & partner verified',
            style: TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.w600,
              color: AppTheme.success,
            ),
          ),
        ],
      );
    }
    if (proofStatus == ProofStatus.pendingVerification) {
      return Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(Icons.access_time_rounded,
              size: 14, color: AppTheme.warning),
          const SizedBox(width: 5),
          Text(
            isVerifier
                ? 'Partner uploaded proof — verify now!'
                : 'Proof posted — awaiting partner check',
            style: const TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.w600,
              color: AppTheme.warning,
            ),
          ),
        ],
      );
    }
    if (proofStatus == ProofStatus.rejected) {
      return const Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.cancel_outlined, size: 14, color: AppTheme.danger),
          SizedBox(width: 5),
          Text(
            'Proof declined — re-upload needed',
            style: TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.w600,
              color: AppTheme.danger,
            ),
          ),
        ],
      );
    }
    if (isSelfMarkedDone) {
      return const Text(
        'Self-marked done (add proof to verify)',
        style: TextStyle(
          fontSize: 11,
          fontWeight: FontWeight.w500,
          color: Color(0xFFE67E22),
        ),
      );
    }
    return const Text(
      'Not completed yet',
      style: TextStyle(
        fontSize: 11,
        color: AppTheme.textMuted,
      ),
    );
  }
}

