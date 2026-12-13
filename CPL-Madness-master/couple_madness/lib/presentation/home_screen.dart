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
    with TickerProviderStateMixin {
  late final AnimationController _pulseCtrl;
  late final AnimationController _waveCtrl;
  String? _heartBanner;

  @override
  void initState() {
    super.initState();
    _pulseCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1400),
      lowerBound: 0.96,
      upperBound: 1.05,
    )..repeat(reverse: true);
    _waveCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 850),
    );
  }

  @override
  void dispose() {
    _pulseCtrl.dispose();
    _waveCtrl.dispose();
    super.dispose();
  }

  void _openAddMoment(BuildContext context, AppState appState) {
    showDialog(
      context: context,
      barrierColor: Colors.black.withOpacity(0.45),
      builder: (_) => Dialog(
        backgroundColor: Colors.transparent,
        elevation: 0,
        insetPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 24),
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 480),
          child: AddMomentSheet(
            plans: appState.plans,
            challenges: appState.challenges,
            goals: appState.lifeGoals,
            activeRole: appState.activeRole,
            onShare: ({
              required text,
              imageBytes,
              imageBytesList = const [],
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
                imageBytesList: imageBytesList,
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
        ),
      ),
    );
  }

  void _sendHeart(AppState appState) {
    final count = appState.sendDailyHeart();
    final parts = appState.connectedPartnerName.trim().split(' ');
    final partnerFirst =
        (parts.isNotEmpty && parts.first.isNotEmpty) ? parts.first : 'Partner';
    _waveCtrl.forward(from: 0);
    setState(() {
      _heartBanner = '💌 Heart Count $count times sent to $partnerFirst!';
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
    final days = diff.inDays;
    if (days < 7) return '${days}d ago';
    return '${days ~/ 7}w ago';
  }

  IconData _planIcon(String iconName) {
    switch (iconName) {
      case 'walk':
        return Icons.directions_walk_rounded;
      case 'dinner':
        return Icons.restaurant_rounded;
      case 'movie':
        return Icons.movie_outlined;
      case 'hike':
        return Icons.terrain_rounded;
      case 'coffee':
        return Icons.coffee_rounded;
      default:
        return Icons.auto_awesome_rounded;
    }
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
    final pendingRequestCount = appState.plans
        .where(
            (p) => p.isRequest && p.requestStatus == PlanRequestStatus.pending)
        .length;
    final topInset = MediaQuery.of(context).padding.top;

    return Scaffold(
      backgroundColor: AppTheme.background,
      body: Stack(
        children: [
          Column(
            children: [
              // Sticky Gradient App Bar matching HomeScreen.tsx
              Container(
                padding: EdgeInsets.only(top: topInset),
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    colors: [AppTheme.primary, AppTheme.primaryDark],
                    begin: Alignment.centerLeft,
                    end: Alignment.centerRight,
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: AppTheme.primary.withOpacity(0.18),
                      blurRadius: 8,
                      offset: const Offset(0, 2),
                    ),
                  ],
                ),
                child: Center(
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 760),
                    child: SizedBox(
                      height: 56,
                      child: Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 16),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            const Row(
                              children: [
                                Icon(Icons.favorite_rounded,
                                    color: Colors.white, size: 22),
                                SizedBox(width: 8),
                                Text(
                                  'CoupleMadness',
                                  style: TextStyle(
                                    color: Colors.white,
                                    fontSize: 18,
                                    fontWeight: FontWeight.w700,
                                    letterSpacing: -0.3,
                                  ),
                                ),
                              ],
                            ),
                            Row(
                              children: [
                                Material(
                                  color: Colors.white.withOpacity(0.20),
                                  borderRadius: BorderRadius.circular(20),
                                  child: InkWell(
                                    onTap: () =>
                                        _openAddMoment(context, appState),
                                    borderRadius: BorderRadius.circular(20),
                                    child: const Padding(
                                      padding: EdgeInsets.symmetric(
                                          horizontal: 12, vertical: 6),
                                      child: Row(
                                        mainAxisSize: MainAxisSize.min,
                                        children: [
                                          Icon(
                                            Icons
                                                .add_photo_alternate_outlined,
                                            color: Colors.white,
                                            size: 16,
                                          ),
                                          SizedBox(width: 5),
                                          Text(
                                            'Moment',
                                            style: TextStyle(
                                              color: Colors.white,
                                              fontSize: 12,
                                              fontWeight: FontWeight.w600,
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                  ),
                                ),
                                const SizedBox(width: 6),
                                Material(
                                  color: Colors.transparent,
                                  shape: const CircleBorder(),
                                  clipBehavior: Clip.antiAlias,
                                  child: InkWell(
                                    onTap: () => appState
                                        .navigate(AppRoute.notifications),
                                    child: SizedBox(
                                      width: 38,
                                      height: 38,
                                      child: Stack(
                                        alignment: Alignment.center,
                                        children: [
                                          const Icon(
                                            Icons.notifications_none_rounded,
                                            color: Colors.white,
                                            size: 22,
                                          ),
                                          if (appState.unreadNotifCount > 0)
                                            Positioned(
                                              top: 4,
                                              right: 4,
                                              child: Container(
                                                width: 17,
                                                height: 17,
                                                alignment: Alignment.center,
                                                decoration: BoxDecoration(
                                                  color:
                                                      const Color(0xFFF59E0B),
                                                  shape: BoxShape.circle,
                                                  border: Border.all(
                                                    color: AppTheme.primary,
                                                    width: 1.5,
                                                  ),
                                                ),
                                                child: Text(
                                                  '${appState.unreadNotifCount}',
                                                  style: const TextStyle(
                                                    color: Colors.white,
                                                    fontSize: 9,
                                                    fontWeight: FontWeight.w800,
                                                    height: 1,
                                                  ),
                                                ),
                                              ),
                                            ),
                                        ],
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
                  ),
                ),
              ),

              // Main Scrollable Feed
              Expanded(
                child: Align(
                  alignment: Alignment.topCenter,
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 760),
                    child: CustomScrollView(
                      slivers: [
                        // Today's Plans Strip
                        SliverToBoxAdapter(
                          child: Padding(
                            padding: const EdgeInsets.only(top: 16),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Padding(
                                  padding: const EdgeInsets.symmetric(
                                      horizontal: 16),
                                  child: Row(
                                    mainAxisAlignment:
                                        MainAxisAlignment.spaceBetween,
                                    children: [
                                      const Text(
                                        "Today's Plans",
                                        style: TextStyle(
                                          fontSize: 15,
                                          fontWeight: FontWeight.w700,
                                          color: AppTheme.textPrimary,
                                        ),
                                      ),
                                      InkWell(
                                        onTap: () => appState.navigate(
                                          AppRoute.plans,
                                          plansTab: pendingRequestCount > 0
                                              ? PlansSubTab.requests
                                              : PlansSubTab.scheduled,
                                        ),
                                        borderRadius: BorderRadius.circular(8),
                                        child: Padding(
                                          padding: const EdgeInsets.symmetric(
                                              horizontal: 4, vertical: 2),
                                          child: Text(
                                            'See all${pendingRequestCount > 0 ? ' ($pendingRequestCount)' : ''}',
                                            style: const TextStyle(
                                              color: AppTheme.primary,
                                              fontSize: 13,
                                              fontWeight: FontWeight.w600,
                                            ),
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                                const SizedBox(height: 8),
                                SizedBox(
                                  height: 112,
                                  child: ListView(
                                    scrollDirection: Axis.horizontal,
                                    padding: const EdgeInsets.symmetric(
                                        horizontal: 16),
                                    children: [
                                      ...scheduledPlans.take(4).map(
                                            (plan) => _StripCard(
                                              title: plan.title,
                                              subtitle: plan.time,
                                              color: plan.color,
                                              icon: _planIcon(plan.iconName),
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
                                          title: ch.title,
                                          subtitle: ch.scheduledTime,
                                          color: ch.color,
                                          icon: Icons
                                              .local_fire_department_rounded,
                                          badgeStatus: ch.status ==
                                                  ChallengeStatus.completed
                                              ? BadgeStatus.completed
                                              : BadgeStatus.active,
                                          badgeLabel: ch.status ==
                                                  ChallengeStatus.completed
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

                        // Timeline Pill Header
                        SliverToBoxAdapter(
                          child: Padding(
                            padding: const EdgeInsets.fromLTRB(16, 14, 16, 12),
                            child: Align(
                              alignment: Alignment.centerLeft,
                              child: Container(
                                padding: const EdgeInsets.symmetric(
                                    horizontal: 10, vertical: 5),
                                decoration: BoxDecoration(
                                  color: AppTheme.primary.withOpacity(0.08),
                                  borderRadius: BorderRadius.circular(8),
                                ),
                                child: const Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Icon(Icons.auto_awesome_rounded,
                                        color: AppTheme.primary, size: 15),
                                    SizedBox(width: 6),
                                    Text(
                                      'Timeline',
                                      style: TextStyle(
                                        fontSize: 13,
                                        fontWeight: FontWeight.w700,
                                        color: AppTheme.primary,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ),
                        ),

                        // Moments Feed
                        SliverPadding(
                          padding: const EdgeInsets.fromLTRB(16, 0, 16, 120),
                          sliver: SliverList(
                            delegate: SliverChildBuilderDelegate(
                              (context, idx) {
                                final m = appState.moments[idx];
                                final isYou = m.userId == appState.user.id ||
                                    m.authorName == 'You';
                                return _MomentCard(
                                  key: ValueKey(m.id),
                                  moment: m,
                                  isYou: isYou,
                                  activeRole: appState.activeRole,
                                  timeLabel: _formatAgo(m.createdAt),
                                  formatAgo: _formatAgo,
                                  onToggleLike: () =>
                                      appState.toggleMomentLike(m.id),
                                  onAddComment: (text, {parentCommentId}) =>
                                      appState.addMomentComment(
                                    m.id,
                                    text,
                                    parentCommentId: parentCommentId,
                                  ),
                                  onToggleCommentLike: (commentId,
                                          {replyId}) =>
                                      appState.toggleMomentCommentLike(
                                    m.id,
                                    commentId,
                                    replyId: replyId,
                                  ),
                                  onVerifyInline: (approved) => appState
                                      .verifyProofMoment(m.id, approved),
                                  onCheckProof: m.proofStatus != null
                                      ? () {
                                          showDialog(
                                            context: context,
                                            builder: (_) => ProofCheckDialog(
                                              title: m.linkedTitle ??
                                                  'Shared Activity',
                                              scheduledOrTarget:
                                                  m.proofTimestamp ??
                                                      'Submitted proof',
                                              proofMoment: m,
                                              proofStatus: m.proofStatus ??
                                                  ProofStatus.none,
                                              onUploadProof:
                                                  m.linkedType != null &&
                                                          m.linkedId != null
                                                      ? () {
                                                          showDialog(
                                                            context: context,
                                                            barrierColor: Colors
                                                                .black
                                                                .withOpacity(
                                                                    0.45),
                                                            builder: (_) =>
                                                                Dialog(
                                                              backgroundColor:
                                                                  Colors
                                                                      .transparent,
                                                              elevation: 0,
                                                              insetPadding:
                                                                  const EdgeInsets
                                                                      .symmetric(
                                                                horizontal: 16,
                                                                vertical: 24,
                                                              ),
                                                              child:
                                                                  ConstrainedBox(
                                                                constraints:
                                                                    const BoxConstraints(
                                                                        maxWidth:
                                                                            460),
                                                                child:
                                                                    SubmitProofSheet(
                                                                  activityTitle:
                                                                      m.linkedTitle ??
                                                                          'Activity',
                                                                  activityTypeLabel:
                                                                      m.linkedType!
                                                                          .name
                                                                          .toUpperCase(),
                                                                  onSubmit: ({
                                                                    required text,
                                                                    imageBytes,
                                                                    locationTag,
                                                                  }) {
                                                                    appState
                                                                        .submitActivityProof(
                                                                      linkedType:
                                                                          m.linkedType!,
                                                                      linkedId: m
                                                                          .linkedId!,
                                                                      text:
                                                                          text,
                                                                      imageBytes:
                                                                          imageBytes,
                                                                      locationTag:
                                                                          locationTag,
                                                                    );
                                                                  },
                                                                ),
                                                              ),
                                                            ),
                                                          );
                                                        }
                                                      : null,
                                              onVerify: (id, approved,
                                                  [reason]) {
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
                  ),
                ),
              ),
            ],
          ),

          // Heart Confirmation Floating Banner (Pink pill matching HomeScreen.tsx)
          if (_heartBanner != null)
            Positioned(
              left: 20,
              right: 20,
              bottom: 156,
              child: Center(
                child: Material(
                  elevation: 8,
                  shadowColor: AppTheme.primary.withOpacity(0.35),
                  borderRadius: BorderRadius.circular(18),
                  color: AppTheme.primary,
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 16, vertical: 11),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(Icons.favorite_rounded,
                            color: Colors.white, size: 17),
                        const SizedBox(width: 8),
                        Flexible(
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
                      ],
                    ),
                  ),
                ),
              ),
            ),

          // True Circular Pulsing Heart FAB (replaces M3 square FAB)
          Positioned(
            right: 20,
            bottom: 92,
            child: SizedBox(
              width: 60,
              height: 60,
              child: Stack(
                alignment: Alignment.center,
                clipBehavior: Clip.none,
                children: [
                  AnimatedBuilder(
                    animation: _waveCtrl,
                    builder: (_, __) {
                      if (!_waveCtrl.isAnimating && _waveCtrl.value == 0) {
                        return const SizedBox.shrink();
                      }
                      final scale = 1.0 + _waveCtrl.value * 1.1;
                      final opacity =
                          (1.0 - _waveCtrl.value).clamp(0.0, 0.35).toDouble();
                      return Transform.scale(
                        scale: scale,
                        child: Container(
                          width: 56,
                          height: 56,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: AppTheme.primary.withOpacity(opacity),
                          ),
                        ),
                      );
                    },
                  ),
                  ScaleTransition(
                    scale: _pulseCtrl,
                    child: Material(
                      color: Colors.transparent,
                      shape: const CircleBorder(),
                      elevation: 6,
                      shadowColor: AppTheme.primary.withOpacity(0.42),
                      child: InkWell(
                        onTap: () => _sendHeart(appState),
                        customBorder: const CircleBorder(),
                        child: Ink(
                          width: 56,
                          height: 56,
                          decoration: const BoxDecoration(
                            shape: BoxShape.circle,
                            gradient: LinearGradient(
                              colors: [AppTheme.primary, AppTheme.primaryDark],
                              begin: Alignment.topLeft,
                              end: Alignment.bottomRight,
                            ),
                          ),
                          child: const Center(
                            child: Icon(
                              Icons.favorite_rounded,
                              color: Colors.white,
                              size: 26,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                  if (appState.dailyHeartCount > 0)
                    Positioned(
                      top: -2,
                      right: -2,
                      child: Container(
                        width: 22,
                        height: 22,
                        alignment: Alignment.center,
                        decoration: BoxDecoration(
                          color: Colors.white,
                          shape: BoxShape.circle,
                          border: Border.all(
                            color: AppTheme.primary,
                            width: 1.8,
                          ),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withOpacity(0.10),
                              blurRadius: 4,
                              offset: const Offset(0, 1),
                            ),
                          ],
                        ),
                        child: Text(
                          '${appState.dailyHeartCount}',
                          style: const TextStyle(
                            color: AppTheme.primary,
                            fontSize: 10,
                            fontWeight: FontWeight.w800,
                            height: 1,
                          ),
                        ),
                      ),
                    ),
                ],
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
  final IconData icon;
  final BadgeStatus badgeStatus;
  final String badgeLabel;
  final VoidCallback onTap;

  const _StripCard({
    required this.title,
    required this.subtitle,
    required this.color,
    required this.icon,
    required this.badgeStatus,
    required this.badgeLabel,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 184,
      margin: const EdgeInsets.only(right: 10, bottom: 4),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.06),
            blurRadius: 10,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(14),
        child: Container(
          decoration: BoxDecoration(
            border: Border(left: BorderSide(color: color, width: 3)),
          ),
          child: Material(
            color: Colors.transparent,
            child: InkWell(
              onTap: onTap,
              child: Padding(
                padding: const EdgeInsets.all(11),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Container(
                      width: 28,
                      height: 28,
                      decoration: BoxDecoration(
                        color: color.withOpacity(0.14),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Icon(icon, color: color, size: 15),
                    ),
                    StatusBadge(status: badgeStatus, label: badgeLabel),
                  ],
                ),
                Text(
                  title,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    height: 1.25,
                    color: AppTheme.textPrimary,
                  ),
                ),
                Text(
                  subtitle,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 10.5,
                    color: AppTheme.textMuted,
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

class _MomentCard extends StatefulWidget {
  final MomentItem moment;
  final bool isYou;
  final PartnerRole activeRole;
  final String timeLabel;
  final String Function(DateTime) formatAgo;
  final VoidCallback onToggleLike;
  final void Function(String text, {String? parentCommentId}) onAddComment;
  final void Function(String commentId, {String? replyId}) onToggleCommentLike;
  final void Function(bool approved) onVerifyInline;
  final VoidCallback? onCheckProof;

  const _MomentCard({
    super.key,
    required this.moment,
    required this.isYou,
    required this.activeRole,
    required this.timeLabel,
    required this.formatAgo,
    required this.onToggleLike,
    required this.onAddComment,
    required this.onToggleCommentLike,
    required this.onVerifyInline,
    this.onCheckProof,
  });

  @override
  State<_MomentCard> createState() => _MomentCardState();
}

class _MomentCardState extends State<_MomentCard> {
  final _commentCtrl = TextEditingController();
  bool _commentsOpen = false;
  String? _replyParentId;
  String? _replyToAuthor;

  @override
  void dispose() {
    _commentCtrl.dispose();
    super.dispose();
  }

  void _submitComment() {
    final text = _commentCtrl.text.trim();
    if (text.isEmpty) return;
    widget.onAddComment(text, parentCommentId: _replyParentId);
    _commentCtrl.clear();
    setState(() {
      _replyParentId = null;
      _replyToAuthor = null;
    });
  }

  Widget _buildCommentTile(
    MomentComment item, {
    required String parentCommentId,
    required bool isReply,
  }) {
    final liked = item.likedByRoles.contains(widget.activeRole);
    return Padding(
      padding: EdgeInsets.only(bottom: isReply ? 8 : 10),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          CircleAvatar(
            radius: isReply ? 12 : 14,
            backgroundImage: NetworkImage(item.authorAvatarUrl),
            onBackgroundImageError: (_, __) {},
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  padding: EdgeInsets.symmetric(
                    horizontal: isReply ? 10 : 12,
                    vertical: isReply ? 6 : 8,
                  ),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(color: const Color(0xFFEEEEEE)),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        item.authorName,
                        style: TextStyle(
                          fontSize: isReply ? 11.5 : 12,
                          fontWeight: FontWeight.w700,
                          color: AppTheme.textPrimary,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        item.text,
                        style: TextStyle(
                          fontSize: isReply ? 12 : 12.5,
                          color: const Color(0xFF374151),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 4),
                Padding(
                  padding: const EdgeInsets.only(left: 6),
                  child: Row(
                    children: [
                      Text(
                        widget.formatAgo(item.createdAt),
                        style: const TextStyle(
                          fontSize: 10.5,
                          color: AppTheme.textMuted,
                        ),
                      ),
                      const SizedBox(width: 12),
                      InkWell(
                        onTap: () => widget.onToggleCommentLike(
                          parentCommentId,
                          replyId: isReply ? item.id : null,
                        ),
                        borderRadius: BorderRadius.circular(8),
                        child: Padding(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 4, vertical: 2),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(
                                liked
                                    ? Icons.thumb_up_rounded
                                    : Icons.thumb_up_outlined,
                                size: 12,
                                color: liked
                                    ? AppTheme.primary
                                    : AppTheme.textSecondary,
                              ),
                              const SizedBox(width: 3),
                              Text(
                                'Like${item.likeCount > 0 ? ' (${item.likeCount})' : ''}',
                                style: TextStyle(
                                  fontSize: 11,
                                  fontWeight: FontWeight.w700,
                                  color: liked
                                      ? AppTheme.primary
                                      : AppTheme.textSecondary,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                      const SizedBox(width: 10),
                      InkWell(
                        onTap: () {
                          setState(() {
                            _replyParentId = parentCommentId;
                            _replyToAuthor = item.authorName;
                            _commentCtrl.text = '@${item.authorName} ';
                            _commentCtrl.selection = TextSelection.fromPosition(
                              TextPosition(offset: _commentCtrl.text.length),
                            );
                          });
                        },
                        borderRadius: BorderRadius.circular(8),
                        child: const Padding(
                          padding:
                              EdgeInsets.symmetric(horizontal: 4, vertical: 2),
                          child: Text(
                            'Reply',
                            style: TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.w700,
                              color: AppTheme.textSecondary,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final moment = widget.moment;
    final totalComments = moment.comments.length +
        moment.comments.fold<int>(0, (sum, c) => sum + c.replies.length);
    final accentColor = widget.isYou ? AppTheme.secondary : AppTheme.primary;
    final canVerifyInline =
        moment.proofStatus == ProofStatus.pendingVerification &&
            moment.proofSubmittedBy != widget.activeRole;

    return Container(
      margin: const EdgeInsets.only(bottom: 14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.06),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(18),
        child: Container(
          decoration: BoxDecoration(
            border: Border(left: BorderSide(color: accentColor, width: 3)),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
          // Header
          Padding(
            padding: const EdgeInsets.fromLTRB(14, 14, 10, 10),
            child: Row(
              children: [
                CircleAvatar(
                  radius: 19,
                  backgroundColor: const Color(0xFFFFF5F6),
                  backgroundImage: NetworkImage(moment.authorAvatarUrl),
                  onBackgroundImageError: (_, __) {},
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        widget.isYou ? 'You' : 'Partner',
                        style: const TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w700,
                          color: AppTheme.textPrimary,
                        ),
                      ),
                      Text(
                        widget.timeLabel,
                        style: const TextStyle(
                          fontSize: 11,
                          color: AppTheme.textMuted,
                        ),
                      ),
                    ],
                  ),
                ),
                if (moment.proofStatus != null)
                  Padding(
                    padding: const EdgeInsets.only(right: 4),
                    child: StatusBadge(
                      status: moment.proofStatus == ProofStatus.verified
                          ? BadgeStatus.completed
                          : moment.proofStatus == ProofStatus.rejected
                              ? BadgeStatus.warning
                              : BadgeStatus.pending,
                      label: moment.proofStatus == ProofStatus.verified
                          ? 'Verified Done'
                          : moment.proofStatus == ProofStatus.rejected
                              ? 'Declined'
                              : 'Awaiting Check',
                    ),
                  ),
                IconButton(
                  onPressed: widget.onCheckProof,
                  icon: const Icon(Icons.more_horiz_rounded,
                      color: AppTheme.textMuted, size: 19),
                ),
              ],
            ),
          ),

          // Media
          if (moment.imageBytesList.length > 1)
            SizedBox(
              height: 204,
              child: ListView.separated(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.symmetric(horizontal: 14),
                itemCount: moment.imageBytesList.length,
                separatorBuilder: (_, __) => const SizedBox(width: 8),
                itemBuilder: (_, idx) => ClipRRect(
                  borderRadius: BorderRadius.circular(14),
                  child: Image.memory(
                    moment.imageBytesList[idx],
                    width: 224,
                    height: 204,
                    fit: BoxFit.cover,
                  ),
                ),
              ),
            )
          else if (moment.imageBytes != null)
            Image.memory(
              moment.imageBytes!,
              height: 208,
              width: double.infinity,
              fit: BoxFit.cover,
            )
          else if (moment.imageUrl != null && moment.imageUrl!.isNotEmpty)
            Image.network(
              moment.imageUrl!,
              height: 208,
              width: double.infinity,
              fit: BoxFit.cover,
              errorBuilder: (_, __, ___) => Container(
                height: 120,
                color: AppTheme.background,
                alignment: Alignment.center,
                child: const Icon(Icons.image_not_supported_outlined,
                    color: AppTheme.textMuted),
              ),
            ),

          if (moment.videoName != null && moment.videoName!.isNotEmpty)
            Container(
              margin: const EdgeInsets.fromLTRB(14, 10, 14, 0),
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 9),
              decoration: BoxDecoration(
                color: AppTheme.secondary.withOpacity(0.10),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Text(
                '🎬 Video clip: ${moment.videoName}',
                style: const TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                  color: AppTheme.secondary,
                ),
              ),
            ),

          // Activity Proof Verification Strip
          if (moment.proofStatus != null)
            Container(
              margin: const EdgeInsets.fromLTRB(14, 10, 14, 0),
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: const Color(0xFFFFF5F6),
                borderRadius: BorderRadius.circular(12),
                border:
                    Border.all(color: AppTheme.primary.withOpacity(0.15)),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      const Icon(Icons.verified_user_outlined,
                          size: 15, color: AppTheme.primary),
                      const SizedBox(width: 6),
                      Expanded(
                        child: Text(
                          'Proof: ${moment.linkedTitle ?? 'Activity'}',
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            fontSize: 11.5,
                            fontWeight: FontWeight.w700,
                            color: AppTheme.textPrimary,
                          ),
                        ),
                      ),
                      if (widget.onCheckProof != null)
                        InkWell(
                          onTap: widget.onCheckProof,
                          borderRadius: BorderRadius.circular(8),
                          child: Padding(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 6, vertical: 2),
                            child: Text(
                              moment.proofStatus ==
                                      ProofStatus.pendingVerification
                                  ? 'Review'
                                  : 'Details',
                              style: const TextStyle(
                                fontSize: 11,
                                fontWeight: FontWeight.w700,
                                color: AppTheme.secondary,
                              ),
                            ),
                          ),
                        ),
                    ],
                  ),
                  if (moment.proofLocation != null ||
                      moment.proofTimestamp != null)
                    Padding(
                      padding: const EdgeInsets.only(top: 4),
                      child: Row(
                        children: [
                          const Icon(Icons.location_on_outlined,
                              size: 12, color: AppTheme.secondary),
                          const SizedBox(width: 4),
                          Expanded(
                            child: Text(
                              [moment.proofLocation, moment.proofTimestamp]
                                  .where((e) => e != null && e.isNotEmpty)
                                  .join(' · '),
                              style: const TextStyle(
                                fontSize: 11,
                                color: AppTheme.textSecondary,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  if (canVerifyInline) ...[
                    const SizedBox(height: 8),
                    Row(
                      children: [
                        Expanded(
                          child: InkWell(
                            onTap: () => widget.onVerifyInline(true),
                            borderRadius: BorderRadius.circular(8),
                            child: Container(
                              padding: const EdgeInsets.symmetric(vertical: 7),
                              decoration: BoxDecoration(
                                color: AppTheme.success,
                                borderRadius: BorderRadius.circular(8),
                              ),
                              child: const Row(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Icon(Icons.check_circle_outline_rounded,
                                      size: 14, color: Colors.white),
                                  SizedBox(width: 5),
                                  Text(
                                    'Verify & Accept',
                                    style: TextStyle(
                                      color: Colors.white,
                                      fontSize: 11,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: InkWell(
                            onTap: widget.onCheckProof,
                            borderRadius: BorderRadius.circular(8),
                            child: Container(
                              padding: const EdgeInsets.symmetric(vertical: 7),
                              decoration: BoxDecoration(
                                color: AppTheme.danger.withOpacity(0.10),
                                borderRadius: BorderRadius.circular(8),
                              ),
                              child: const Row(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Icon(Icons.cancel_outlined,
                                      size: 14, color: AppTheme.danger),
                                  SizedBox(width: 5),
                                  Text(
                                    'Decline Proof',
                                    style: TextStyle(
                                      color: AppTheme.danger,
                                      fontSize: 11,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ],
              ),
            ),

          if (moment.text.isNotEmpty)
            Padding(
              padding: const EdgeInsets.fromLTRB(14, 12, 14, 0),
              child: Text(
                moment.text,
                style: const TextStyle(
                  fontSize: 13,
                  height: 1.45,
                  color: AppTheme.textPrimary,
                ),
              ),
            ),

          // Actions Bar
          Padding(
            padding: const EdgeInsets.fromLTRB(10, 8, 10, 10),
            child: Row(
              children: [
                InkWell(
                  onTap: widget.onToggleLike,
                  borderRadius: BorderRadius.circular(10),
                  child: Padding(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
                    child: Row(
                      children: [
                        Icon(
                          moment.isLiked
                              ? Icons.favorite_rounded
                              : Icons.favorite_border_rounded,
                          color: moment.isLiked
                              ? AppTheme.primary
                              : AppTheme.textMuted,
                          size: 20,
                        ),
                        const SizedBox(width: 5),
                        Text(
                          '${moment.heartCount}',
                          style: TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.w600,
                            color: moment.isLiked
                                ? AppTheme.primary
                                : AppTheme.textMuted,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(width: 6),
                InkWell(
                  onTap: () => setState(() => _commentsOpen = !_commentsOpen),
                  borderRadius: BorderRadius.circular(10),
                  child: Padding(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
                    child: Row(
                      children: [
                        Icon(
                          Icons.chat_bubble_outline_rounded,
                          color: _commentsOpen
                              ? AppTheme.primary
                              : AppTheme.textMuted,
                          size: 18,
                        ),
                        const SizedBox(width: 5),
                        Text(
                          'Reply${totalComments > 0 ? ' ($totalComments)' : ''}',
                          style: TextStyle(
                            fontSize: 13,
                            fontWeight: _commentsOpen
                                ? FontWeight.w700
                                : FontWeight.w600,
                            color: _commentsOpen
                                ? AppTheme.primary
                                : AppTheme.textMuted,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),

          if (_commentsOpen)
            Container(
              margin: const EdgeInsets.fromLTRB(14, 0, 14, 14),
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: const Color(0xFFFAFAFA),
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: const Color(0xFFF0F0F0)),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  if (moment.comments.isEmpty)
                    const Padding(
                      padding: EdgeInsets.only(bottom: 8),
                      child: Text(
                        'No comments yet. Write the first comment below!',
                        style: TextStyle(
                            fontSize: 12, color: AppTheme.textSecondary),
                      ),
                    )
                  else
                    ...moment.comments.map(
                      (c) => Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          _buildCommentTile(
                            c,
                            parentCommentId: c.id,
                            isReply: false,
                          ),
                          if (c.replies.isNotEmpty)
                            Container(
                              margin:
                                  const EdgeInsets.only(left: 28, bottom: 6),
                              padding: const EdgeInsets.only(left: 10),
                              decoration: const BoxDecoration(
                                border: Border(
                                  left: BorderSide(
                                      color: Color(0xFFE5E7EB), width: 2),
                                ),
                              ),
                              child: Column(
                                children: c.replies
                                    .map(
                                      (r) => _buildCommentTile(
                                        r,
                                        parentCommentId: c.id,
                                        isReply: true,
                                      ),
                                    )
                                    .toList(),
                              ),
                            ),
                        ],
                      ),
                    ),
                  if (_replyToAuthor != null)
                    Container(
                      margin: const EdgeInsets.only(bottom: 6),
                      padding: const EdgeInsets.symmetric(
                          horizontal: 10, vertical: 5),
                      decoration: BoxDecoration(
                        color: AppTheme.secondary.withOpacity(0.10),
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            'Replying to $_replyToAuthor',
                            style: const TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.w600,
                              color: AppTheme.secondary,
                            ),
                          ),
                          InkWell(
                            onTap: () => setState(() {
                              _replyParentId = null;
                              _replyToAuthor = null;
                            }),
                            child: const Text(
                              'Cancel',
                              style: TextStyle(
                                fontSize: 11,
                                fontWeight: FontWeight.w700,
                                color: AppTheme.secondary,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  Row(
                    children: [
                      Expanded(
                        child: TextField(
                          controller: _commentCtrl,
                          onSubmitted: (_) => _submitComment(),
                          style: const TextStyle(fontSize: 12.5),
                          decoration: InputDecoration(
                            hintText: _replyToAuthor != null
                                ? 'Reply to $_replyToAuthor...'
                                : 'Write a comment...',
                            filled: true,
                            fillColor: Colors.white,
                            contentPadding: const EdgeInsets.symmetric(
                                horizontal: 14, vertical: 9),
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(22),
                              borderSide:
                                  const BorderSide(color: Color(0xFFE5E7EB)),
                            ),
                            enabledBorder: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(22),
                              borderSide:
                                  const BorderSide(color: Color(0xFFE5E7EB)),
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 6),
                      Material(
                        color: AppTheme.primary,
                        shape: const CircleBorder(),
                        child: InkWell(
                          onTap: _submitComment,
                          customBorder: const CircleBorder(),
                          child: const SizedBox(
                            width: 34,
                            height: 34,
                            child: Icon(Icons.send_rounded,
                                color: Colors.white, size: 16),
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
        ),
      ),
    );
  }
}
