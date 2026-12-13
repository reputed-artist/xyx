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
        .where((p) => p.isRequest || p.requestStatus == PlanRequestStatus.rejected)
        .toList();

    return Scaffold(
      backgroundColor: AppTheme.background,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: AppTheme.textPrimary),
          onPressed: () => appState.navigate(AppRoute.home),
        ),
        title: const Text(
          "Plans, Challenges & Goals",
          style: TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.w700,
            color: AppTheme.textPrimary,
          ),
        ),
        actions: [
          if (appState.plansSubTab != PlansSubTab.suggestions)
            IconButton(
              icon: const Icon(Icons.add_circle_outline,
                  color: AppTheme.primary),
              tooltip: appState.plansSubTab == PlansSubTab.challenges
                  ? 'Create Challenge'
                  : appState.plansSubTab == PlansSubTab.goals
                      ? 'Create Life Goal'
                      : 'New Plan or Request',
              onPressed: () {
                if (appState.plansSubTab == PlansSubTab.challenges) {
                  _openChallengeDialog(context, appState);
                } else if (appState.plansSubTab == PlansSubTab.goals) {
                  _openCreateGoalDialog(context, appState);
                } else {
                  _openNewPlanRequestDialog(context, appState);
                }
              },
            ),
        ],
      ),
      body: Column(
        children: [
          // 5 Sub-Tabs (Couple Level strictly kept on Profile only)
          Container(
            color: Colors.white,
            padding: const EdgeInsets.fromLTRB(12, 4, 12, 10),
            child: SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                children: [
                  _SubTabButton(
                    label: 'Scheduled (${scheduledPlans.length + acceptedChallenges.length})',
                    active: appState.plansSubTab == PlansSubTab.scheduled,
                    onTap: () => appState.setPlansSubTab(PlansSubTab.scheduled),
                  ),
                  _SubTabButton(
                    label: 'Requests (${requestPlans.length})',
                    active: appState.plansSubTab == PlansSubTab.requests,
                    onTap: () => appState.setPlansSubTab(PlansSubTab.requests),
                  ),
                  _SubTabButton(
                    label: 'Challenges (${appState.challenges.length})',
                    active: appState.plansSubTab == PlansSubTab.challenges,
                    onTap: () => appState.setPlansSubTab(PlansSubTab.challenges),
                  ),
                  _SubTabButton(
                    label: 'Life Goals (${appState.lifeGoals.length})',
                    active: appState.plansSubTab == PlansSubTab.goals,
                    onTap: () => appState.setPlansSubTab(PlansSubTab.goals),
                  ),
                  _SubTabButton(
                    label: 'Suggestions',
                    active: appState.plansSubTab == PlansSubTab.suggestions,
                    onTap: () =>
                        appState.setPlansSubTab(PlansSubTab.suggestions),
                  ),
                ],
              ),
            ),
          ),
          Expanded(
            child: ListView(
              padding: const EdgeInsets.fromLTRB(16, 14, 16, 104),
              children: [
                if (appState.plansSubTab == PlansSubTab.scheduled) ...[
                  ...scheduledPlans.map(
                    (plan) => _CardShell(
                      accent: plan.color,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          InkWell(
                            onTap: () =>
                                _openPlanActionSheet(context, appState, plan),
                            borderRadius: BorderRadius.circular(10),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  mainAxisAlignment:
                                      MainAxisAlignment.spaceBetween,
                                  children: [
                                    Expanded(
                                      child: Text(
                                        plan.title,
                                        style: const TextStyle(
                                          fontSize: 15,
                                          fontWeight: FontWeight.w700,
                                        ),
                                      ),
                                    ),
                                    StatusBadge(
                                        status: plan.status,
                                        label: plan.statusLabel),
                                  ],
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  plan.time,
                                  style: const TextStyle(
                                    fontSize: 12,
                                    fontWeight: FontWeight.w600,
                                    color: AppTheme.primary,
                                  ),
                                ),
                                const SizedBox(height: 6),
                                Text(
                                  plan.description,
                                  style: const TextStyle(
                                    fontSize: 13,
                                    color: AppTheme.textSecondary,
                                  ),
                                ),
                                if (plan.reasonNote != null &&
                                    plan.reasonNote!.isNotEmpty) ...[
                                  const SizedBox(height: 6),
                                  Text(
                                    'Note: ${plan.reasonNote}',
                                    style: const TextStyle(
                                      fontSize: 12,
                                      fontWeight: FontWeight.w600,
                                      color: AppTheme.warning,
                                    ),
                                  ),
                                ],
                              ],
                            ),
                          ),
                          const SizedBox(height: 10),
                          Wrap(
                            spacing: 8,
                            runSpacing: 6,
                            children: [
                              OutlinedButton.icon(
                                onPressed: () => _openProofCheck(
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
                                icon: const Icon(Icons.verified_user, size: 15),
                                label: const Text('Check Proof'),
                              ),
                              ElevatedButton.icon(
                                onPressed: () => _openProofUpload(
                                  context,
                                  appState,
                                  type: LinkedActivityType.plan,
                                  id: plan.id,
                                  title: plan.title,
                                  typeLabel: 'Plan',
                                ),
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: AppTheme.primary,
                                  foregroundColor: Colors.white,
                                ),
                                icon: const Icon(Icons.camera_alt, size: 15),
                                label: const Text('Submit Proof'),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ),
                  if (acceptedChallenges.isNotEmpty) ...[
                    const Padding(
                      padding: EdgeInsets.symmetric(vertical: 8),
                      child: Text(
                        'Accepted Challenges in Schedule',
                        style: TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w700,
                          color: AppTheme.secondary,
                        ),
                      ),
                    ),
                    ...acceptedChallenges.map(
                      (ch) => _CardShell(
                        accent: ch.color,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Expanded(
                                  child: Text(
                                    '🔥 ${ch.title}',
                                    style: const TextStyle(
                                      fontSize: 15,
                                      fontWeight: FontWeight.w700,
                                    ),
                                  ),
                                ),
                                StatusBadge(
                                  status: ch.status == ChallengeStatus.completed
                                      ? BadgeStatus.completed
                                      : BadgeStatus.active,
                                  label: ch.status == ChallengeStatus.completed
                                      ? 'Verified'
                                      : 'Accepted Challenge',
                                ),
                              ],
                            ),
                            const SizedBox(height: 4),
                            Text(
                              '${ch.scheduledTime} · Stake: ${ch.rewardOrStake}',
                              style: const TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.w600,
                                color: AppTheme.secondary,
                              ),
                            ),
                            const SizedBox(height: 6),
                            Text(
                              ch.description,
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
                                OutlinedButton.icon(
                                  onPressed: () => _openProofCheck(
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
                                  icon:
                                      const Icon(Icons.verified_user, size: 15),
                                  label: const Text('Check Proof'),
                                ),
                                ElevatedButton.icon(
                                  onPressed: () => _openProofUpload(
                                    context,
                                    appState,
                                    type: LinkedActivityType.challenge,
                                    id: ch.id,
                                    title: ch.title,
                                    typeLabel: 'Challenge',
                                  ),
                                  style: ElevatedButton.styleFrom(
                                    backgroundColor: AppTheme.secondary,
                                    foregroundColor: Colors.white,
                                  ),
                                  icon: const Icon(Icons.camera_alt, size: 15),
                                  label: const Text('Submit Proof'),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ] else if (appState.plansSubTab == PlansSubTab.requests) ...[
                  ElevatedButton.icon(
                    onPressed: () => _openNewPlanRequestDialog(context, appState),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppTheme.primary,
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(vertical: 12),
                      shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(14)),
                    ),
                    icon: const Icon(Icons.add),
                    label: const Text('Request New Plan Schedule',
                        style: TextStyle(fontWeight: FontWeight.w700)),
                  ),
                  const SizedBox(height: 12),
                  ...requestPlans.map(
                    (req) {
                      final isRejected =
                          req.requestStatus == PlanRequestStatus.rejected;
                      final canRespond = !isRejected &&
                          req.requestedTo == appState.activeRole;
                      return _CardShell(
                        accent: req.color,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Expanded(
                                  child: Text(
                                    req.title,
                                    style: const TextStyle(
                                        fontSize: 15,
                                        fontWeight: FontWeight.w700),
                                  ),
                                ),
                                StatusBadge(
                                  status: isRejected
                                      ? BadgeStatus.warning
                                      : BadgeStatus.pending,
                                  label: isRejected ? 'Declined' : 'Requested',
                                ),
                              ],
                            ),
                            const SizedBox(height: 4),
                            Text(
                              '${req.time} · From ${req.requestedBy == PartnerRole.male ? 'Arjun' : 'Priya'} to ${req.requestedTo == PartnerRole.male ? 'Arjun' : 'Priya'}',
                              style: const TextStyle(
                                  fontSize: 12,
                                  fontWeight: FontWeight.w600,
                                  color: AppTheme.primary),
                            ),
                            const SizedBox(height: 6),
                            Text(req.description,
                                style: const TextStyle(
                                    fontSize: 13,
                                    color: AppTheme.textSecondary)),
                            if (req.rejectionReason != null &&
                                req.rejectionReason!.isNotEmpty) ...[
                              const SizedBox(height: 6),
                              Text(
                                'Decline reason: ${req.rejectionReason}',
                                style: const TextStyle(
                                  fontSize: 12,
                                  fontWeight: FontWeight.w600,
                                  color: AppTheme.danger,
                                ),
                              ),
                            ],
                            if (canRespond) ...[
                              const SizedBox(height: 10),
                              Row(
                                children: [
                                  Expanded(
                                    child: ElevatedButton(
                                      onPressed: () =>
                                          appState.respondToPlanRequest(
                                              req.id, true),
                                      style: ElevatedButton.styleFrom(
                                        backgroundColor: AppTheme.success,
                                        foregroundColor: Colors.white,
                                      ),
                                      child: const Text('Accept Plan'),
                                    ),
                                  ),
                                  const SizedBox(width: 8),
                                  Expanded(
                                    child: OutlinedButton(
                                      onPressed: () => _openDeclineDialog(
                                        context,
                                        title: 'Decline Plan Request',
                                        onConfirm: (reason) =>
                                            appState.respondToPlanRequest(
                                                req.id, false, reason),
                                      ),
                                      style: OutlinedButton.styleFrom(
                                        foregroundColor: AppTheme.danger,
                                        side: const BorderSide(
                                            color: AppTheme.danger),
                                      ),
                                      child: const Text('Decline + Reason'),
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ],
                        ),
                      );
                    },
                  ),
                ] else if (appState.plansSubTab == PlansSubTab.challenges) ...[
                  ElevatedButton.icon(
                    onPressed: () => _openChallengeDialog(context, appState),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppTheme.secondary,
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(vertical: 12),
                      shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(14)),
                    ),
                    icon: const Icon(Icons.local_fire_department),
                    label: const Text('Create & Schedule New Challenge',
                        style: TextStyle(fontWeight: FontWeight.w700)),
                  ),
                  const SizedBox(height: 12),
                  ...appState.challenges.map(
                    (ch) {
                      final canRespond = ch.status == ChallengeStatus.pending &&
                          ch.targetPartner == appState.activeRole;
                      return _CardShell(
                        accent: ch.color,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Expanded(
                                  child: Text(
                                    ch.title,
                                    style: const TextStyle(
                                        fontSize: 15,
                                        fontWeight: FontWeight.w700),
                                  ),
                                ),
                                StatusBadge(
                                  status: ch.status == ChallengeStatus.completed
                                      ? BadgeStatus.completed
                                      : ch.status == ChallengeStatus.rejected
                                          ? BadgeStatus.warning
                                          : ch.status == ChallengeStatus.accepted
                                              ? BadgeStatus.active
                                              : BadgeStatus.pending,
                                  label: ch.status.name.toUpperCase(),
                                ),
                              ],
                            ),
                            const SizedBox(height: 4),
                            Text(
                              '${ch.scheduledTime} · Stake: ${ch.rewardOrStake}',
                              style: const TextStyle(
                                  fontSize: 12,
                                  fontWeight: FontWeight.w600,
                                  color: AppTheme.secondary),
                            ),
                            const SizedBox(height: 6),
                            Text(ch.description,
                                style: const TextStyle(
                                    fontSize: 13,
                                    color: AppTheme.textSecondary)),
                            if (ch.rejectionReason != null &&
                                ch.rejectionReason!.isNotEmpty) ...[
                              const SizedBox(height: 6),
                              Text(
                                'Declined: ${ch.rejectionReason}',
                                style: const TextStyle(
                                    fontSize: 12,
                                    color: AppTheme.danger,
                                    fontWeight: FontWeight.w600),
                              ),
                            ],
                            const SizedBox(height: 10),
                            if (canRespond)
                              Row(
                                children: [
                                  Expanded(
                                    child: ElevatedButton(
                                      onPressed: () =>
                                          appState.respondToChallenge(
                                              ch.id, true),
                                      style: ElevatedButton.styleFrom(
                                        backgroundColor: AppTheme.success,
                                        foregroundColor: Colors.white,
                                      ),
                                      child: const Text('Accept Challenge'),
                                    ),
                                  ),
                                  const SizedBox(width: 8),
                                  Expanded(
                                    child: OutlinedButton(
                                      onPressed: () => _openDeclineDialog(
                                        context,
                                        title: 'Decline Challenge',
                                        onConfirm: (reason) =>
                                            appState.respondToChallenge(
                                                ch.id, false, reason),
                                      ),
                                      style: OutlinedButton.styleFrom(
                                        foregroundColor: AppTheme.danger,
                                        side: const BorderSide(
                                            color: AppTheme.danger),
                                      ),
                                      child: const Text('Decline + Reason'),
                                    ),
                                  ),
                                ],
                              )
                            else if (ch.status != ChallengeStatus.rejected)
                              Wrap(
                                spacing: 8,
                                runSpacing: 6,
                                children: [
                                  OutlinedButton.icon(
                                    onPressed: () => _openProofCheck(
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
                                    icon: const Icon(Icons.verified_user,
                                        size: 15),
                                    label: const Text('Check Proof'),
                                  ),
                                  ElevatedButton.icon(
                                    onPressed: () => _openProofUpload(
                                      context,
                                      appState,
                                      type: LinkedActivityType.challenge,
                                      id: ch.id,
                                      title: ch.title,
                                      typeLabel: 'Challenge',
                                    ),
                                    style: ElevatedButton.styleFrom(
                                      backgroundColor: AppTheme.secondary,
                                      foregroundColor: Colors.white,
                                    ),
                                    icon: const Icon(Icons.camera_alt, size: 15),
                                    label: const Text('Submit Proof'),
                                  ),
                                ],
                              ),
                          ],
                        ),
                      );
                    },
                  ),
                  const SizedBox(height: 14),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text(
                        'Suggested Challenges (Flip & Schedule)',
                        style: TextStyle(
                            fontSize: 15, fontWeight: FontWeight.w700),
                      ),
                      TextButton.icon(
                        onPressed: appState.shuffleChallengeSuggestions,
                        icon: const Icon(Icons.refresh, size: 17),
                        label: const Text('Refresh'),
                      ),
                    ],
                  ),
                  ...appState.challengeSuggestions.take(4).map(
                    (sug) => _CardShell(
                      accent: sug.color,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Expanded(
                                child: Text(
                                  sug.title,
                                  style: const TextStyle(
                                      fontSize: 15,
                                      fontWeight: FontWeight.w700),
                                ),
                              ),
                              StatusBadge(
                                  status: BadgeStatus.info,
                                  label: sug.category),
                            ],
                          ),
                          const SizedBox(height: 6),
                          Text(
                            sug.summary,
                            style: const TextStyle(
                              fontSize: 13,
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
                          const SizedBox(height: 6),
                          Text(
                            'Stake: ${sug.rewardOrStake}',
                            style: const TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w600,
                              color: AppTheme.primary,
                            ),
                          ),
                          const SizedBox(height: 10),
                          Row(
                            children: [
                              OutlinedButton.icon(
                                onPressed: () =>
                                    appState.flipChallengeSuggestion(sug.id),
                                icon: const Icon(Icons.autorenew, size: 16),
                                label: const Text('Flip'),
                              ),
                              const SizedBox(width: 8),
                              Expanded(
                                child: ElevatedButton(
                                  onPressed: () => _openChallengeDialog(
                                    context,
                                    appState,
                                    prefillTitle: sug.title,
                                    prefillDesc: sug.details,
                                    prefillStake: sug.rewardOrStake,
                                  ),
                                  style: ElevatedButton.styleFrom(
                                    backgroundColor: AppTheme.secondary,
                                    foregroundColor: Colors.white,
                                  ),
                                  child: const Text('Schedule Challenge'),
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ),
                ] else if (appState.plansSubTab == PlansSubTab.goals) ...[
                  ElevatedButton.icon(
                    onPressed: () => _openCreateGoalDialog(context, appState),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppTheme.success,
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(vertical: 12),
                      shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(14)),
                    ),
                    icon: const Icon(Icons.emoji_events),
                    label: const Text('Add Shared or Surprise Life Goal',
                        style: TextStyle(fontWeight: FontWeight.w700)),
                  ),
                  const SizedBox(height: 12),
                  ...appState.lifeGoals.map(
                    (goal) {
                      final isCreator = goal.createdBy == appState.activeRole;
                      final isHiddenSurprise =
                          goal.visibility == GoalVisibility.surprise &&
                              !isCreator &&
                              goal.status != LifeGoalStatus.achieved;
                      return _CardShell(
                        accent: goal.color,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Expanded(
                                  child: Text(
                                    isHiddenSurprise
                                        ? '🎁 Secret Surprise Goal from ${goal.createdBy == PartnerRole.male ? 'Arjun' : 'Priya'}'
                                        : goal.title,
                                    style: const TextStyle(
                                        fontSize: 15,
                                        fontWeight: FontWeight.w700),
                                  ),
                                ),
                                StatusBadge(
                                  status: goal.visibility ==
                                          GoalVisibility.surprise
                                      ? BadgeStatus.completed
                                      : BadgeStatus.active,
                                  label: goal.visibility ==
                                          GoalVisibility.surprise
                                      ? 'Surprise'
                                      : 'Open',
                                ),
                              ],
                            ),
                            const SizedBox(height: 4),
                            Text(
                              '${goal.category} · Target: ${goal.targetDate}',
                              style: const TextStyle(
                                  fontSize: 12,
                                  fontWeight: FontWeight.w600,
                                  color: AppTheme.success),
                            ),
                            const SizedBox(height: 6),
                            Text(
                              isHiddenSurprise
                                  ? 'This surprise life goal is locked until the creator opens it or reveals proof!'
                                  : goal.description,
                              style: const TextStyle(
                                  fontSize: 13,
                                  color: AppTheme.textSecondary),
                            ),
                            const SizedBox(height: 10),
                            Wrap(
                              spacing: 8,
                              runSpacing: 6,
                              children: [
                                if (isCreator)
                                  OutlinedButton.icon(
                                    onPressed: () =>
                                        appState.toggleLifeGoalVisibility(
                                            goal.id),
                                    icon: Icon(
                                      goal.visibility == GoalVisibility.surprise
                                          ? Icons.public
                                          : Icons.card_giftcard,
                                      size: 15,
                                    ),
                                    label: Text(
                                      goal.visibility == GoalVisibility.surprise
                                          ? 'Make Open'
                                          : 'Keep Surprise',
                                    ),
                                  ),
                                if (!isHiddenSurprise) ...[
                                  OutlinedButton.icon(
                                    onPressed: () => _openProofCheck(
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
                                    icon: const Icon(Icons.verified_user,
                                        size: 15),
                                    label: const Text('Check Proof'),
                                  ),
                                  ElevatedButton.icon(
                                    onPressed: () => _openProofUpload(
                                      context,
                                      appState,
                                      type: LinkedActivityType.goal,
                                      id: goal.id,
                                      title: goal.title,
                                      typeLabel: 'Life Goal',
                                    ),
                                    style: ElevatedButton.styleFrom(
                                      backgroundColor: AppTheme.success,
                                      foregroundColor: Colors.white,
                                    ),
                                    icon:
                                        const Icon(Icons.camera_alt, size: 15),
                                    label: const Text('Submit Proof'),
                                  ),
                                ],
                              ],
                            ),
                          ],
                        ),
                      );
                    },
                  ),
                ] else ...[
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text('Curated Couple Ideas',
                          style: TextStyle(
                              fontSize: 15, fontWeight: FontWeight.w700)),
                      TextButton.icon(
                        onPressed: appState.shuffleSuggestions,
                        icon: const Icon(Icons.refresh, size: 17),
                        label: const Text('Refresh'),
                      ),
                    ],
                  ),
                  ...appState.suggestions.take(4).map(
                    (sug) => _CardShell(
                      accent: sug.color,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            sug.title,
                            style: const TextStyle(
                                fontSize: 15, fontWeight: FontWeight.w700),
                          ),
                          const SizedBox(height: 6),
                          Text(
                            sug.description,
                            style: const TextStyle(
                                fontSize: 13,
                                color: AppTheme.textSecondary),
                          ),
                          const SizedBox(height: 10),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              OutlinedButton.icon(
                                onPressed: () =>
                                    appState.flipSuggestion(sug.id),
                                icon: const Icon(Icons.autorenew, size: 16),
                                label: const Text('Flip'),
                              ),
                              InkWell(
                                onTap: () => _openSuggestionScheduleDialog(
                                    context, appState, sug),
                                borderRadius: BorderRadius.circular(12),
                                child: Container(
                                  width: 40,
                                  height: 40,
                                  decoration: BoxDecoration(
                                    color: AppTheme.primary.withOpacity(0.10),
                                    borderRadius: BorderRadius.circular(12),
                                  ),
                                  child: const Icon(
                                    Icons.add,
                                    color: AppTheme.primary,
                                    size: 22,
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
        ],
      ),
    );
  }
}

class _SubTabButton extends StatelessWidget {
  final String label;
  final bool active;
  final VoidCallback onTap;

  const _SubTabButton({
    required this.label,
    required this.active,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(right: 6),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(20),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 7),
          decoration: BoxDecoration(
            color: active ? AppTheme.primary : const Color(0xFFF3F4F6),
            borderRadius: BorderRadius.circular(20),
          ),
          child: Text(
            label,
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w700,
              color: active ? Colors.white : AppTheme.textSecondary,
            ),
          ),
        ),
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
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border(left: BorderSide(color: accent, width: 3)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.04),
            blurRadius: 10,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: child,
    );
  }
}
