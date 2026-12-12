import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/app_models.dart';
import '../state/app_state.dart';
import '../theme/app_theme.dart';
import '../widgets/add_moment_sheet.dart';
import '../widgets/proof_check_dialog.dart';
import '../widgets/status_badge.dart';
import '../widgets/submit_proof_sheet.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen>
    with SingleTickerProviderStateMixin {
  late final AnimationController _pulseCtrl;
  String? _heartBanner;

  @override
  void initState() {
    super.initState();
    _pulseCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1100),
      lowerBound: 0.94,
      upperBound: 1.07,
    )..repeat(reverse: true);
  }

  @override
  void dispose() {
    _pulseCtrl.dispose();
    super.dispose();
  }

  void _openAddMoment(BuildContext context, AppState appState) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => AddMomentSheet(
        plans: appState.plans,
        challenges: appState.challenges,
        goals: appState.lifeGoals,
        activeRole: appState.activeRole,
        onShare: ({
          required text,
          imageBytes,
          linkedType,
          linkedId,
          linkedTitle,
          proofStatus,
          proofSubmittedBy,
          proofTimestamp,
          proofLocation,
        }) {
          appState.addMoment(
            text: text,
            imageBytes: imageBytes,
            linkedType: linkedType,
            linkedId: linkedId,
            linkedTitle: linkedTitle,
            proofStatus: proofStatus,
            proofSubmittedBy: proofSubmittedBy,
            proofTimestamp: proofTimestamp,
            proofLocation: proofLocation,
          );
        },
      ),
    );
  }

  void _sendHeart(AppState appState) {
    final count = appState.sendDailyHeart();
    setState(() {
      _heartBanner = '💕 Heart #$count sent to ${appState.connectedPartnerName} today!';
    });
    Future.delayed(const Duration(seconds: 3), () {
      if (mounted) {
        setState(() => _heartBanner = null);
      }
    });
  }

  String _formatAgo(DateTime dt) {
    final diff = DateTime.now().difference(dt);
    if (diff.inMinutes < 1) return 'Just now';
    if (diff.inMinutes < 60) return '${diff.inMinutes}m ago';
    if (diff.inHours < 24) return '${diff.inHours}h ago';
    return '${diff.inDays}d ago';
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

    return Scaffold(
      backgroundColor: AppTheme.background,
      body: Stack(
        children: [
          CustomScrollView(
            slivers: [
              SliverToBoxAdapter(
                child: Container(
                  padding: EdgeInsets.fromLTRB(
                    18,
                    MediaQuery.of(context).padding.top + 14,
                    18,
                    18,
                  ),
                  decoration: const BoxDecoration(
                    gradient: LinearGradient(
                      colors: [AppTheme.primary, AppTheme.primaryDark],
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    ),
                    borderRadius:
                        BorderRadius.vertical(bottom: Radius.circular(28)),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Row(
                        children: [
                          Icon(Icons.favorite, color: Colors.white, size: 22),
                          SizedBox(width: 8),
                          Text(
                            'CoupleMadness',
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 20,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                        ],
                      ),
                      Row(
                        children: [
                          InkWell(
                            onTap: () => _openAddMoment(context, appState),
                            borderRadius: BorderRadius.circular(20),
                            child: Container(
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 12, vertical: 6),
                              decoration: BoxDecoration(
                                color: Colors.white.withOpacity(0.22),
                                borderRadius: BorderRadius.circular(20),
                              ),
                              child: const Row(
                                children: [
                                  Icon(Icons.add, color: Colors.white, size: 16),
                                  SizedBox(width: 4),
                                  Text(
                                    'Moment',
                                    style: TextStyle(
                                      color: Colors.white,
                                      fontSize: 12,
                                      fontWeight: FontWeight.w700,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                          const SizedBox(width: 8),
                          InkWell(
                            onTap: () =>
                                appState.navigate(AppRoute.notifications),
                            borderRadius: BorderRadius.circular(20),
                            child: Stack(
                              clipBehavior: Clip.none,
                              children: [
                                Container(
                                  width: 38,
                                  height: 38,
                                  decoration: BoxDecoration(
                                    color: Colors.white.withOpacity(0.22),
                                    shape: BoxShape.circle,
                                  ),
                                  child: const Icon(
                                    Icons.notifications_none,
                                    color: Colors.white,
                                    size: 20,
                                  ),
                                ),
                                if (appState.unreadNotifCount > 0)
                                  Positioned(
                                    top: -2,
                                    right: -2,
                                    child: Container(
                                      padding: const EdgeInsets.all(4),
                                      decoration: const BoxDecoration(
                                        color: Color(0xFFFFD166),
                                        shape: BoxShape.circle,
                                      ),
                                      child: Text(
                                        '${appState.unreadNotifCount}',
                                        style: const TextStyle(
                                          color: AppTheme.textPrimary,
                                          fontSize: 10,
                                          fontWeight: FontWeight.w800,
                                        ),
                                      ),
                                    ),
                                  ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
              // Today's Plans Strip (includes Scheduled Plans & Accepted Challenges + shortcuts)
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(16, 16, 16, 4),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          const Text(
                            "Today's Plans",
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.w700,
                              color: AppTheme.textPrimary,
                            ),
                          ),
                          Row(
                            children: [
                              TextButton(
                                onPressed: () => appState.navigate(
                                  AppRoute.plans,
                                  plansTab: PlansSubTab.challenges,
                                ),
                                child: const Text(
                                  'Challenges',
                                  style: TextStyle(
                                    color: AppTheme.secondary,
                                    fontSize: 12,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                              ),
                              TextButton(
                                onPressed: () => appState.navigate(
                                  AppRoute.plans,
                                  plansTab: PlansSubTab.goals,
                                ),
                                child: const Text(
                                  'Goals',
                                  style: TextStyle(
                                    color: AppTheme.success,
                                    fontSize: 12,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                              ),
                              TextButton(
                                onPressed: () => appState.navigate(
                                  AppRoute.plans,
                                  plansTab: PlansSubTab.scheduled,
                                ),
                                child: const Text(
                                  'See all →',
                                  style: TextStyle(
                                    color: AppTheme.primary,
                                    fontSize: 12,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                      const SizedBox(height: 6),
                      SizedBox(
                        height: 108,
                        child: ListView(
                          scrollDirection: Axis.horizontal,
                          children: [
                            ...scheduledPlans.map(
                              (plan) => _StripCard(
                                title: plan.title,
                                subtitle: plan.time,
                                color: plan.color,
                                badgeStatus: plan.status,
                                badgeLabel: plan.statusLabel,
                                onTap: () => appState.navigate(
                                  AppRoute.plans,
                                  plansTab: PlansSubTab.scheduled,
                                ),
                              ),
                            ),
                            ...acceptedChallenges.map(
                              (ch) => _StripCard(
                                title: '🔥 ${ch.title}',
                                subtitle: ch.scheduledTime,
                                color: ch.color,
                                badgeStatus:
                                    ch.status == ChallengeStatus.completed
                                        ? BadgeStatus.completed
                                        : BadgeStatus.active,
                                badgeLabel:
                                    ch.status == ChallengeStatus.completed
                                        ? 'Verified'
                                        : 'Challenge',
                                onTap: () => appState.navigate(
                                  AppRoute.plans,
                                  plansTab: PlansSubTab.scheduled,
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
              const SliverToBoxAdapter(
                child: Padding(
                  padding: EdgeInsets.fromLTRB(16, 12, 16, 8),
                  child: Text(
                    'Timeline & Proof Moments',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w700,
                      color: AppTheme.textPrimary,
                    ),
                  ),
                ),
              ),
              SliverPadding(
                padding: const EdgeInsets.fromLTRB(16, 0, 16, 112),
                sliver: SliverList(
                  delegate: SliverChildBuilderDelegate(
                    (context, idx) {
                      final m = appState.moments[idx];
                      return _MomentCard(
                        moment: m,
                        timeLabel: _formatAgo(m.createdAt),
                        onToggleLike: () => appState.toggleMomentLike(m.id),
                        onReply: () => appState.navigate(AppRoute.chat),
                        onCheckProof: m.proofStatus != null
                            ? () {
                                showDialog(
                                  context: context,
                                  builder: (_) => ProofCheckDialog(
                                    title: m.linkedTitle ?? 'Shared Activity',
                                    scheduledOrTarget:
                                        m.proofTimestamp ?? 'Submitted proof',
                                    proofMoment: m,
                                    proofStatus:
                                        m.proofStatus ?? ProofStatus.none,
                                    onUploadProof: m.linkedType != null &&
                                            m.linkedId != null
                                        ? () {
                                            showModalBottomSheet(
                                              context: context,
                                              isScrollControlled: true,
                                              backgroundColor:
                                                  Colors.transparent,
                                              builder: (_) => SubmitProofSheet(
                                                activityTitle: m.linkedTitle ??
                                                    'Activity',
                                                activityTypeLabel:
                                                    m.linkedType!.name
                                                        .toUpperCase(),
                                                onSubmit: ({
                                                  required text,
                                                  imageBytes,
                                                  locationTag,
                                                }) {
                                                  appState.submitActivityProof(
                                                    linkedType: m.linkedType!,
                                                    linkedId: m.linkedId!,
                                                    text: text,
                                                    imageBytes: imageBytes,
                                                    locationTag: locationTag,
                                                  );
                                                },
                                              ),
                                            );
                                          }
                                        : null,
                                    onVerify: (id, approved, [reason]) {
                                      appState.verifyProofMoment(
                                          id, approved, reason);
                                    },
                                  ),
                                );
                              }
                            : null,
                      );
                    },
                    childCount: appState.moments.length,
                  ),
                ),
              ),
            ],
          ),
          if (_heartBanner != null)
            Positioned(
              left: 20,
              right: 20,
              bottom: 152,
              child: Material(
                elevation: 6,
                borderRadius: BorderRadius.circular(20),
                color: AppTheme.textPrimary,
                child: Padding(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                  child: Text(
                    _heartBanner!,
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ),
            ),
          Positioned(
            right: 20,
            bottom: 90,
            child: ScaleTransition(
              scale: _pulseCtrl,
              child: FloatingActionButton(
                heroTag: 'heart_fab',
                backgroundColor: AppTheme.primary,
                onPressed: () => _sendHeart(appState),
                child: const Icon(Icons.favorite, color: Colors.white),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _StripCard extends StatelessWidget {
  final String title;
  final String subtitle;
  final Color color;
  final BadgeStatus badgeStatus;
  final String badgeLabel;
  final VoidCallback onTap;

  const _StripCard({
    required this.title,
    required this.subtitle,
    required this.color,
    required this.badgeStatus,
    required this.badgeLabel,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(18),
      child: Container(
        width: 196,
        margin: const EdgeInsets.only(right: 10),
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(18),
          border: Border(left: BorderSide(color: color, width: 3)),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.04),
              blurRadius: 10,
              offset: const Offset(0, 3),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            StatusBadge(status: badgeStatus, label: badgeLabel),
            Text(
              title,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w700,
                color: AppTheme.textPrimary,
              ),
            ),
            Text(
              subtitle,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                fontSize: 11,
                color: AppTheme.textSecondary,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _MomentCard extends StatelessWidget {
  final MomentItem moment;
  final String timeLabel;
  final VoidCallback onToggleLike;
  final VoidCallback onReply;
  final VoidCallback? onCheckProof;

  const _MomentCard({
    required this.moment,
    required this.timeLabel,
    required this.onToggleLike,
    required this.onReply,
    this.onCheckProof,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 14),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(22),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              CircleAvatar(
                radius: 18,
                backgroundImage: NetworkImage(moment.authorAvatarUrl),
                onBackgroundImageError: (_, __) {},
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      moment.authorName,
                      style: const TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w700,
                        color: AppTheme.textPrimary,
                      ),
                    ),
                    Text(
                      timeLabel,
                      style: const TextStyle(
                        fontSize: 11,
                        color: AppTheme.textSecondary,
                      ),
                    ),
                  ],
                ),
              ),
              if (moment.proofStatus != null)
                StatusBadge(
                  status: moment.proofStatus == ProofStatus.verified
                      ? BadgeStatus.completed
                      : moment.proofStatus == ProofStatus.rejected
                          ? BadgeStatus.warning
                          : BadgeStatus.pending,
                  label: moment.proofStatus == ProofStatus.verified
                      ? 'Proof Verified'
                      : moment.proofStatus == ProofStatus.rejected
                          ? 'Proof Declined'
                          : 'Pending Check',
                ),
            ],
          ),
          const SizedBox(height: 10),
          Text(
            moment.text,
            style: const TextStyle(
              fontSize: 13.5,
              height: 1.4,
              color: AppTheme.textPrimary,
            ),
          ),
          if (moment.imageBytes != null) ...[
            const SizedBox(height: 10),
            ClipRRect(
              borderRadius: BorderRadius.circular(16),
              child: Image.memory(
                moment.imageBytes!,
                height: 200,
                width: double.infinity,
                fit: BoxFit.cover,
              ),
            ),
          ] else if (moment.imageUrl != null && moment.imageUrl!.isNotEmpty) ...[
            const SizedBox(height: 10),
            ClipRRect(
              borderRadius: BorderRadius.circular(16),
              child: Image.network(
                moment.imageUrl!,
                height: 200,
                width: double.infinity,
                fit: BoxFit.cover,
                errorBuilder: (_, __, ___) => Container(
                  height: 120,
                  color: AppTheme.background,
                  alignment: Alignment.center,
                  child: const Icon(Icons.image_not_supported,
                      color: AppTheme.textMuted),
                ),
              ),
            ),
          ],
          if (moment.proofStatus != null) ...[
            const SizedBox(height: 10),
            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: const Color(0xFFF9F5FF),
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: const Color(0xFFE9D5FF)),
              ),
              child: Row(
                children: [
                  const Icon(Icons.verified_user,
                      size: 16, color: AppTheme.secondary),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Proof for: ${moment.linkedTitle ?? 'Activity'}',
                          style: const TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w700,
                            color: AppTheme.textPrimary,
                          ),
                        ),
                        Text(
                          '${moment.proofLocation ?? 'Checked in'} · ${moment.proofTimestamp ?? 'Today'}',
                          style: const TextStyle(
                            fontSize: 11,
                            color: AppTheme.textSecondary,
                          ),
                        ),
                      ],
                    ),
                  ),
                  if (onCheckProof != null)
                    TextButton(
                      onPressed: onCheckProof,
                      child: Text(
                        moment.proofStatus == ProofStatus.pendingVerification
                            ? 'Verify Proof'
                            : 'Check Proof',
                        style: const TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w700,
                          color: AppTheme.secondary,
                        ),
                      ),
                    ),
                ],
              ),
            ),
          ],
          const SizedBox(height: 10),
          Row(
            children: [
              InkWell(
                onTap: onToggleLike,
                borderRadius: BorderRadius.circular(16),
                child: Padding(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 6, vertical: 4),
                  child: Row(
                    children: [
                      Icon(
                        moment.isLiked
                            ? Icons.favorite
                            : Icons.favorite_border,
                        color: moment.isLiked
                            ? AppTheme.primary
                            : AppTheme.textSecondary,
                        size: 19,
                      ),
                      const SizedBox(width: 5),
                      Text(
                        '${moment.heartCount}',
                        style: const TextStyle(
                          fontSize: 12.5,
                          fontWeight: FontWeight.w600,
                          color: AppTheme.textSecondary,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(width: 14),
              InkWell(
                onTap: onReply,
                borderRadius: BorderRadius.circular(16),
                child: const Padding(
                  padding: EdgeInsets.symmetric(horizontal: 6, vertical: 4),
                  child: Row(
                    children: [
                      Icon(Icons.chat_bubble_outline,
                          color: AppTheme.textSecondary, size: 18),
                      SizedBox(width: 5),
                      Text(
                        'Reply',
                        style: TextStyle(
                          fontSize: 12.5,
                          fontWeight: FontWeight.w600,
                          color: AppTheme.textSecondary,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
