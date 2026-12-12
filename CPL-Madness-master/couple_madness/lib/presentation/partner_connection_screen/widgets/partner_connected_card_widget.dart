//import 'package:couplemadness/models/connection_status.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../theme/app_theme.dart';
import '../../../widgets/custom_image_widget.dart';
import '../../../widgets/status_badge_widget.dart';


class PartnerConnectedCardWidget extends StatefulWidget {
  final VoidCallback onDisconnect;
  final VoidCallback onMessage;

  const PartnerConnectedCardWidget({
    super.key,
    required this.onDisconnect,
    required this.onMessage,
  });

  @override
  State<PartnerConnectedCardWidget> createState() =>
      _PartnerConnectedCardWidgetState();
}

class _PartnerConnectedCardWidgetState extends State<PartnerConnectedCardWidget>
    with SingleTickerProviderStateMixin {
  late AnimationController _pulseController;
  late Animation<double> _pulseAnimation;

  // TODO: Replace with [Riverpod/Bloc] for production
  static const _partner = {
    'name': 'Sophia Chen',
    'phone': '+1 (555) 381-9204',
    'imageUrl':
        'https://img.rocket.new/generatedImages/rocket_gen_img_1043799f0-1772896429674.png',
    'semanticLabel':
        'Young Asian woman with long dark hair smiling warmly outdoors',
    'connectedSince': 'March 3, 2025',
    'daysTogether': 247,
    'totalHeartPings': 1842,
    'activitiesCompleted': 38,
  };

  @override
  void initState() {
    super.initState();
    _pulseController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1400),
    )..repeat(reverse: true);
    _pulseAnimation = Tween<double>(begin: 0.95, end: 1.05).animate(
      CurvedAnimation(parent: _pulseController, curve: Curves.easeInOut),
    );
  }

  @override
  void dispose() {
    _pulseController.dispose();
    super.dispose();
  }

  void _confirmDisconnect() {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: Row(
          children: [
            const Icon(
              Icons.heart_broken_rounded,
              color: AppTheme.error,
              size: 22,
            ),
            const SizedBox(width: 8),
            Text(
              'Disconnect?',
              style: GoogleFonts.dmSans(
                fontSize: 17,
                fontWeight: FontWeight.w700,
              ),
            ),
          ],
        ),
        content: Text(
          'This will remove your connection with ${_partner['name']}. Your shared timeline will no longer be accessible.',
          style: GoogleFonts.dmSans(fontSize: 13, height: 1.5),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text(
              'Cancel',
              style: GoogleFonts.dmSans(
                color: AppTheme.mutedText,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
          TextButton(
            onPressed: () {
              Navigator.pop(context);
              widget.onDisconnect();
            },
            child: Text(
              'Disconnect',
              style: GoogleFonts.dmSans(
                color: AppTheme.error,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(20),
        gradient: const LinearGradient(
          colors: [Color(0xFFFFE0EE), Color(0xFFEDD6FF)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        boxShadow: [
          BoxShadow(
            color: AppTheme.primary.withAlpha(46),
            blurRadius: 20,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            // Heart connector visual
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                _buildAvatarColumn(
                  initial: 'M',
                  label: 'You',
                  color: AppTheme.secondary,
                  imageUrl: '',
                  semanticLabel: '',
                ),
                Expanded(
                  child: Column(
                    children: [
                      AnimatedBuilder(
                        animation: _pulseAnimation,
                        builder: (_, child) => Transform.scale(
                          scale: _pulseAnimation.value,
                          child: child,
                        ),
                        child: Container(
                          padding: const EdgeInsets.all(10),
                          decoration: BoxDecoration(
                            color: Colors.white,
                            shape: BoxShape.circle,
                            boxShadow: [
                              BoxShadow(
                                color: AppTheme.primary.withAlpha(77),
                                blurRadius: 14,
                                spreadRadius: 2,
                              ),
                            ],
                          ),
                          child: const Icon(
                            Icons.favorite_rounded,
                            color: AppTheme.primary,
                            size: 28,
                          ),
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        '${_partner['daysTogether']} days',
                        style: GoogleFonts.dmSans(
                          fontSize: 11,
                          fontWeight: FontWeight.w700,
                          color: AppTheme.primary,
                        ),
                      ),
                    ],
                  ),
                ),
                _buildAvatarColumn(
                  initial: 'S',
                  label: _partner['name'] as String,
                  color: AppTheme.primary,
                  imageUrl: _partner['imageUrl'] as String,
                  semanticLabel: _partner['semanticLabel'] as String,
                ),
              ],
            ),

            const SizedBox(height: 16),

            // Status badge
            // const StatusBadgeWidget(status: ConnectionStatus.connected),
            StatusBadgeWidget(
  status: BadgeStatus.active,
  label: "Active",
),
            const SizedBox(height: 4),
            Text(
              'Connected since ${_partner['connectedSince']}',
              style: GoogleFonts.dmSans(
                fontSize: 11,
                color: AppTheme.mutedText,
              ),
            ),

            const SizedBox(height: 16),

            // Stats row
            Container(
              padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 8),
              decoration: BoxDecoration(
                color: Colors.white.withAlpha(179),
                borderRadius: BorderRadius.circular(14),
              ),
              child: Row(
                children: [
                  _buildStat(
                    icon: Icons.favorite_rounded,
                    value: '${_partner['totalHeartPings']}',
                    label: 'Total Pings',
                    color: AppTheme.heartAccent,
                  ),
                  _buildStatDivider(),
                  _buildStat(
                    icon: Icons.local_activity_rounded,
                    value: '${_partner['activitiesCompleted']}',
                    label: 'Activities',
                    color: AppTheme.secondary,
                  ),
                  _buildStatDivider(),
                  _buildStat(
                    icon: Icons.calendar_today_rounded,
                    value: '${_partner['daysTogether']}',
                    label: 'Days Together',
                    color: AppTheme.primary,
                  ),
                ],
              ),
            ),

            const SizedBox(height: 14),

            // Message and Disconnect buttons
            Row(
              children: [
                // Message button
                Expanded(
                  child: GestureDetector(
                    onTap: widget.onMessage,
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 10,
                      ),
                      decoration: BoxDecoration(
                        color: AppTheme.primary.withAlpha(77),
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(
                          color: AppTheme.primary.withAlpha(128),
                        ),
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(
                            Icons.message_rounded,
                            size: 16,
                            color: AppTheme.primary,
                          ),
                          const SizedBox(width: 6),
                          Text(
                            'Message',
                            style: GoogleFonts.dmSans(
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
                const SizedBox(width: 10),
                // Disconnect button
                Expanded(
                  child: GestureDetector(
                    onTap: _confirmDisconnect,
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 10,
                      ),
                      decoration: BoxDecoration(
                        color: AppTheme.error.withAlpha(20),
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(color: AppTheme.error.withAlpha(64)),
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(
                            Icons.heart_broken_rounded,
                            size: 16,
                            color: AppTheme.error,
                          ),
                          const SizedBox(width: 6),
                          Text(
                            'Disconnect',
                            style: GoogleFonts.dmSans(
                              fontSize: 12,
                              fontWeight: FontWeight.w600,
                              color: AppTheme.error,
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
    );
  }

  Widget _buildAvatarColumn({
    required String initial,
    required String label,
    required Color color,
    required String imageUrl,
    required String semanticLabel,
  }) {
    final hasImage = imageUrl.isNotEmpty;
    return Column(
      children: [
        Container(
          width: 56,
          height: 56,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            border: Border.all(color: color, width: 2.5),
            boxShadow: [
              BoxShadow(
                color: color.withAlpha(64),
                blurRadius: 10,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          child: ClipOval(
            child: hasImage
                ? CustomImageWidget(
                    imageUrl: imageUrl,
                    width: 56,
                    height: 56,
                    fit: BoxFit.cover,
                    semanticLabel: semanticLabel,
                  )
                : CircleAvatar(
                    backgroundColor: color.withAlpha(38),
                    child: Text(
                      initial,
                      style: GoogleFonts.dmSans(
                        fontSize: 20,
                        fontWeight: FontWeight.w700,
                        color: color,
                      ),
                    ),
                  ),
          ),
        ),
        const SizedBox(height: 6),
        SizedBox(
          width: 72,
          child: Text(
            label,
            style: GoogleFonts.dmSans(
              fontSize: 11,
              fontWeight: FontWeight.w600,
              color: AppTheme.bodyText,
            ),
            textAlign: TextAlign.center,
            overflow: TextOverflow.ellipsis,
          ),
        ),
      ],
    );
  }

  Widget _buildStat({
    required IconData icon,
    required String value,
    required String label,
    required Color color,
  }) {
    return Expanded(
      child: Column(
        children: [
          Icon(icon, size: 16, color: color),
          const SizedBox(height: 3),
          Text(
            value,
            style: GoogleFonts.dmSans(
              fontSize: 14,
              fontWeight: FontWeight.w700,
              color: AppTheme.bodyText,
            ),
          ),
          Text(
            label,
            style: GoogleFonts.dmSans(
              fontSize: 10,
              color: AppTheme.mutedText,
              fontWeight: FontWeight.w500,
            ),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }

  Widget _buildStatDivider() {
    return Container(
      width: 1,
      height: 36,
      color: AppTheme.primary.withAlpha(31),
    );
  }
}
