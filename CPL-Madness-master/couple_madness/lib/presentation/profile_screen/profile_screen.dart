import 'dart:io';
import 'package:image_picker/image_picker.dart';
import '../../core/app_export.dart';
import '../../models/user_profile.dart';
import '../../services/supabase_service.dart';
import './widgets/partner_connection_widget.dart';
import './widgets/profile_hero_widget.dart';
import './widgets/profile_settings_widget.dart';
import './widgets/profile_stats_widget.dart';
import './widgets/suggested_activities_widget.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  // TODO: Replace with Riverpod/Bloc for production
  int _currentNavIndex = 3;
  bool _isPartnerConnected = true;
  UserProfile? _userProfile;
  bool _isLoadingProfile = true;
  final ImagePicker _picker = ImagePicker();
  String? _localCoverPath;
  String? _localAvatarPath;

  void _onNavTap(int index) {
    if (index == 0) {
      Navigator.pushNamed(context, AppRoutes.homeScreen);
      return;
    }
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
      setState(() => _currentNavIndex = index);
      return;
    }
    setState(() => _currentNavIndex = index);
  }

  void _onMessagePartner() {
    Navigator.pushNamed(
      context,
      AppRoutes.chatScreen,
      arguments: {
        'partnerName': 'Priya Nair',
        'partnerImageUrl': 'https://images.unsplash.com/photo-1669199818951-027e0ce04ef8',
      },
    );
  }

  void _onConnectPartner() {
    // TODO: Replace with Riverpod/Bloc for production
    _showConnectSheet();
  }

  void _showConnectSheet() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => _ConnectPartnerSheet(
        onConnected: () {
          setState(() => _isPartnerConnected = true);
          Navigator.pop(context);
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: const Text(
                '🎉 Partner connected! Your timeline is now shared.',
              ),
              backgroundColor: AppTheme.success,
              behavior: SnackBarBehavior.floating,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
              margin: const EdgeInsets.fromLTRB(16, 0, 16, 16),
            ),
          );
        },
      ),
    );
  }

  Future<void> _pickImage({required bool isCover}) async {
    final XFile? pickedFile = await _picker.pickImage(
      source: ImageSource.gallery,
      imageQuality: 85,
      maxWidth: 1200,
      maxHeight: 1200,
    );
    if (pickedFile != null) {
      setState(() {
        if (isCover) {
          _localCoverPath = pickedFile.path;
        } else {
          _localAvatarPath = pickedFile.path;
        }
      });
    }
  }

  Future<void> _takePhoto({required bool isCover}) async {
    final XFile? pickedFile = await _picker.pickImage(
      source: ImageSource.camera,
      imageQuality: 85,
      maxWidth: 1200,
      maxHeight: 1200,
    );
    if (pickedFile != null) {
      setState(() {
        if (isCover) {
          _localCoverPath = pickedFile.path;
        } else {
          _localAvatarPath = pickedFile.path;
        }
      });
    }
  }

  void _showEditChoice() {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (ctx) => Container(
        decoration: const BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
        ),
        padding: const EdgeInsets.symmetric(vertical: 24, horizontal: 24),
        child: SafeArea(
          top: false,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 36,
                height: 4,
                decoration: BoxDecoration(
                  color: Colors.grey[300],
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
              const SizedBox(height: 20),
              const Text(
                'Edit Profile',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w700,
                  color: AppTheme.textPrimary,
                ),
              ),
              const SizedBox(height: 24),
              _buildOption(
                icon: Icons.wallpaper_rounded,
                label: 'Change Wallpaper',
                onTap: () {
                  Navigator.pop(ctx);
                  _showEditOptions(isCover: true);
                },
              ),
              const SizedBox(height: 12),
              _buildOption(
                icon: Icons.camera_alt_rounded,
                label: 'Change Profile Photo',
                onTap: () {
                  Navigator.pop(ctx);
                  _showEditOptions(isCover: false);
                },
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _showEditOptions({required bool isCover}) {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (ctx) => Container(
        decoration: const BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
        ),
        padding: const EdgeInsets.symmetric(vertical: 24, horizontal: 24),
        child: SafeArea(
          top: false,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 36,
                height: 4,
                decoration: BoxDecoration(
                  color: Colors.grey[300],
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
              const SizedBox(height: 20),
              Text(
                isCover ? 'Change Wallpaper' : 'Change Profile Photo',
                style: const TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w700,
                  color: AppTheme.textPrimary,
                ),
              ),
              const SizedBox(height: 24),
              _buildOption(
                icon: Icons.photo_library_outlined,
                label: 'Choose from Gallery',
                onTap: () {
                  Navigator.pop(ctx);
                  _pickImage(isCover: isCover);
                },
              ),
              const SizedBox(height: 12),
              _buildOption(
                icon: Icons.camera_alt_outlined,
                label: 'Take a Photo',
                onTap: () {
                  Navigator.pop(ctx);
                  _takePhoto(isCover: isCover);
                },
              ),
              const SizedBox(height: 12),
              _buildOption(
                icon: Icons.delete_outline_rounded,
                label: isCover ? 'Remove Wallpaper' : 'Remove Photo',
                color: AppTheme.error,
                onTap: () {
                  Navigator.pop(ctx);
                  setState(() {
                    if (isCover) {
                      _localCoverPath = null;
                    } else {
                      _localAvatarPath = null;
                    }
                  });
                },
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildOption({
    required IconData icon,
    required String label,
    required VoidCallback onTap,
    Color? color,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(14),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        decoration: BoxDecoration(
          color: (color ?? AppTheme.primary).withAlpha(13),
          borderRadius: BorderRadius.circular(14),
        ),
        child: Row(
          children: [
            Icon(icon, color: color ?? AppTheme.primary, size: 22),
            const SizedBox(width: 14),
            Text(
              label,
              style: TextStyle(
                fontSize: 15,
                fontWeight: FontWeight.w600,
                color: color ?? AppTheme.textPrimary,
              ),
            ),
          ],
        ),
      ),
    );
  }

  @override
  void initState() {
    super.initState();
    _loadProfile();
  }

  Future<void> _loadProfile() async {
    final profile = await SupabaseService.instance.getCurrentProfile();
    if (mounted) {
      setState(() {
        _userProfile = profile;
        _isLoadingProfile = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final isTablet = MediaQuery.of(context).size.width >= 600;

    return Scaffold(
      backgroundColor: AppTheme.background,
      appBar: _buildAppBar(),
      body: SafeArea(
        top: false,
        child: isTablet ? _buildTabletLayout() : _buildPhoneLayout(),
      ),
      bottomNavigationBar: AppNavigation(
        currentIndex: _currentNavIndex,
        onTap: _onNavTap,
      ),
    );
  }

  PreferredSizeWidget _buildAppBar() {
    return PreferredSize(
      preferredSize: const Size.fromHeight(kToolbarHeight),
      child: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            colors: [AppTheme.primary, AppTheme.primaryDark],
            begin: Alignment.centerLeft,
            end: Alignment.centerRight,
          ),
        ),
        child: SafeArea(
          bottom: false,
          child: SizedBox(
            height: kToolbarHeight,
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Row(
                children: [
                  const Text(
                    'My Profile',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 18,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const Spacer(),
                  IconButton(
                    onPressed: () {},
                    icon: const Icon(
                      Icons.settings_outlined,
                      color: Colors.white,
                      size: 22,
                    ),
                    padding: EdgeInsets.zero,
                    constraints: const BoxConstraints(
                      minWidth: 36,
                      minHeight: 36,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildPhoneLayout() {
    return SingleChildScrollView(
      padding: const EdgeInsets.only(bottom: 100),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (_isLoadingProfile)
            const Padding(
              padding: EdgeInsets.symmetric(vertical: 40),
              child: Center(child: CircularProgressIndicator()),
            )
          else
            ProfileHeroWidget(
              profile: _userProfile,
              localCoverPath: _localCoverPath,
              localAvatarPath: _localAvatarPath,
              onCoverChanged: () => _showEditOptions(isCover: true),
              onAvatarChanged: () => _showEditOptions(isCover: false),
            ),
          const SizedBox(height: 16),
          ProfileStatsWidget(),
          const SizedBox(height: 16),
          PartnerConnectionWidget(
            isConnected: _isPartnerConnected,
            onConnect: _onConnectPartner,
            onMessageTap: _onMessagePartner,
          ),
          const SizedBox(height: 16),
          SuggestedActivitiesWidget(),
          const SizedBox(height: 16),
          ProfileSettingsWidget(
            onLogout: () {
              Navigator.pushNamedAndRemoveUntil(
                context,
                AppRoutes.signUpLoginScreen,
                (route) => false,
              );
            },
          ),
        ],
      ),
    );
  }

  Widget _buildTabletLayout() {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(
          flex: 5,
          child: SingleChildScrollView(
            padding: const EdgeInsets.only(bottom: 100),
            child: Column(
              children: [
          if (_isLoadingProfile)
            const Padding(
              padding: EdgeInsets.symmetric(vertical: 40),
              child: Center(child: CircularProgressIndicator()),
            )
          else
            ProfileHeroWidget(
              profile: _userProfile,
              localCoverPath: _localCoverPath,
              localAvatarPath: _localAvatarPath,
              onCoverChanged: () => _showEditOptions(isCover: true),
              onAvatarChanged: () => _showEditOptions(isCover: false),
            ),
                const SizedBox(height: 16),
                ProfileStatsWidget(),
                const SizedBox(height: 16),
                PartnerConnectionWidget(
                  isConnected: _isPartnerConnected,
                  onConnect: _onConnectPartner,
                  onMessageTap: _onMessagePartner,
                ),
              ],
            ),
          ),
        ),
        Expanded(
          flex: 5,
          child: SingleChildScrollView(
            padding: const EdgeInsets.only(bottom: 100),
            child: Column(
              children: [
                SuggestedActivitiesWidget(),
                const SizedBox(height: 16),
                ProfileSettingsWidget(
                  onLogout: () {
                    Navigator.pushNamedAndRemoveUntil(
                      context,
                      AppRoutes.signUpLoginScreen,
                      (route) => false,
                    );
                  },
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

class _ConnectPartnerSheet extends StatefulWidget {
  final VoidCallback onConnected;

  const _ConnectPartnerSheet({required this.onConnected});

  @override
  State<_ConnectPartnerSheet> createState() => _ConnectPartnerSheetState();
}

class _ConnectPartnerSheetState extends State<_ConnectPartnerSheet> {
  final _codeController = TextEditingController();
  bool _isConnecting = false;

  @override
  void dispose() {
    _codeController.dispose();
    super.dispose();
  }

  Future<void> _connect() async {
    if (_codeController.text.trim().isEmpty) return;
    // TODO: Replace with real partner connection logic for production
    setState(() => _isConnecting = true);
    await Future.delayed(const Duration(milliseconds: 1200));
    if (mounted) {
      setState(() => _isConnecting = false);
      widget.onConnected();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      padding: EdgeInsets.only(
        bottom: MediaQuery.of(context).viewInsets.bottom,
      ),
      child: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 36,
                height: 4,
                decoration: BoxDecoration(
                  color: Colors.grey[300],
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
              const SizedBox(height: 20),
              Container(
                width: 64,
                height: 64,
                decoration: BoxDecoration(
                  color: AppTheme.primary.withAlpha(26),
                  shape: BoxShape.circle,
                ),
                child: const Icon(
                  Icons.favorite_rounded,
                  color: AppTheme.primary,
                  size: 32,
                ),
              ),
              const SizedBox(height: 16),
              const Text(
                'Connect with Your Partner',
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.w700,
                  color: AppTheme.textPrimary,
                ),
              ),
              const SizedBox(height: 8),
              const Text(
                'Enter your partner\'s invite code to link your timelines and start sharing moments together.',
                style: TextStyle(
                  fontSize: 13,
                  color: AppTheme.textSecondary,
                  height: 1.5,
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 24),
              // Your code card
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: AppTheme.surfaceVariant,
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: const [
                          Text(
                            'Your invite code',
                            style: TextStyle(
                              fontSize: 11,
                              color: AppTheme.textMuted,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                          SizedBox(height: 4),
                          Text(
                            'ARJUN-7842',
                            style: TextStyle(
                              fontSize: 20,
                              fontWeight: FontWeight.w800,
                              color: AppTheme.primary,
                              letterSpacing: 1,
                            ),
                          ),
                        ],
                      ),
                    ),
                    IconButton(
                      onPressed: () {},
                      icon: const Icon(
                        Icons.share_rounded,
                        color: AppTheme.primary,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _codeController,
                textCapitalization: TextCapitalization.characters,
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w700,
                  letterSpacing: 1.5,
                ),
                decoration: InputDecoration(
                  labelText: 'Partner\'s invite code',
                  hintText: 'e.g. PRIYA-1234',
                  prefixIcon: const Icon(
                    Icons.link_rounded,
                    color: AppTheme.textMuted,
                  ),
                  filled: true,
                  fillColor: const Color(0xFFFAFAFA),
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
                    borderSide: const BorderSide(
                      color: AppTheme.primary,
                      width: 2,
                    ),
                  ),
                  contentPadding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 14,
                  ),
                ),
              ),
              const SizedBox(height: 20),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: _isConnecting ? null : _connect,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppTheme.primary,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(vertical: 15),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                    elevation: 0,
                  ),
                  child: _isConnecting
                      ? const SizedBox(
                          width: 22,
                          height: 22,
                          child: CircularProgressIndicator(
                            color: Colors.white,
                            strokeWidth: 2.5,
                          ),
                        )
                      : const Text(
                          'Connect Partner',
                          style: TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}