import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../routes/app_routes.dart';
import '../../theme/app_theme.dart';
import '../../widgets/app_navigation.dart';
import './widgets/partner_connected_card_widget.dart';
import './widgets/partner_pending_requests_widget.dart';
import './widgets/partner_search_widget.dart';

class PartnerConnectionScreen extends StatefulWidget {
  const PartnerConnectionScreen({super.key});

  @override
  State<PartnerConnectionScreen> createState() =>
      _PartnerConnectionScreenState();
}

class _PartnerConnectionScreenState extends State<PartnerConnectionScreen>
    with SingleTickerProviderStateMixin {
  // TODO: Replace with [Riverpod/Bloc] for production
  int _currentNavIndex = 1;
  int _navIndex = 1;
bool _isConnected = true;
bool _hasPendingRequests = true;

  late AnimationController _entranceController;
  late Animation<double> _fadeAnim;

  @override
  void initState() {
    super.initState();
    _entranceController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 500),
    );
    _fadeAnim = CurvedAnimation(
        parent: _entranceController, curve: Curves.easeOutCubic);
    _entranceController.forward();
  }

  @override
  void dispose() {
    _entranceController.dispose();
    super.dispose();
  }

  void _onNavTap(int index) {
    if (index == 0) {
      Navigator.pushNamed(context, AppRoutes.homeScreen);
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

  bool get isTablet => MediaQuery.of(context).size.width >= 600;

  @override
  Widget build(BuildContext context) {
    SystemChrome.setSystemUIOverlayStyle(const SystemUiOverlayStyle(
      statusBarColor: Colors.transparent,
      statusBarIconBrightness: Brightness.light,
    ));

    return Scaffold(
      backgroundColor: const Color(0xFFFFF5F8),
      extendBody: true,
      body: SafeArea(
        bottom: false,
        child: FadeTransition(
          opacity: _fadeAnim,
          child: isTablet ? _buildTabletLayout() : _buildPhoneLayout(),
        ),
      ),
      bottomNavigationBar: AppNavigation(
  currentIndex: _navIndex,
  onTap: _onNavTap,
),
    );
  }

  Widget _buildPhoneLayout() {
    return CustomScrollView(
      slivers: [
        _buildAppBar(),
        SliverPadding(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 120),
          sliver: SliverList(
            delegate: SliverChildListDelegate([
              _buildSectionHeader(
                  icon: Icons.favorite_rounded,
                  label: 'Your Connection',
                  color: AppTheme.primary),
              const SizedBox(height: 12),
              if (_isConnected)
                PartnerConnectedCardWidget(
                  onDisconnect: () =>
                      setState(() => _isConnected = false),
                  onMessage: () {
                    Navigator.pushNamed(
                      context,
                      AppRoutes.chatScreen,
                    );
                  },
                )
              else
                PartnerSearchWidget(
                  onRequestSent: () {
                    setState(() => _hasPendingRequests = true);
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text('Connection request sent! 💌',
                            style: GoogleFonts.dmSans(fontSize: 13)),
                        backgroundColor: AppTheme.success,
                        behavior: SnackBarBehavior.floating,
                        shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12)),
                      ),
                    );
                  },
                ),
              const SizedBox(height: 24),
              if (_hasPendingRequests) ...[
                _buildSectionHeader(
                    icon: Icons.pending_actions_rounded,
                    label: 'Pending Requests',
                    color: AppTheme.warning),
                const SizedBox(height: 12),
                PartnerPendingRequestsWidget(
                  onAccept: (name) {
                    setState(() {
                      _isConnected = true;
                      _hasPendingRequests = false;
                    });
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text('You\'re now connected with $name! 🎉',
                            style: GoogleFonts.dmSans(fontSize: 13)),
                        backgroundColor: AppTheme.success,
                        behavior: SnackBarBehavior.floating,
                        shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12)),
                      ),
                    );
                  },
                  onDecline: () {
                    setState(() => _hasPendingRequests = false);
                  },
                ),
              ],
              const SizedBox(height: 24),
              _buildHowItWorksCard(),
            ]),
          ),
        ),
      ],
    );
  }

  Widget _buildTabletLayout() {
    return Center(
      child: SizedBox(
        width: 560,
        child: CustomScrollView(
          slivers: [
            _buildAppBar(),
            SliverPadding(
              padding: const EdgeInsets.fromLTRB(0, 8, 0, 120),
              sliver: SliverList(
                delegate: SliverChildListDelegate([
                  _buildSectionHeader(
                      icon: Icons.favorite_rounded,
                      label: 'Your Connection',
                      color: AppTheme.primary),
                  const SizedBox(height: 12),
                  if (_isConnected)
                    PartnerConnectedCardWidget(
                      onDisconnect: () =>
                          setState(() => _isConnected = false),
                      onMessage: () {
                        Navigator.pushNamed(
                          context,
                          AppRoutes.chatScreen,
                        );
                      },
                    )
                  else
                    PartnerSearchWidget(onRequestSent: () {}),
                  if (_hasPendingRequests) ...[
                    const SizedBox(height: 24),
                    _buildSectionHeader(
                        icon: Icons.pending_actions_rounded,
                        label: 'Pending Requests',
                        color: AppTheme.warning),
                    const SizedBox(height: 12),
                    PartnerPendingRequestsWidget(
                      onAccept: (name) =>
                          setState(() => _isConnected = true),
                      onDecline: () =>
                          setState(() => _hasPendingRequests = false),
                    ),
                  ],
                  const SizedBox(height: 24),
                  _buildHowItWorksCard(),
                ]),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildAppBar() {
    return SliverAppBar(
      pinned: true,
      backgroundColor: Colors.transparent,
      elevation: 0,
      scrolledUnderElevation: 0,
      automaticallyImplyLeading: false,
      expandedHeight: 64,
      flexibleSpace: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            colors: [Color(0xFFE91E8C), Color(0xFF6B2D8B)],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
        ),
        child: SafeArea(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Row(
              children: [
                IconButton(
                  icon: const Icon(Icons.arrow_back_rounded,
                      color: Colors.white),
                  onPressed: () {
                    if (Navigator.canPop(context)) {
                      Navigator.pop(context);
                    } else {
                      Navigator.pushNamedAndRemoveUntil(
                          context, AppRoutes.homeScreen, (_) => false);
                    }
                  },
                ),
                Text(
                  'Partner Connection',
                  style: GoogleFonts.dmSans(
                    fontSize: 18,
                    fontWeight: FontWeight.w700,
                    color: Colors.white,
                  ),
                ),
                const Spacer(),
                const Icon(Icons.people_rounded,
                    color: Colors.white, size: 22),
                const SizedBox(width: 8),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildSectionHeader(
      {required IconData icon,
      required String label,
      required Color color}) {
    return Row(
      children: [
        Container(
          width: 28,
          height: 28,
          decoration: BoxDecoration(
            color: color.withAlpha(31),
            borderRadius: BorderRadius.circular(8),
          ),
          child: Icon(icon, size: 16, color: color),
        ),
        const SizedBox(width: 8),
        Text(
          label,
          style: GoogleFonts.dmSans(
            fontSize: 15,
            fontWeight: FontWeight.w700,
            color: AppTheme.textPrimary,
          ),
        ),
      ],
    );
  }

  Widget _buildHowItWorksCard() {
    final steps = [
      (Icons.search_rounded, 'Search', 'Enter your partner\'s phone number'),
      (Icons.send_rounded, 'Invite', 'Send a connection request'),
      (Icons.check_circle_rounded, 'Connect',
          'Partner accepts → you\'re linked!'),
      (Icons.favorite_rounded, 'Share', 'Share timeline & heart pings'),
    ];

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: AppTheme.primary.withAlpha(18),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'How it works',
            style: GoogleFonts.dmSans(
              fontSize: 14,
              fontWeight: FontWeight.w700,
              color: AppTheme.bodyText,
            ),
          ),
          const SizedBox(height: 12),
          ...steps.asMap().entries.map((entry) {
            final i = entry.key;
            final step = entry.value;
            return Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: Row(
                children: [
                  Container(
                    width: 28,
                    height: 28,
                    decoration: BoxDecoration(
                      color: AppTheme.primary.withAlpha(26),
                      shape: BoxShape.circle,
                    ),
                    child: Center(
                      child: Text(
                        '${i + 1}',
                        style: GoogleFonts.dmSans(
                          fontSize: 12,
                          fontWeight: FontWeight.w700,
                          color: AppTheme.primary,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Icon(step.$1, size: 18, color: AppTheme.primary),
                  const SizedBox(width: 8),
                  Expanded(
                    child: RichText(
                      text: TextSpan(
                        style: GoogleFonts.dmSans(
                            fontSize: 12, color: AppTheme.bodyText),
                        children: [
                          TextSpan(
                            text: '${step.$2}  ',
                            style: const TextStyle(
                                fontWeight: FontWeight.w600),
                          ),
                          TextSpan(text: step.$3),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            );
          }),
        ],
      ),
    );
  }
}