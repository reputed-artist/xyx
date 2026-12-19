import 'dart:typed_data';
import 'dart:ui' show PointerDeviceKind;
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../l10n/app_localizations.dart';
import '../models/app_models.dart';
import '../state/app_state.dart';
import '../theme/app_theme.dart';
import '../widgets/add_moment_sheet.dart';
import '../widgets/moment_video_player.dart';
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

  void _openAddMoment(
    BuildContext context,
    AppState appState, {
    MomentItem? initialMoment,
  }) {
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
            initialMoment: initialMoment,
            onShare: ({
              required text,
              imageBytes,
              imageBytesList = const [],
              imageUrl,
              imageUrls = const [],
              videoPath,
              videoName,
              linkedType,
              linkedId,
              linkedTitle,
              proofStatus,
              proofSubmittedBy,
              proofTimestamp,
              proofLocation,
            }) {
              if (initialMoment != null) {
                appState.updateMoment(
                  momentId: initialMoment.id,
                  text: text,
                  imageBytes: imageBytes,
                  imageBytesList: imageBytesList,
                  imageUrl: imageUrl,
                  imageUrls: imageUrls,
                  videoPath: videoPath,
                  videoName: videoName,
                  linkedType: linkedType,
                  linkedId: linkedId,
                  linkedTitle: linkedTitle,
                  proofStatus: proofStatus,
                  proofSubmittedBy: proofSubmittedBy,
                  proofTimestamp: proofTimestamp,
                  proofLocation: proofLocation,
                );
              } else {
                appState.addMoment(
                  text: text,
                  imageBytes: imageBytes,
                  imageBytesList: imageBytesList,
                  imageUrl: imageUrl,
                  imageUrls: imageUrls,
                  videoPath: videoPath,
                  videoName: videoName,
                  linkedType: linkedType,
                  linkedId: linkedId,
                  linkedTitle: linkedTitle,
                  proofStatus: proofStatus,
                  proofSubmittedBy: proofSubmittedBy,
                  proofTimestamp: proofTimestamp,
                  proofLocation: proofLocation,
                );
              }
            },
          ),
        ),
      ),
    );
  }

  void _confirmDeleteMoment(
    BuildContext context,
    AppState appState,
    MomentItem moment,
  ) {
    showDialog(
      context: context,
      barrierColor: Colors.black.withOpacity(0.45),
      builder: (ctx) {
        final l10n = ctx.l10n;
        return Dialog(
          backgroundColor: Colors.transparent,
          elevation: 0,
          insetPadding:
              const EdgeInsets.symmetric(horizontal: 20, vertical: 24),
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 380),
            child: Container(
              padding: const EdgeInsets.all(22),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(24),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.16),
                    blurRadius: 24,
                    offset: const Offset(0, 10),
                  ),
                ],
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        l10n.deleteMomentTitle,
                        style: const TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.w700,
                          color: AppTheme.textPrimary,
                        ),
                      ),
                      Material(
                        color: const Color(0xFFF5F5F5),
                        shape: const CircleBorder(),
                        child: InkWell(
                          onTap: () => Navigator.of(ctx).pop(),
                          customBorder: const CircleBorder(),
                          child: const SizedBox(
                            width: 30,
                            height: 30,
                            child: Icon(Icons.close,
                                color: AppTheme.textSecondary, size: 16),
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  Text(
                    l10n.deleteMomentBody,
                    style: const TextStyle(
                      fontSize: 13,
                      height: 1.4,
                      color: AppTheme.textSecondary,
                    ),
                  ),
                  const SizedBox(height: 18),
                  Row(
                    children: [
                      Expanded(
                        child: Material(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(12),
                          child: InkWell(
                            onTap: () => Navigator.of(ctx).pop(),
                            borderRadius: BorderRadius.circular(12),
                            child: Container(
                              padding: const EdgeInsets.symmetric(vertical: 11),
                              decoration: BoxDecoration(
                                borderRadius: BorderRadius.circular(12),
                                border: Border.all(
                                    color: const Color(0xFFE5E7EB)),
                              ),
                              alignment: Alignment.center,
                              child: Text(
                                l10n.cancel,
                                style: const TextStyle(
                                  fontSize: 13.5,
                                  fontWeight: FontWeight.w600,
                                  color: AppTheme.textPrimary,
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
                              Navigator.of(ctx).pop();
                              appState.deleteMoment(moment.id);
                            },
                            borderRadius: BorderRadius.circular(12),
                            child: Padding(
                              padding:
                                  const EdgeInsets.symmetric(vertical: 11),
                              child: Center(
                                child: Text(
                                  l10n.delete,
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
  }

  void _sendHeart(AppState appState) {
    final l10n = context.l10n;
    final count = appState.sendDailyHeart();
    final parts = appState.connectedPartnerName.trim().split(' ');
    final partnerFirst =
        (parts.isNotEmpty && parts.first.isNotEmpty) ? parts.first : l10n.partner;
    _waveCtrl.forward(from: 0);
    setState(() {
      _heartBanner = l10n.heartBanner(count, partnerFirst);
    });
    Future.delayed(const Duration(seconds: 3), () {
      if (mounted) {
        setState(() => _heartBanner = null);
      }
    });
  }

  String _formatAgo(DateTime dt) {
    final diff = DateTime.now().difference(dt);
    if (diff.inMinutes < 1) return context.l10n.justNow;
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
    final l10n = context.l10n;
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
                                    child: Padding(
                                      padding: const EdgeInsets.symmetric(
                                          horizontal: 12, vertical: 6),
                                      child: Row(
                                        mainAxisSize: MainAxisSize.min,
                                        children: [
                                          const Icon(
                                            Icons
                                                .add_photo_alternate_outlined,
                                            color: Colors.white,
                                            size: 16,
                                          ),
                                          const SizedBox(width: 5),
                                          Text(
                                            l10n.moment,
                                            style: const TextStyle(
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
                                      Text(
                                        l10n.todaysPlans,
                                        style: const TextStyle(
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
                                            '${l10n.seeAll}${pendingRequestCount > 0 ? ' ($pendingRequestCount)' : ''}',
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
                                child: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    const Icon(Icons.auto_awesome_rounded,
                                        color: AppTheme.primary, size: 15),
                                    const SizedBox(width: 6),
                                    Text(
                                      l10n.timeline,
                                      style: const TextStyle(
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
                                  onEdit: () => _openAddMoment(
                                    context,
                                    appState,
                                    initialMoment: m,
                                  ),
                                  onDelete: () => _confirmDeleteMoment(
                                    context,
                                    appState,
                                    m,
                                  ),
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

class _MomentPhoto {
  final Uint8List? bytes;
  final String? url;

  const _MomentPhoto({this.bytes, this.url});
}

class _FacebookMomentPhoto extends StatefulWidget {
  final _MomentPhoto photo;
  final VoidCallback onTap;

  const _FacebookMomentPhoto({
    required this.photo,
    required this.onTap,
  });

  @override
  State<_FacebookMomentPhoto> createState() => _FacebookMomentPhotoState();
}

class _FacebookMomentPhotoState extends State<_FacebookMomentPhoto> {
  double _aspectRatio = 4 / 3;
  ImageStream? _stream;
  ImageStreamListener? _listener;

  @override
  void initState() {
    super.initState();
    _resolveDimensions();
  }

  @override
  void didUpdateWidget(covariant _FacebookMomentPhoto oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.photo.url != widget.photo.url ||
        oldWidget.photo.bytes != widget.photo.bytes) {
      _detachListener();
      _aspectRatio = 4 / 3;
      _resolveDimensions();
    }
  }

  void _detachListener() {
    if (_stream != null && _listener != null) {
      _stream!.removeListener(_listener!);
    }
    _stream = null;
    _listener = null;
  }

  void _resolveDimensions() {
    ImageProvider<Object>? provider;
    if (widget.photo.bytes != null) {
      provider = MemoryImage(widget.photo.bytes!);
    } else if (widget.photo.url != null && widget.photo.url!.isNotEmpty) {
      provider = NetworkImage(widget.photo.url!);
    }
    if (provider == null) return;

    final stream = provider.resolve(ImageConfiguration.empty);
    final listener = ImageStreamListener(
      (ImageInfo info, bool _) {
        final w = info.image.width.toDouble();
        final h = info.image.height.toDouble();
        if (w > 0 && h > 0 && mounted) {
          final clamped = (w / h).clamp(0.8, 1.91).toDouble();
          if ((clamped - _aspectRatio).abs() > 0.01) {
            setState(() => _aspectRatio = clamped);
          }
        }
      },
      onError: (_, __) {},
    );
    _stream = stream;
    _listener = listener;
    stream.addListener(listener);
  }

  @override
  void dispose() {
    _detachListener();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: widget.onTap,
      child: MouseRegion(
        cursor: SystemMouseCursors.click,
        child: AspectRatio(
          aspectRatio: _aspectRatio,
          child: widget.photo.bytes != null
              ? Image.memory(
                  widget.photo.bytes!,
                  width: double.infinity,
                  height: double.infinity,
                  fit: BoxFit.cover,
                )
              : Image.network(
                  widget.photo.url ?? '',
                  width: double.infinity,
                  height: double.infinity,
                  fit: BoxFit.cover,
                  errorBuilder: (_, __, ___) => Container(
                    color: AppTheme.background,
                    alignment: Alignment.center,
                    child: const Icon(Icons.image_not_supported_outlined,
                        color: AppTheme.textMuted),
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
  final VoidCallback onEdit;
  final VoidCallback onDelete;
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
    required this.onEdit,
    required this.onDelete,
    this.onCheckProof,
  });

  @override
  State<_MomentCard> createState() => _MomentCardState();
}

class _MomentCardState extends State<_MomentCard> {
  final _commentCtrl = TextEditingController();
  final _photoPageCtrl = PageController();
  int _currentPhotoIndex = 0;
  bool _commentsOpen = false;
  String? _replyParentId;
  String? _replyToAuthor;

  List<_MomentPhoto> _collectPhotos(MomentItem m) {
    final list = <_MomentPhoto>[];
    if (m.imageUrls.isNotEmpty) {
      for (final u in m.imageUrls) {
        if (u.isNotEmpty) list.add(_MomentPhoto(url: u));
      }
    } else if (m.imageUrl != null && m.imageUrl!.isNotEmpty) {
      list.add(_MomentPhoto(url: m.imageUrl));
    }

    if (m.imageBytesList.isNotEmpty) {
      for (final b in m.imageBytesList) {
        list.add(_MomentPhoto(bytes: b));
      }
    } else if (m.imageBytes != null) {
      list.add(_MomentPhoto(bytes: m.imageBytes));
    }
    return list;
  }

  void _openLightbox(
    BuildContext context,
    List<_MomentPhoto> photos,
    int initialIndex,
    String caption,
  ) {
    showGeneralDialog(
      context: context,
      barrierDismissible: true,
      barrierLabel: 'Close photo viewer',
      barrierColor: Colors.black.withOpacity(0.95),
      transitionDuration: const Duration(milliseconds: 180),
      pageBuilder: (_, __, ___) => _MomentLightboxDialog(
        photos: photos,
        initialIndex: initialIndex,
        caption: caption,
      ),
    );
  }

  void _openVideoLightbox(
    BuildContext context,
    String videoPath,
    String caption,
  ) {
    showGeneralDialog(
      context: context,
      barrierDismissible: true,
      barrierLabel: 'Close video viewer',
      barrierColor: Colors.black.withOpacity(0.95),
      transitionDuration: const Duration(milliseconds: 180),
      pageBuilder: (_, __, ___) => _MomentLightboxDialog(
        photos: const [],
        initialIndex: 0,
        videoPath: videoPath,
        caption: caption,
      ),
    );
  }

  @override
  void dispose() {
    _commentCtrl.dispose();
    _photoPageCtrl.dispose();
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
    final l10n = context.l10n;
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
                                '${l10n.like}${item.likeCount > 0 ? ' (${item.likeCount})' : ''}',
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
                        child: Padding(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 4, vertical: 2),
                          child: Text(
                            l10n.reply,
                            style: const TextStyle(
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
    final l10n = context.l10n;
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
                        widget.isYou ? l10n.you : l10n.partner,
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
                          ? l10n.verifiedDone
                          : moment.proofStatus == ProofStatus.rejected
                              ? l10n.declined
                              : l10n.awaitingCheck,
                    ),
                  ),
                PopupMenuButton<String>(
                  tooltip: 'More options',
                  padding: EdgeInsets.zero,
                  constraints: const BoxConstraints(minWidth: 132),
                  color: Colors.white,
                  elevation: 6,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14),
                  ),
                  offset: const Offset(0, 36),
                  icon: const Icon(Icons.more_horiz_rounded,
                      color: AppTheme.textMuted, size: 19),
                  onSelected: (value) {
                    if (value == 'edit') {
                      widget.onEdit();
                    } else if (value == 'delete') {
                      widget.onDelete();
                    }
                  },
                  itemBuilder: (ctx) => [
                    PopupMenuItem<String>(
                      value: 'edit',
                      height: 40,
                      child: Row(
                        children: [
                          const Icon(Icons.edit_outlined,
                              size: 16, color: AppTheme.textSecondary),
                          const SizedBox(width: 10),
                          Text(
                            ctx.l10n.edit,
                            style: const TextStyle(
                              fontSize: 13,
                              fontWeight: FontWeight.w600,
                              color: AppTheme.textPrimary,
                            ),
                          ),
                        ],
                      ),
                    ),
                    PopupMenuItem<String>(
                      value: 'delete',
                      height: 40,
                      child: Row(
                        children: [
                          const Icon(Icons.delete_outline_rounded,
                              size: 16, color: AppTheme.danger),
                          const SizedBox(width: 10),
                          Text(
                            ctx.l10n.delete,
                            style: const TextStyle(
                              fontSize: 13,
                              fontWeight: FontWeight.w600,
                              color: AppTheme.danger,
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

          // Media (Facebook-style aspect ratios: 4:5–1.91:1 single, 1:1 carousel + tap to maximize)
          Builder(
            builder: (context) {
              final photos = _collectPhotos(moment);
              if (photos.isEmpty) return const SizedBox.shrink();

              Widget buildCarouselPhoto(_MomentPhoto photo) {
                if (photo.bytes != null) {
                  return Image.memory(
                    photo.bytes!,
                    width: double.infinity,
                    height: double.infinity,
                    fit: BoxFit.cover,
                  );
                }
                return Image.network(
                  photo.url!,
                  width: double.infinity,
                  height: double.infinity,
                  fit: BoxFit.cover,
                  errorBuilder: (_, __, ___) => Container(
                    color: AppTheme.background,
                    alignment: Alignment.center,
                    child: const Icon(Icons.image_not_supported_outlined,
                        color: AppTheme.textMuted),
                  ),
                );
              }

              if (photos.length == 1) {
                return _FacebookMomentPhoto(
                  photo: photos.first,
                  onTap: () => _openLightbox(context, photos, 0, moment.text),
                );
              }

              final safeIdx =
                  _currentPhotoIndex.clamp(0, photos.length - 1).toInt();

              return AspectRatio(
                aspectRatio: 1.0,
                child: Stack(
                  children: [
                    ScrollConfiguration(
                      behavior: ScrollConfiguration.of(context).copyWith(
                        dragDevices: {
                          PointerDeviceKind.touch,
                          PointerDeviceKind.mouse,
                          PointerDeviceKind.trackpad,
                        },
                      ),
                      child: PageView.builder(
                        controller: _photoPageCtrl,
                        itemCount: photos.length,
                        onPageChanged: (idx) =>
                            setState(() => _currentPhotoIndex = idx),
                        itemBuilder: (_, idx) => GestureDetector(
                          onTap: () => _openLightbox(
                              context, photos, idx, moment.text),
                          child: MouseRegion(
                            cursor: SystemMouseCursors.click,
                            child: buildCarouselPhoto(photos[idx]),
                          ),
                        ),
                      ),
                    ),
                    Positioned(
                      top: 10,
                      right: 12,
                      child: IgnorePointer(
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 9, vertical: 4),
                          decoration: BoxDecoration(
                            color: Colors.black.withOpacity(0.58),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Text(
                            '${safeIdx + 1} / ${photos.length}',
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 11,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                      ),
                    ),
                    if (safeIdx > 0)
                      Positioned(
                        left: 8,
                        top: 0,
                        bottom: 0,
                        child: Center(
                          child: Material(
                            color: Colors.black.withOpacity(0.42),
                            shape: const CircleBorder(),
                            child: InkWell(
                              customBorder: const CircleBorder(),
                              onTap: () => _photoPageCtrl.previousPage(
                                duration: const Duration(milliseconds: 260),
                                curve: Curves.easeOutCubic,
                              ),
                              child: const SizedBox(
                                width: 30,
                                height: 30,
                                child: Icon(Icons.chevron_left_rounded,
                                    color: Colors.white, size: 20),
                              ),
                            ),
                          ),
                        ),
                      ),
                    if (safeIdx < photos.length - 1)
                      Positioned(
                        right: 8,
                        top: 0,
                        bottom: 0,
                        child: Center(
                          child: Material(
                            color: Colors.black.withOpacity(0.42),
                            shape: const CircleBorder(),
                            child: InkWell(
                              customBorder: const CircleBorder(),
                              onTap: () => _photoPageCtrl.nextPage(
                                duration: const Duration(milliseconds: 260),
                                curve: Curves.easeOutCubic,
                              ),
                              child: const SizedBox(
                                width: 30,
                                height: 30,
                                child: Icon(Icons.chevron_right_rounded,
                                    color: Colors.white, size: 20),
                              ),
                            ),
                          ),
                        ),
                      ),
                    Positioned(
                      left: 0,
                      right: 0,
                      bottom: 10,
                      child: IgnorePointer(
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: List.generate(
                            photos.length,
                            (idx) => AnimatedContainer(
                              duration: const Duration(milliseconds: 200),
                              margin:
                                  const EdgeInsets.symmetric(horizontal: 3),
                              width: safeIdx == idx ? 7 : 5.5,
                              height: safeIdx == idx ? 7 : 5.5,
                              decoration: BoxDecoration(
                                color: safeIdx == idx
                                    ? Colors.white
                                    : Colors.white.withOpacity(0.50),
                                shape: BoxShape.circle,
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              );
            },
          ),

          if (moment.videoPath != null && moment.videoPath!.isNotEmpty)
            MomentVideoPlayer(
              source: moment.videoPath!,
              height: null,
              useFacebookAspectRatio: true,
              autoPlayOnVisible: true,
              initialMuted: true,
              onTap: () => _openVideoLightbox(
                context,
                moment.videoPath!,
                moment.text,
              ),
            )
          else if (moment.videoName != null && moment.videoName!.isNotEmpty)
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
                                  ? l10n.review
                                  : l10n.details,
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
                              child: Row(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  const Icon(Icons.check_circle_outline_rounded,
                                      size: 14, color: Colors.white),
                                  const SizedBox(width: 5),
                                  Text(
                                    l10n.verifyAndAccept,
                                    style: const TextStyle(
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
                              child: Row(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  const Icon(Icons.cancel_outlined,
                                      size: 14, color: AppTheme.danger),
                                  const SizedBox(width: 5),
                                  Text(
                                    l10n.declineProof,
                                    style: const TextStyle(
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

          if (moment.text.trim().isNotEmpty)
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
                          '${l10n.reply}${totalComments > 0 ? ' ($totalComments)' : ''}',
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
                    Padding(
                      padding: const EdgeInsets.only(bottom: 8),
                      child: Text(
                        l10n.noCommentsYet,
                        style: const TextStyle(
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
                            l10n.replyingTo(_replyToAuthor!),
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
                            child: Text(
                              l10n.cancel,
                              style: const TextStyle(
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
                                ? l10n.replyTo(_replyToAuthor!)
                                : l10n.writeCommentHint,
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

class _MomentLightboxDialog extends StatefulWidget {
  final List<_MomentPhoto> photos;
  final int initialIndex;
  final String? videoPath;
  final String caption;

  const _MomentLightboxDialog({
    required this.photos,
    required this.initialIndex,
    this.videoPath,
    required this.caption,
  });

  @override
  State<_MomentLightboxDialog> createState() => _MomentLightboxDialogState();
}

class _MomentLightboxDialogState extends State<_MomentLightboxDialog> {
  late final PageController _pageCtrl;
  late int _index;

  @override
  void initState() {
    super.initState();
    _index = widget.photos.isEmpty
        ? 0
        : widget.initialIndex.clamp(0, widget.photos.length - 1).toInt();
    _pageCtrl = PageController(initialPage: _index);
  }

  @override
  void dispose() {
    _pageCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final isVideo = widget.videoPath != null && widget.videoPath!.isNotEmpty;
    final total = widget.photos.length;
    return Material(
      color: Colors.transparent,
      child: SafeArea(
        child: Stack(
          children: [
            Positioned.fill(
              child: GestureDetector(
                onTap: () => Navigator.of(context).pop(),
                child: const ColoredBox(color: Colors.transparent),
              ),
            ),
            Column(
              children: [
                Padding(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 12, vertical: 6),
                        decoration: BoxDecoration(
                          color: Colors.white.withOpacity(0.14),
                          borderRadius: BorderRadius.circular(18),
                        ),
                        child: Text(
                          isVideo
                              ? l10n.videoLabel
                              : total > 1
                                  ? '${_index + 1} / $total'
                                  : l10n.photoLabel,
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 13,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                      Material(
                        color: Colors.white.withOpacity(0.16),
                        shape: const CircleBorder(),
                        child: InkWell(
                          onTap: () => Navigator.of(context).pop(),
                          customBorder: const CircleBorder(),
                          child: const SizedBox(
                            width: 40,
                            height: 40,
                            child: Icon(Icons.close,
                                color: Colors.white, size: 22),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                Expanded(
                  child: Stack(
                    children: [
                      if (isVideo)
                        Center(
                          child: Padding(
                            padding:
                                const EdgeInsets.symmetric(horizontal: 16),
                            child: ClipRRect(
                              borderRadius: BorderRadius.circular(12),
                              child: MomentVideoPlayer(
                                source: widget.videoPath!,
                                height: null,
                                initialMuted: false,
                                showFullControls: true,
                                fit: BoxFit.contain,
                              ),
                            ),
                          ),
                        )
                      else
                        ScrollConfiguration(
                          behavior: ScrollConfiguration.of(context).copyWith(
                            dragDevices: {
                              PointerDeviceKind.touch,
                              PointerDeviceKind.mouse,
                              PointerDeviceKind.trackpad,
                            },
                          ),
                          child: PageView.builder(
                            controller: _pageCtrl,
                            itemCount: total,
                            onPageChanged: (i) => setState(() => _index = i),
                            itemBuilder: (_, idx) {
                              final photo = widget.photos[idx];
                              return Center(
                                child: Padding(
                                  padding: const EdgeInsets.symmetric(
                                      horizontal: 16),
                                  child: ClipRRect(
                                    borderRadius: BorderRadius.circular(12),
                                    child: photo.bytes != null
                                        ? Image.memory(
                                            photo.bytes!,
                                            fit: BoxFit.contain,
                                          )
                                        : Image.network(
                                            photo.url!,
                                            fit: BoxFit.contain,
                                          ),
                                  ),
                                ),
                              );
                            },
                          ),
                        ),
                      if (total > 1 && _index > 0)
                        Positioned(
                          left: 12,
                          top: 0,
                          bottom: 0,
                          child: Center(
                            child: Material(
                              color: Colors.white.withOpacity(0.18),
                              shape: const CircleBorder(),
                              child: InkWell(
                                customBorder: const CircleBorder(),
                                onTap: () => _pageCtrl.previousPage(
                                  duration: const Duration(milliseconds: 260),
                                  curve: Curves.easeOutCubic,
                                ),
                                child: const SizedBox(
                                  width: 40,
                                  height: 40,
                                  child: Icon(Icons.chevron_left_rounded,
                                      color: Colors.white, size: 26),
                                ),
                              ),
                            ),
                          ),
                        ),
                      if (total > 1 && _index < total - 1)
                        Positioned(
                          right: 12,
                          top: 0,
                          bottom: 0,
                          child: Center(
                            child: Material(
                              color: Colors.white.withOpacity(0.18),
                              shape: const CircleBorder(),
                              child: InkWell(
                                customBorder: const CircleBorder(),
                                onTap: () => _pageCtrl.nextPage(
                                  duration: const Duration(milliseconds: 260),
                                  curve: Curves.easeOutCubic,
                                ),
                                child: const SizedBox(
                                  width: 40,
                                  height: 40,
                                  child: Icon(Icons.chevron_right_rounded,
                                      color: Colors.white, size: 26),
                                ),
                              ),
                            ),
                          ),
                        ),
                    ],
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(20, 12, 20, 18),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      if (total > 1)
                        Padding(
                          padding: const EdgeInsets.only(bottom: 10),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: List.generate(
                              total,
                              (idx) => AnimatedContainer(
                                duration: const Duration(milliseconds: 200),
                                margin:
                                    const EdgeInsets.symmetric(horizontal: 3.5),
                                width: _index == idx ? 8 : 6,
                                height: _index == idx ? 8 : 6,
                                decoration: BoxDecoration(
                                  color: _index == idx
                                      ? Colors.white
                                      : Colors.white.withOpacity(0.45),
                                  shape: BoxShape.circle,
                                ),
                              ),
                            ),
                          ),
                        ),
                      if (widget.caption.trim().isNotEmpty)
                        Text(
                          widget.caption,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            color: Colors.white.withOpacity(0.90),
                            fontSize: 13,
                            height: 1.4,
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
    );
  }
}
