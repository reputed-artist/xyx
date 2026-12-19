import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../l10n/app_localizations.dart';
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
  String _formatDate(DateTime d) {
    return '${d.year}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';
  }

  String _formatTime(TimeOfDay t) {
    return '${t.hour.toString().padLeft(2, '0')}:${t.minute.toString().padLeft(2, '0')}';
  }

  InputDecoration _modalInputDecoration(String hint) {
    return InputDecoration(
      hintText: hint,
      hintStyle: const TextStyle(fontSize: 13.5, color: AppTheme.textMuted),
      filled: true,
      fillColor: Colors.white,
      contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: const BorderSide(color: Color(0xFFE0E0E0)),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: const BorderSide(color: Color(0xFFE0E0E0)),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: const BorderSide(color: AppTheme.primary),
      ),
    );
  }

  Widget _modalCloseButton(BuildContext ctx) {
    return Material(
      color: const Color(0xFFF5F5F5),
      shape: const CircleBorder(),
      child: InkWell(
        onTap: () => Navigator.of(ctx).pop(),
        customBorder: const CircleBorder(),
        child: const SizedBox(
          width: 32,
          height: 32,
          child: Icon(Icons.close, color: AppTheme.textSecondary, size: 17),
        ),
      ),
    );
  }

  Widget _dateTimeBox({
    required IconData icon,
    required String value,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 11),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: const Color(0xFFE0E0E0)),
        ),
        child: Row(
          children: [
            Icon(icon, size: 15, color: AppTheme.textSecondary),
            const SizedBox(width: 8),
            Expanded(
              child: Text(
                value,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w500,
                  color: AppTheme.textPrimary,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _openSuggestionScheduleDialog(
    BuildContext context,
    AppState appState,
    PlanItem sug,
  ) async {
    DateTime selectedDate = DateTime.now();
    TimeOfDay selectedTime = const TimeOfDay(hour: 19, minute: 0);
    final noteCtrl = TextEditingController();

    await showDialog(
      context: context,
      barrierColor: Colors.black.withOpacity(0.45),
      builder: (_) => StatefulBuilder(
        builder: (ctx, setLocal) {
          final l10n = ctx.l10n;
          return Dialog(
          backgroundColor: Colors.white,
          elevation: 0,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
          insetPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 24),
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 440),
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(22),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _TintedIconBox(
                        icon: _planIcon(sug.iconName),
                        color: sug.color,
                        size: 40,
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              sug.title,
                              style: const TextStyle(
                                fontSize: 17,
                                fontWeight: FontWeight.w700,
                                color: AppTheme.textPrimary,
                              ),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              'Pick day & time to request ${appState.activeRole == PartnerRole.male ? 'Priya (Female)' : 'Arjun (Male)'}',
                              style: const TextStyle(
                                fontSize: 12,
                                color: AppTheme.textSecondary,
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 8),
                      _modalCloseButton(ctx),
                    ],
                  ),
                  const SizedBox(height: 16),
                  Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              l10n.day,
                              style: const TextStyle(
                                fontSize: 11,
                                fontWeight: FontWeight.w600,
                                color: AppTheme.textSecondary,
                              ),
                            ),
                            const SizedBox(height: 5),
                            _dateTimeBox(
                              icon: Icons.calendar_today_outlined,
                              value: _formatDate(selectedDate),
                              onTap: () async {
                                final picked = await showDatePicker(
                                  context: ctx,
                                  initialDate: selectedDate,
                                  firstDate: DateTime.now()
                                      .subtract(const Duration(days: 1)),
                                  lastDate: DateTime.now()
                                      .add(const Duration(days: 365)),
                                );
                                if (picked != null) {
                                  setLocal(() => selectedDate = picked);
                                }
                              },
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              l10n.time,
                              style: const TextStyle(
                                fontSize: 11,
                                fontWeight: FontWeight.w600,
                                color: AppTheme.textSecondary,
                              ),
                            ),
                            const SizedBox(height: 5),
                            _dateTimeBox(
                              icon: Icons.access_time_rounded,
                              value: _formatTime(selectedTime),
                              onTap: () async {
                                final picked = await showTimePicker(
                                  context: ctx,
                                  initialTime: selectedTime,
                                );
                                if (picked != null) {
                                  setLocal(() => selectedTime = picked);
                                }
                              },
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: noteCtrl,
                    maxLines: 2,
                    style: const TextStyle(fontSize: 13.5),
                    decoration: _modalInputDecoration(sug.description),
                  ),
                  const SizedBox(height: 16),
                  Material(
                    color: AppTheme.primary,
                    borderRadius: BorderRadius.circular(14),
                    child: InkWell(
                      onTap: () {
                        appState.requestPlanSchedule(
                          title: sug.title,
                          time:
                              '${_formatDate(selectedDate)} • ${_formatTime(selectedTime)}',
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
                      borderRadius: BorderRadius.circular(14),
                      child: Padding(
                        padding: const EdgeInsets.symmetric(vertical: 14),
                        child: Center(
                          child: Text(
                            l10n.requestButton,
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 14.5,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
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
    showDialog(
      context: context,
      barrierColor: Colors.black.withOpacity(0.45),
      builder: (_) => Dialog(
        backgroundColor: Colors.transparent,
        elevation: 0,
        insetPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 24),
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 460),
          child: SubmitProofSheet(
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
        ),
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

  Future<void> _openDeclineDialog(
    BuildContext context, {
    required String title,
    required ValueChanged<String> onConfirm,
  }) async {
    final ctrl = TextEditingController();
    await showDialog(
      context: context,
      barrierColor: Colors.black.withOpacity(0.45),
      builder: (ctx) {
        final l10n = ctx.l10n;
        return Dialog(
          backgroundColor: Colors.white,
          elevation: 0,
          shape:
              RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
          insetPadding:
              const EdgeInsets.symmetric(horizontal: 16, vertical: 24),
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 400),
            child: Padding(
              padding: const EdgeInsets.all(22),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        title,
                        style: const TextStyle(
                          fontSize: 17,
                          fontWeight: FontWeight.w700,
                          color: AppTheme.textPrimary,
                        ),
                      ),
                      _modalCloseButton(ctx),
                    ],
                  ),
                  const SizedBox(height: 14),
                  TextField(
                    controller: ctrl,
                    maxLines: 2,
                    style: const TextStyle(fontSize: 13.5),
                    decoration: _modalInputDecoration(
                        'Share reason (e.g. Busy at work, let us do Sunday)'),
                  ),
                  const SizedBox(height: 16),
                  Row(
                    children: [
                      Expanded(
                        child: Material(
                          color: const Color(0xFFF5F5F5),
                          borderRadius: BorderRadius.circular(12),
                          child: InkWell(
                            onTap: () => Navigator.of(ctx).pop(),
                            borderRadius: BorderRadius.circular(12),
                            child: Padding(
                              padding:
                                  const EdgeInsets.symmetric(vertical: 12),
                              child: Center(
                                child: Text(
                                  l10n.cancel,
                                  style: const TextStyle(
                                    fontSize: 13.5,
                                    fontWeight: FontWeight.w600,
                                    color: AppTheme.textSecondary,
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Material(
                          color: AppTheme.danger,
                          borderRadius: BorderRadius.circular(12),
                          child: InkWell(
                            onTap: () {
                              onConfirm(ctrl.text);
                              Navigator.of(ctx).pop();
                            },
                            borderRadius: BorderRadius.circular(12),
                            child: Padding(
                              padding:
                                  const EdgeInsets.symmetric(vertical: 12),
                              child: Center(
                                child: Text(
                                  l10n.decline,
                                  style: const TextStyle(
                                    fontSize: 13.5,
                                    fontWeight: FontWeight.w600,
                                    color: Colors.white,
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
    ctrl.dispose();
  }

  Future<void> _openPlanActionSheet(
    BuildContext context,
    AppState appState,
    PlanItem plan,
  ) async {
    DateTime newDate = DateTime.now();
    TimeOfDay newTime = const TimeOfDay(hour: 19, minute: 0);
    final reasonCtrl = TextEditingController(text: plan.reasonNote ?? '');
    bool showReschedule = false;
    bool showReason = false;

    await showDialog(
      context: context,
      barrierColor: Colors.black.withOpacity(0.45),
      builder: (_) => StatefulBuilder(
        builder: (ctx, setLocal) {
          final l10n = ctx.l10n;
          return Dialog(
          backgroundColor: Colors.white,
          elevation: 0,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(22)),
          insetPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 24),
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 420),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(22),
              child: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Padding(
                      padding: const EdgeInsets.fromLTRB(20, 14, 14, 14),
                      child: Row(
                        children: [
                          const SizedBox(width: 32),
                          Expanded(
                            child: Column(
                              children: [
                                Text(
                                  plan.title,
                                  textAlign: TextAlign.center,
                                  style: const TextStyle(
                                    fontSize: 17,
                                    fontWeight: FontWeight.w700,
                                    color: AppTheme.textPrimary,
                                  ),
                                ),
                                const SizedBox(height: 2),
                                Text(
                                  plan.time,
                                  textAlign: TextAlign.center,
                                  style: const TextStyle(
                                    fontSize: 12.5,
                                    color: AppTheme.textMuted,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          _modalCloseButton(ctx),
                        ],
                      ),
                    ),
                    const Divider(height: 1, color: Color(0xFFF0F0F0)),
                    _ActionSheetRow(
                      icon: Icons.camera_alt_outlined,
                      color: AppTheme.primary,
                      title: l10n.markDoneUploadProof,
                      subtitle: 'Post proof moment for partner check',
                      onTap: () {
                        Navigator.of(ctx).pop();
                        _openProofUpload(
                          context,
                          appState,
                          type: LinkedActivityType.plan,
                          id: plan.id,
                          title: plan.title,
                          typeLabel: 'Plan',
                        );
                      },
                    ),
                    const Divider(height: 1, color: Color(0xFFF5F5F5)),
                    _ActionSheetRow(
                      icon: Icons.check_circle_outline_rounded,
                      color: AppTheme.success,
                      title: l10n.markAsDone,
                      subtitle: 'Complete this activity',
                      onTap: () {
                        appState.markPlanDone(plan.id);
                        Navigator.of(ctx).pop();
                      },
                    ),
                    const Divider(height: 1, color: Color(0xFFF5F5F5)),
                    _ActionSheetRow(
                      icon: Icons.access_time_rounded,
                      color: AppTheme.info,
                      title: l10n.reschedule,
                      subtitle: 'Pick a new date & time',
                      onTap: () => setLocal(() {
                        showReschedule = !showReschedule;
                        showReason = false;
                      }),
                    ),
                    if (showReschedule)
                      Container(
                        color: const Color(0xFFFAFAFA),
                        padding: const EdgeInsets.fromLTRB(18, 12, 18, 14),
                        child: Column(
                          children: [
                            Row(
                              children: [
                                Expanded(
                                  child: _dateTimeBox(
                                    icon: Icons.calendar_today_outlined,
                                    value: _formatDate(newDate),
                                    onTap: () async {
                                      final picked = await showDatePicker(
                                        context: ctx,
                                        initialDate: newDate,
                                        firstDate: DateTime.now()
                                            .subtract(const Duration(days: 1)),
                                        lastDate: DateTime.now()
                                            .add(const Duration(days: 365)),
                                      );
                                      if (picked != null) {
                                        setLocal(() => newDate = picked);
                                      }
                                    },
                                  ),
                                ),
                                const SizedBox(width: 8),
                                Expanded(
                                  child: _dateTimeBox(
                                    icon: Icons.access_time_rounded,
                                    value: _formatTime(newTime),
                                    onTap: () async {
                                      final picked = await showTimePicker(
                                        context: ctx,
                                        initialTime: newTime,
                                      );
                                      if (picked != null) {
                                        setLocal(() => newTime = picked);
                                      }
                                    },
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 10),
                            Material(
                              color: AppTheme.primary,
                              borderRadius: BorderRadius.circular(12),
                              child: InkWell(
                                onTap: () {
                                  appState.reschedulePlan(plan.id,
                                      '${_formatDate(newDate)} • ${_formatTime(newTime)}');
                                  Navigator.of(ctx).pop();
                                },
                                borderRadius: BorderRadius.circular(12),
                                child: Padding(
                                  padding:
                                      const EdgeInsets.symmetric(vertical: 10),
                                  child: Center(
                                    child: Text(
                                      l10n.saveNewTime,
                                      style: const TextStyle(
                                        color: Colors.white,
                                        fontSize: 13,
                                        fontWeight: FontWeight.w600,
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    const Divider(height: 1, color: Color(0xFFF5F5F5)),
                    _ActionSheetRow(
                      icon: Icons.chat_bubble_outline_rounded,
                      color: const Color(0xFFE67E22),
                      title: l10n.giveReason,
                      subtitle: 'Tell your partner why',
                      onTap: () => setLocal(() {
                        showReason = !showReason;
                        showReschedule = false;
                      }),
                    ),
                    if (showReason)
                      Container(
                        color: const Color(0xFFFFF5F6),
                        padding: const EdgeInsets.fromLTRB(18, 10, 18, 14),
                        child: Row(
                          children: [
                            Expanded(
                              child: TextField(
                                controller: reasonCtrl,
                                style: const TextStyle(fontSize: 13),
                                decoration:
                                    _modalInputDecoration('Type your reason...'),
                              ),
                            ),
                            const SizedBox(width: 8),
                            Material(
                              color: AppTheme.primary,
                              borderRadius: BorderRadius.circular(12),
                              child: InkWell(
                                onTap: () {
                                  if (reasonCtrl.text.trim().isEmpty) return;
                                  appState.givePlanReason(
                                      plan.id, reasonCtrl.text.trim());
                                  Navigator.of(ctx).pop();
                                },
                                borderRadius: BorderRadius.circular(12),
                                child: const Padding(
                                  padding: EdgeInsets.all(12),
                                  child: Icon(Icons.send_rounded,
                                      size: 18, color: Colors.white),
                                ),
                              ),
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
      },
      ),
    );
    reasonCtrl.dispose();
  }

  Future<void> _openNewPlanRequestDialog(
      BuildContext context, AppState appState) async {
    final titleCtrl = TextEditingController();
    final descCtrl = TextEditingController();
    DateTime pickedDate = DateTime.now().add(const Duration(days: 1));
    TimeOfDay pickedTime = const TimeOfDay(hour: 19, minute: 0);
    bool isDirect = false;

    await showDialog(
      context: context,
      barrierColor: Colors.black.withOpacity(0.45),
      builder: (_) => StatefulBuilder(
        builder: (ctx, setLocal) => Dialog(
          backgroundColor: Colors.white,
          elevation: 0,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
          insetPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 24),
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 440),
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(22),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        isDirect ? 'Create a plan' : 'Request a plan schedule',
                        style: const TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.w700,
                          color: AppTheme.textPrimary,
                        ),
                      ),
                      _modalCloseButton(ctx),
                    ],
                  ),
                  const SizedBox(height: 14),
                  Container(
                    padding: const EdgeInsets.all(4),
                    decoration: BoxDecoration(
                      color: const Color(0xFFF5F5F5),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Row(
                      children: [
                        Expanded(
                          child: InkWell(
                            onTap: () => setLocal(() => isDirect = false),
                            borderRadius: BorderRadius.circular(9),
                            child: Container(
                              padding: const EdgeInsets.symmetric(vertical: 9),
                              decoration: BoxDecoration(
                                color: !isDirect
                                    ? AppTheme.primary
                                    : Colors.transparent,
                                borderRadius: BorderRadius.circular(9),
                              ),
                              alignment: Alignment.center,
                              child: Text(
                                'Request Partner',
                                style: TextStyle(
                                  fontSize: 12,
                                  fontWeight: FontWeight.w600,
                                  color: !isDirect
                                      ? Colors.white
                                      : AppTheme.textSecondary,
                                ),
                              ),
                            ),
                          ),
                        ),
                        Expanded(
                          child: InkWell(
                            onTap: () => setLocal(() => isDirect = true),
                            borderRadius: BorderRadius.circular(9),
                            child: Container(
                              padding: const EdgeInsets.symmetric(vertical: 9),
                              decoration: BoxDecoration(
                                color: isDirect
                                    ? AppTheme.primary
                                    : Colors.transparent,
                                borderRadius: BorderRadius.circular(9),
                              ),
                              alignment: Alignment.center,
                              child: Text(
                                'Schedule Directly',
                                style: TextStyle(
                                  fontSize: 12,
                                  fontWeight: FontWeight.w600,
                                  color: isDirect
                                      ? Colors.white
                                      : AppTheme.textSecondary,
                                ),
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 14),
                  TextField(
                    controller: titleCtrl,
                    style: const TextStyle(fontSize: 14),
                    decoration: _modalInputDecoration(
                        'Plan title (e.g. Picnic at the lake)'),
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: descCtrl,
                    maxLines: 3,
                    style: const TextStyle(fontSize: 13.5),
                    decoration: _modalInputDecoration(
                        'Add details or an idea for the activity'),
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      Expanded(
                        child: _dateTimeBox(
                          icon: Icons.calendar_today_outlined,
                          value: _formatDate(pickedDate),
                          onTap: () async {
                            final picked = await showDatePicker(
                              context: ctx,
                              initialDate: pickedDate,
                              firstDate: DateTime.now()
                                  .subtract(const Duration(days: 1)),
                              lastDate:
                                  DateTime.now().add(const Duration(days: 365)),
                            );
                            if (picked != null) {
                              setLocal(() => pickedDate = picked);
                            }
                          },
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: _dateTimeBox(
                          icon: Icons.access_time_rounded,
                          value: _formatTime(pickedTime),
                          onTap: () async {
                            final picked = await showTimePicker(
                              context: ctx,
                              initialTime: pickedTime,
                            );
                            if (picked != null) {
                              setLocal(() => pickedTime = picked);
                            }
                          },
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  Material(
                    color: AppTheme.primary,
                    borderRadius: BorderRadius.circular(14),
                    child: InkWell(
                      onTap: () {
                        if (titleCtrl.text.trim().isEmpty) return;
                        final timeLabel =
                            '${_formatDate(pickedDate)} • ${_formatTime(pickedTime)}';
                        if (isDirect) {
                          appState.addPlan(
                            PlanItem(
                              id: 'plan-${DateTime.now().millisecondsSinceEpoch}',
                              title: titleCtrl.text.trim(),
                              time: timeLabel,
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
                            time: timeLabel,
                            description: descCtrl.text.trim(),
                          );
                        }
                        Navigator.of(ctx).pop();
                      },
                      borderRadius: BorderRadius.circular(14),
                      child: Padding(
                        padding: const EdgeInsets.symmetric(vertical: 14),
                        child: Center(
                          child: Text(
                            isDirect ? 'Create plan' : 'Send Plan Request',
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 14.5,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
    titleCtrl.dispose();
    descCtrl.dispose();
  }

  Future<void> _openChallengeDialog(
    BuildContext context,
    AppState appState, {
    String prefillTitle = '',
    String prefillDesc = '',
    String prefillStake = '',
  }) async {
    final titleCtrl = TextEditingController(text: prefillTitle);
    final descCtrl = TextEditingController(text: prefillDesc);
    final stakeCtrl = TextEditingController(text: prefillStake);
    DateTime pickedDate = DateTime.now().add(const Duration(days: 2));
    TimeOfDay pickedTime = const TimeOfDay(hour: 18, minute: 0);

    await showDialog(
      context: context,
      barrierColor: Colors.black.withOpacity(0.45),
      builder: (_) => StatefulBuilder(
        builder: (ctx, setLocal) => Dialog(
          backgroundColor: Colors.white,
          elevation: 0,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
          insetPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 24),
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 440),
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(22),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text(
                        'Send & Schedule Challenge',
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.w700,
                          color: AppTheme.textPrimary,
                        ),
                      ),
                      _modalCloseButton(ctx),
                    ],
                  ),
                  const SizedBox(height: 16),
                  TextField(
                    controller: titleCtrl,
                    style: const TextStyle(fontSize: 14),
                    decoration: _modalInputDecoration(
                        'Challenge title (e.g. Cook blindfolded pasta)'),
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: descCtrl,
                    maxLines: 2,
                    style: const TextStyle(fontSize: 13.5),
                    decoration: _modalInputDecoration(
                        'Rules or details of the challenge'),
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: stakeCtrl,
                    style: const TextStyle(fontSize: 13),
                    decoration: _modalInputDecoration(
                        'Reward / Stake (e.g. Winner chooses next date)'),
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      Expanded(
                        child: _dateTimeBox(
                          icon: Icons.calendar_today_outlined,
                          value: _formatDate(pickedDate),
                          onTap: () async {
                            final picked = await showDatePicker(
                              context: ctx,
                              initialDate: pickedDate,
                              firstDate: DateTime.now()
                                  .subtract(const Duration(days: 1)),
                              lastDate:
                                  DateTime.now().add(const Duration(days: 365)),
                            );
                            if (picked != null) {
                              setLocal(() => pickedDate = picked);
                            }
                          },
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: _dateTimeBox(
                          icon: Icons.access_time_rounded,
                          value: _formatTime(pickedTime),
                          onTap: () async {
                            final picked = await showTimePicker(
                              context: ctx,
                              initialTime: pickedTime,
                            );
                            if (picked != null) {
                              setLocal(() => pickedTime = picked);
                            }
                          },
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  Material(
                    color: AppTheme.secondary,
                    borderRadius: BorderRadius.circular(14),
                    child: InkWell(
                      onTap: () {
                        if (titleCtrl.text.trim().isEmpty) return;
                        appState.createChallenge(
                          title: titleCtrl.text.trim(),
                          description: descCtrl.text.trim().isEmpty
                              ? 'Complete together and post proof!'
                              : descCtrl.text.trim(),
                          scheduledTime:
                              '${_formatDate(pickedDate)} • ${_formatTime(pickedTime)}',
                          rewardOrStake: stakeCtrl.text.trim().isEmpty
                              ? 'Winner picks the next weekend date'
                              : stakeCtrl.text.trim(),
                        );
                        Navigator.of(ctx).pop();
                      },
                      borderRadius: BorderRadius.circular(14),
                      child: const Padding(
                        padding: EdgeInsets.symmetric(vertical: 14),
                        child: Center(
                          child: Text(
                            'Send Challenge Request',
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 14.5,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
    titleCtrl.dispose();
    descCtrl.dispose();
    stakeCtrl.dispose();
  }

  Future<void> _openCreateGoalDialog(
      BuildContext context, AppState appState) async {
    final titleCtrl = TextEditingController();
    final targetCtrl = TextEditingController();
    final descCtrl = TextEditingController();
    String category = 'Travel';
    GoalVisibility visibility = GoalVisibility.open;

    await showDialog(
      context: context,
      barrierColor: Colors.black.withOpacity(0.45),
      builder: (_) => StatefulBuilder(
        builder: (ctx, setLocal) {
          final isSurprise = visibility == GoalVisibility.surprise;
          return Dialog(
            backgroundColor: Colors.white,
            elevation: 0,
            shape:
                RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
            insetPadding:
                const EdgeInsets.symmetric(horizontal: 16, vertical: 24),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 440),
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(22),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text(
                          'Add Shared Life Goal',
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.w700,
                            color: AppTheme.textPrimary,
                          ),
                        ),
                        _modalCloseButton(ctx),
                      ],
                    ),
                    const SizedBox(height: 14),
                    Container(
                      padding: const EdgeInsets.all(4),
                      decoration: BoxDecoration(
                        color: const Color(0xFFF5F5F5),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Row(
                        children: [
                          Expanded(
                            child: InkWell(
                              onTap: () => setLocal(
                                  () => visibility = GoalVisibility.open),
                              borderRadius: BorderRadius.circular(9),
                              child: Container(
                                padding:
                                    const EdgeInsets.symmetric(vertical: 9),
                                decoration: BoxDecoration(
                                  color: !isSurprise
                                      ? AppTheme.success
                                      : Colors.transparent,
                                  borderRadius: BorderRadius.circular(9),
                                ),
                                child: Row(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    Icon(
                                      Icons.public_rounded,
                                      size: 14,
                                      color: !isSurprise
                                          ? Colors.white
                                          : AppTheme.textSecondary,
                                    ),
                                    const SizedBox(width: 6),
                                    Text(
                                      'Open (Both See)',
                                      style: TextStyle(
                                        fontSize: 12,
                                        fontWeight: FontWeight.w600,
                                        color: !isSurprise
                                            ? Colors.white
                                            : AppTheme.textSecondary,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ),
                          Expanded(
                            child: InkWell(
                              onTap: () => setLocal(
                                  () => visibility = GoalVisibility.surprise),
                              borderRadius: BorderRadius.circular(9),
                              child: Container(
                                padding:
                                    const EdgeInsets.symmetric(vertical: 9),
                                decoration: BoxDecoration(
                                  color: isSurprise
                                      ? AppTheme.secondary
                                      : Colors.transparent,
                                  borderRadius: BorderRadius.circular(9),
                                ),
                                child: Row(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    Icon(
                                      Icons.card_giftcard_rounded,
                                      size: 14,
                                      color: isSurprise
                                          ? Colors.white
                                          : AppTheme.textSecondary,
                                    ),
                                    const SizedBox(width: 6),
                                    Text(
                                      'Keep Surprise',
                                      style: TextStyle(
                                        fontSize: 12,
                                        fontWeight: FontWeight.w600,
                                        color: isSurprise
                                            ? Colors.white
                                            : AppTheme.textSecondary,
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
                    const SizedBox(height: 14),
                    TextField(
                      controller: titleCtrl,
                      style: const TextStyle(fontSize: 14),
                      decoration: _modalInputDecoration(
                          'Goal title (e.g. Run a half-marathon together)'),
                    ),
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        Expanded(
                          child: DropdownButtonFormField<String>(
                            value: category,
                            isExpanded: true,
                            icon: const Icon(Icons.keyboard_arrow_down_rounded,
                                size: 18, color: AppTheme.textPrimary),
                            style: const TextStyle(
                              fontSize: 13,
                              color: AppTheme.textPrimary,
                            ),
                            decoration: InputDecoration(
                              filled: true,
                              fillColor: Colors.white,
                              contentPadding: const EdgeInsets.symmetric(
                                  horizontal: 12, vertical: 11),
                              border: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(12),
                                borderSide:
                                    const BorderSide(color: Color(0xFFE0E0E0)),
                              ),
                              enabledBorder: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(12),
                                borderSide:
                                    const BorderSide(color: Color(0xFFE0E0E0)),
                              ),
                            ),
                            items: const [
                              DropdownMenuItem(
                                  value: 'Travel', child: Text('Travel')),
                              DropdownMenuItem(
                                  value: 'Milestone', child: Text('Milestone')),
                              DropdownMenuItem(
                                  value: 'Adventure', child: Text('Adventure')),
                              DropdownMenuItem(
                                  value: 'Finance', child: Text('Finance')),
                              DropdownMenuItem(
                                  value: 'Habit', child: Text('Habit')),
                            ],
                            onChanged: (v) {
                              if (v != null) setLocal(() => category = v);
                            },
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: TextField(
                            controller: targetCtrl,
                            style: const TextStyle(fontSize: 13),
                            decoration: _modalInputDecoration(
                                'Target (e.g. Fall 2027)'),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    TextField(
                      controller: descCtrl,
                      maxLines: 3,
                      style: const TextStyle(fontSize: 13.5),
                      decoration: _modalInputDecoration(
                          'Describe how you will achieve this goal together'),
                    ),
                    const SizedBox(height: 16),
                    Material(
                      color: isSurprise ? AppTheme.secondary : AppTheme.success,
                      borderRadius: BorderRadius.circular(14),
                      child: InkWell(
                        onTap: () {
                          if (titleCtrl.text.trim().isEmpty) return;
                          appState.createLifeGoal(
                            title: titleCtrl.text.trim(),
                            category: category,
                            targetDate: targetCtrl.text.trim().isEmpty
                                ? '2026 Goal'
                                : targetCtrl.text.trim(),
                            description: descCtrl.text.trim().isEmpty
                                ? 'Achieve this milestone together and save proof!'
                                : descCtrl.text.trim(),
                            visibility: visibility,
                          );
                          Navigator.of(ctx).pop();
                        },
                        borderRadius: BorderRadius.circular(14),
                        child: Padding(
                          padding: const EdgeInsets.symmetric(vertical: 14),
                          child: Center(
                            child: Text(
                              isSurprise
                                  ? 'Save as Surprise Goal'
                                  : 'Add Open Life Goal',
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 14.5,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );
    titleCtrl.dispose();
    targetCtrl.dispose();
    descCtrl.dispose();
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
    final l10n = context.l10n;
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
        ? l10n.challenges
        : appState.plansSubTab == PlansSubTab.goals
            ? l10n.lifeGoals
            : l10n.todaysPlans;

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
                            label: l10n.scheduled,
                            active:
                                appState.plansSubTab == PlansSubTab.scheduled,
                            onTap: () =>
                                appState.setPlansSubTab(PlansSubTab.scheduled),
                          ),
                          _SubTabButton(
                            label: l10n.requests,
                            badgeCount: pendingReqCount,
                            active:
                                appState.plansSubTab == PlansSubTab.requests,
                            onTap: () =>
                                appState.setPlansSubTab(PlansSubTab.requests),
                          ),
                          _SubTabButton(
                            label: l10n.challenges,
                            active:
                                appState.plansSubTab == PlansSubTab.challenges,
                            onTap: () =>
                                appState.setPlansSubTab(PlansSubTab.challenges),
                          ),
                          _SubTabButton(
                            label: l10n.lifeGoals,
                            active: appState.plansSubTab == PlansSubTab.goals,
                            onTap: () =>
                                appState.setPlansSubTab(PlansSubTab.goals),
                          ),
                          _SubTabButton(
                            label: l10n.suggestions,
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
                                child: Padding(
                                  padding: const EdgeInsets.symmetric(
                                      horizontal: 10, vertical: 8),
                                  child: Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      const Icon(Icons.refresh_rounded,
                                          size: 14, color: AppTheme.primary),
                                      const SizedBox(width: 4),
                                      Text(
                                        l10n.refresh,
                                        style: const TextStyle(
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
                                                ? l10n.verifyProof
                                                : l10n.checkProof,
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
                                            label: l10n.submitProof,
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
                        Padding(
                          padding: const EdgeInsets.only(
                              top: 6, bottom: 8, left: 2),
                          child: Row(
                            children: [
                              const Icon(Icons.local_fire_department_rounded,
                                  size: 16, color: AppTheme.secondary),
                              const SizedBox(width: 6),
                              Text(
                                l10n.acceptedChallengesInSchedule,
                                style: const TextStyle(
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
                                                  ? l10n.verifyProof
                                                  : l10n.checkProof,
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
                                              label: l10n.submitProof,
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
                        title: l10n.requestPlanTitle,
                        subtitle: l10n.requestPlanSubtitle,
                        buttonLabel: '+ ${l10n.requestButton}',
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
                                        label: l10n.acceptPlan,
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
                                        label: l10n.rejectWithReason,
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
                        title: l10n.coupleChallenges,
                        subtitle: l10n.coupleChallengesSubtitle,
                        buttonLabel: '+ ${l10n.challengeButton}',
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
                                        label: l10n.rejectWithReason,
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
                                        label: l10n.submitProof,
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
                                        label: l10n.checkProof,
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
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  const Icon(Icons.refresh_rounded,
                                      size: 14, color: AppTheme.primary),
                                  const SizedBox(width: 5),
                                  Text(
                                    l10n.refresh,
                                    style: const TextStyle(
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
                                              label: l10n.checkProof,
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

class _ActionSheetRow extends StatelessWidget {
  final IconData icon;
  final Color color;
  final String title;
  final String subtitle;
  final VoidCallback onTap;

  const _ActionSheetRow({
    required this.icon,
    required this.color,
    required this.title,
    required this.subtitle,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 13),
        child: Row(
          children: [
            Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(
                color: color.withOpacity(0.12),
                borderRadius: BorderRadius.circular(10),
              ),
              child: Icon(icon, color: color, size: 20),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: const TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                      color: AppTheme.textPrimary,
                    ),
                  ),
                  Text(
                    subtitle,
                    style: const TextStyle(
                      fontSize: 12,
                      color: AppTheme.textMuted,
                    ),
                  ),
                ],
              ),
            ),
            const Icon(
              Icons.chevron_right_rounded,
              size: 18,
              color: AppTheme.textMuted,
            ),
          ],
        ),
      ),
    );
  }
}


