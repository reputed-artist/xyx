import 'dart:async';
import 'package:flutter/services.dart';

import '../../core/app_export.dart';
import './widgets/activity_strip_widget.dart';
import './widgets/add_moment_sheet_widget.dart';
import './widgets/heart_fab_widget.dart';
import './widgets/home_app_bar_widget.dart';
import './widgets/timeline_feed_widget.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> with TickerProviderStateMixin {
  // TODO: Replace with Riverpod/Bloc for production
  int _currentNavIndex = 0;
  bool _isLoading = true;
  bool _heartAnimating = false;
  bool _showHeartConfirmation = false;
  int _notifCount = 2;
  int _dailyHeartCount = 0;
  String? _lastHeartDate;

  late AnimationController _feedEntranceController;
  Timer? _heartHideTimer;

  @override
  void initState() {
    super.initState();
    _feedEntranceController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 600),
    );
    _lastHeartDate = DateTime.now().toIso8601String().substring(0, 10);
    _dailyHeartCount = 0;
    Future.microtask(() async {
      await Future.delayed(const Duration(milliseconds: 800));
      if (mounted) {
        setState(() => _isLoading = false);
        _feedEntranceController.forward();
      }
    });
  }

  @override
  void dispose() {
    _feedEntranceController.dispose();
    _heartHideTimer?.cancel();
    super.dispose();
  }

  void _hideHeartConfirmation() {
    if (!mounted) return;
    setState(() => _showHeartConfirmation = false);
  }

  void _resetHeartHideTimer() {
    _heartHideTimer?.cancel();
    _heartHideTimer = Timer(const Duration(seconds: 3), _hideHeartConfirmation);
  }

  void _onNavTap(int index) {
    if (index == 1) {
      Navigator.pushNamed(context, AppRoutes.partnerConnectionScreen);
      return;
    }
    if (index == 2) {
      Navigator.pushNamed(
        context,
        AppRoutes.chatScreen,
        arguments: {
          'partnerName': 'Priya Nair',
          'partnerImageUrl': 'https://images.unsplash.com/photo-1669199818951-027e0ce04ef8',
        },
      );
      return;
    }
    if (index == 3) {
      Navigator.pushNamed(context, AppRoutes.profileScreen);
      return;
    }
    setState(() => _currentNavIndex = index);
  }

  void _onHeartTap() {
    HapticFeedback.mediumImpact();

    // Check if date changed — reset counter for new day
    final today = DateTime.now().toIso8601String().substring(0, 10);
    if (_lastHeartDate != today) {
      _lastHeartDate = today;
      _dailyHeartCount = 0;
    }

    // Increment locally (session-only, no Supabase call)
    final newCount = _dailyHeartCount + 1;
    setState(() {
      _dailyHeartCount = newCount;
      _heartAnimating = true;
      _showHeartConfirmation = true;
    });

    // Reset heart animating after animation duration
    Future.delayed(const Duration(milliseconds: 900), () {
      if (mounted) setState(() => _heartAnimating = false);
    });

    // Keep the confirmation visible while the user keeps tapping.
    _resetHeartHideTimer();
  }

  void _onAddMoment() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => const AddMomentSheetWidget(),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isTablet = MediaQuery.of(context).size.width >= 600;

    return Scaffold(
      backgroundColor: AppTheme.background,
      extendBodyBehindAppBar: false,
      appBar: HomeAppBarWidget(
        notifCount: _notifCount,
        onNotifTap: () {
          Navigator.pushNamed(context, AppRoutes.notificationScreen);
          setState(() => _notifCount = 0);
        },
        onAddMoment: _onAddMoment,
      ),
      body: SafeArea(
        top: false,
        child: Stack(
          children: [
            isTablet ? _buildTabletLayout() : _buildPhoneLayout(),
            if (_showHeartConfirmation) _buildHeartConfirmation(),
          ],
        ),
      ),
      bottomNavigationBar: AppNavigation(
        currentIndex: _currentNavIndex,
        onTap: _onNavTap,
      ),
      floatingActionButton: HeartFabWidget(
        isAnimating: _heartAnimating,
        onTap: _onHeartTap,
      ),
      floatingActionButtonLocation: const _LowerEndFloatFabLocation(),
    );
  }

  Widget _buildPhoneLayout() {
    return Column(
      children: [
        ActivityStripWidget(
          onSeeAll: () {
            Navigator.pushNamed(context, AppRoutes.todaysPlansScreen);
          },
        ),
        Expanded(
          child: _isLoading
              ? const TimelineSkeletonWidget()
              : TimelineFeedWidget(entranceController: _feedEntranceController),
        ),
      ],
    );
  }

  Widget _buildTabletLayout() {
    return Row(
      children: [
        AppNavigation(currentIndex: _currentNavIndex, onTap: _onNavTap),
        Expanded(
          child: Column(
            children: [
              ActivityStripWidget(
                onSeeAll: () {
                  Navigator.pushNamed(context, AppRoutes.todaysPlansScreen);
                },
              ),
              Expanded(
                child: _isLoading
                    ? const TimelineSkeletonWidget()
                    : TimelineFeedWidget(
                        entranceController: _feedEntranceController,
                        isTablet: true,
                      ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildHeartConfirmation() {
    return Positioned(
      left: 16,
      right: 16,
      bottom: 120,
      child: Material(
        color: Colors.transparent,
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          decoration: BoxDecoration(
            color: AppTheme.primary,
            borderRadius: BorderRadius.circular(16),
            boxShadow: [
              BoxShadow(
                color: AppTheme.primary.withOpacity(0.2),
                blurRadius: 16,
                offset: const Offset(0, 6),
              ),
            ],
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(Icons.favorite_rounded, color: Colors.white, size: 18),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  '💌 Heart Count $_dailyHeartCount times sent to Priya!',
                  style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w600),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _LowerEndFloatFabLocation extends FloatingActionButtonLocation {
  const _LowerEndFloatFabLocation();

  @override
  Offset getOffset(ScaffoldPrelayoutGeometry scaffoldGeometry) {
    final fabSize = scaffoldGeometry.floatingActionButtonSize ?? const Size(56, 56);
    final right = 16.0;
    final navHeight = 64.0;
    final navBottomPadding = 10.0;
    final gapToNav = 4.0;
    final dx = scaffoldGeometry.scaffoldSize.width - fabSize.width - right;
    final dy = scaffoldGeometry.scaffoldSize.height - fabSize.height - navHeight - scaffoldGeometry.minInsets.bottom - navBottomPadding - gapToNav;
    return Offset(dx, dy);
  }
}
