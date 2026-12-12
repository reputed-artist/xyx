import 'dart:io';
import '../../../core/app_export.dart';
import '../../../models/user_profile.dart';

class ProfileHeroWidget extends StatelessWidget {
  final UserProfile? profile;
  final String? localCoverPath;
  final String? localAvatarPath;
  final VoidCallback? onCoverChanged;
  final VoidCallback? onAvatarChanged;

  const ProfileHeroWidget({
    super.key,
    this.profile,
    this.localCoverPath,
    this.localAvatarPath,
    this.onCoverChanged,
    this.onAvatarChanged,
  });

  String get _displayName => profile?.displayName ?? 'Arjun Sharma';
  String get _username => profile?.username != null && profile!.username.isNotEmpty
      ? (profile!.username.startsWith('@') ? profile!.username : '@${profile!.username}')
      : '@arjun_sharma';
  String get _avatarUrl => localAvatarPath ?? (profile?.avatarUrl.isNotEmpty == true
      ? profile!.avatarUrl
      : 'https://images.pexels.com/photos/1681010/pexels-photo-1681010.jpeg');
  String get _coverUrl => localCoverPath ?? (profile?.backgroundPictureUrl.isNotEmpty == true
      ? profile!.backgroundPictureUrl
      : 'https://images.pexels.com/photos/931177/pexels-photo-931177.jpeg');
  String get _bio => profile?.bio.isNotEmpty == true ? profile!.bio : 'Living our love story one moment at a time 💕';
  String get _statusLine => profile?.statusLine.isNotEmpty == true ? profile!.statusLine : '💕 Living our love story';

  void _showFullScreenAvatar(BuildContext context) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => _FullScreenImage(
          imageUrl: _avatarUrl,
          isCover: false,
          onEdit: () {
            Navigator.pop(context);
            onAvatarChanged?.call();
          },
        ),
      ),
    );
  }

  void _showFullScreenCover(BuildContext context) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => _FullScreenImage(
          imageUrl: _coverUrl,
          isCover: true,
          onEdit: () {
            Navigator.pop(context);
            onCoverChanged?.call();
          },
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        // Cover photo + overlays
        SizedBox(
          height: 140,
          child: Stack(
            clipBehavior: Clip.none,
            children: [
              // Cover image
              Positioned.fill(
                child: CustomImageWidget(
                  imageUrl: _coverUrl,
                  width: double.infinity,
                  height: 140,
                  fit: BoxFit.cover,
                ),
              ),
              // Gradient overlay
              Positioned.fill(
                child: Container(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      colors: [Colors.transparent, Colors.black.withAlpha(77)],
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                    ),
                  ),
                ),
              ),
              // Tappable cover area (transparent, over everything)
              Positioned.fill(
                child: GestureDetector(
                  onTap: () => _showFullScreenCover(context),
                ),
              ),
              // Pen icon on cover (bottom-right)
              Positioned(
                right: 12,
                bottom: 12,
                child: GestureDetector(
                  onTap: () => onCoverChanged?.call(),
                  child: Container(
                    width: 32,
                    height: 32,
                    decoration: BoxDecoration(
                      color: Colors.black.withAlpha(120),
                      shape: BoxShape.circle,
                      border: Border.all(color: Colors.white, width: 1.5),
                    ),
                    child: const Icon(
                      Icons.edit_rounded,
                      color: Colors.white,
                      size: 16,
                    ),
                  ),
                ),
              ),
              // Avatar (overhangs bottom)
              Positioned(
                bottom: -40,
                left: 0,
                right: 0,
                child: Center(
                  child: GestureDetector(
                    onTap: () => _showFullScreenAvatar(context),
                    child: SizedBox(
                      width: 86,
                      height: 86,
                      child: Stack(
                        clipBehavior: Clip.none,
                        alignment: Alignment.center,
                        children: [
                          // White circle border + avatar
                          Container(
                            width: 86,
                            height: 86,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              color: Colors.white,
                              boxShadow: [
                                BoxShadow(
                                  color: Colors.black.withAlpha(31),
                                  blurRadius: 12,
                                  offset: const Offset(0, 4),
                                ),
                              ],
                            ),
                            padding: const EdgeInsets.all(3),
                            child: ClipOval(
                              child: CustomImageWidget(
                                imageUrl: _avatarUrl,
                                width: 80,
                                height: 80,
                                fit: BoxFit.cover,
                              ),
                            ),
                          ),
                          // Pen icon - on the white border
                          Positioned(
                            right: -2,
                            bottom: -2,
                            child: Container(
                              width: 28,
                              height: 28,
                              decoration: BoxDecoration(
                                color: Colors.black.withAlpha(120),
                                shape: BoxShape.circle,
                                border: Border.all(color: Colors.white, width: 2),
                              ),
                              child: const Icon(
                                Icons.edit_rounded,
                                color: Colors.white,
                                size: 14,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 48),
        Text(
          _displayName,
          style: const TextStyle(
            fontSize: 20,
            fontWeight: FontWeight.w700,
            color: AppTheme.textPrimary,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          _username,
          style: const TextStyle(fontSize: 13, color: AppTheme.textMuted),
        ),
        const SizedBox(height: 8),
        Text(
          _bio,
          style: const TextStyle(
            fontSize: 13,
            color: AppTheme.textSecondary,
            height: 1.5,
          ),
          textAlign: TextAlign.center,
        ),
        const SizedBox(height: 14),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          decoration: BoxDecoration(
            gradient: const LinearGradient(
              colors: [AppTheme.primary, AppTheme.secondary],
              begin: Alignment.centerLeft,
              end: Alignment.centerRight,
            ),
            borderRadius: BorderRadius.circular(20),
            boxShadow: [
              BoxShadow(
                color: AppTheme.primary.withAlpha(77),
                blurRadius: 10,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(Icons.favorite_rounded, color: Colors.white, size: 15),
              const SizedBox(width: 6),
              Text(
                '247 Days Together',
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 13,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(width: 6),
              Text(
                '· Since Aug 10, 2024',
                style: const TextStyle(
                  color: Colors.white70,
                  fontSize: 11,
                  fontWeight: FontWeight.w400,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

// Full-screen image preview with dark background
class _FullScreenImage extends StatelessWidget {
  final String imageUrl;
  final bool isCover;
  final VoidCallback onEdit;

  const _FullScreenImage({
    required this.imageUrl,
    required this.isCover,
    required this.onEdit,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      body: Stack(
        fit: StackFit.expand,
        children: [
          // Image
          Center(
            child: CustomImageWidget(
              imageUrl: imageUrl,
              fit: BoxFit.contain,
              width: double.infinity,
              height: double.infinity,
            ),
          ),
          // X close button - top right
          Positioned(
            top: MediaQuery.of(context).padding.top + 8,
            right: 12,
            child: GestureDetector(
              onTap: () => Navigator.pop(context),
              child: Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  color: Colors.white.withAlpha(40),
                  shape: BoxShape.circle,
                ),
                child: const Icon(
                  Icons.close_rounded,
                  color: Colors.white,
                  size: 24,
                ),
              ),
            ),
          ),
          // Pen edit button - top right, side by side with X
          Positioned(
            top: MediaQuery.of(context).padding.top + 8,
            right: 60,
            child: GestureDetector(
              onTap: onEdit,
              child: Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  color: Colors.white.withAlpha(40),
                  shape: BoxShape.circle,
                ),
                child: const Icon(
                  Icons.edit_rounded,
                  color: Colors.white,
                  size: 22,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
