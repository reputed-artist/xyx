//import 'package:couplemadness/models/connection_status.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../theme/app_theme.dart';
import '../../../widgets/custom_image_widget.dart';
import '../../../widgets/status_badge_widget.dart';

class PartnerPendingRequestsWidget extends StatefulWidget {
  final ValueChanged<String> onAccept;
  final VoidCallback onDecline;

  const PartnerPendingRequestsWidget({
    super.key,
    required this.onAccept,
    required this.onDecline,
  });

  @override
  State<PartnerPendingRequestsWidget> createState() =>
      _PartnerPendingRequestsWidgetState();
}

class _PartnerPendingRequestsWidgetState
    extends State<PartnerPendingRequestsWidget> {
  // TODO: Replace with [Riverpod/Bloc] for production
  static final List<Map<String, dynamic>> _requestMaps = [
    {
      'id': 'req_001',
      'name': 'Sophia Chen',
      'phone': '+1 (555) 381-9204',
      'imageUrl':
          'https://img.rocket.new/generatedImages/rocket_gen_img_1043799f0-1772896429674.png',
      'semanticLabel':
          'Young Asian woman with long dark hair smiling warmly outdoors',
      'sentTime': '5 min ago',
      'status': 'pending',
      'message': 'Hey love! Accept my request 💕',
    },
    {
      'id': 'req_002',
      'name': 'Aisha Okonkwo',
      'phone': '+1 (555) 729-3341',
      'imageUrl':
          'https://images.unsplash.com/photo-1718609256733-b1c7645735f1',
      'semanticLabel':
          'Young Black woman with natural hair and warm smile in bright sunlight',
      'sentTime': '2 hrs ago',
      'status': 'pending',
      'message': '',
    },
  ];

  late List<Map<String, dynamic>> _requests;

  @override
  void initState() {
    super.initState();
    _requests = List.from(_requestMaps);
  }

  void _acceptRequest(int index) {
    final name = _requests[index]['name'] as String;
    setState(() => _requests.removeAt(index));
    widget.onAccept(name);
  }

  void _declineRequest(int index) {
    setState(() => _requests.removeAt(index));
    if (_requests.isEmpty) widget.onDecline();
  }

  @override
  Widget build(BuildContext context) {
    if (_requests.isEmpty) {
      return Container(
        padding: const EdgeInsets.all(24),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
        ),
        child: Center(
          child: Text(
            'No pending requests',
            style: GoogleFonts.dmSans(fontSize: 13, color: AppTheme.mutedText),
          ),
        ),
      );
    }

    return Column(
      children: List.generate(_requests.length, (i) {
        return _buildRequestItem(i);
      }),
    );
  }

  Widget _buildRequestItem(int index) {
    final req = _requests[index];
    final hasImage = (req['imageUrl'] as String).isNotEmpty;

    return Dismissible(
      key: ValueKey(req['id']),
      background: _buildSwipeBackground(
        color: AppTheme.success,
        icon: Icons.check_rounded,
        label: 'Accept',
        alignment: Alignment.centerLeft,
      ),
      secondaryBackground: _buildSwipeBackground(
        color: AppTheme.error,
        icon: Icons.close_rounded,
        label: 'Decline',
        alignment: Alignment.centerRight,
      ),
      onDismissed: (direction) {
        if (direction == DismissDirection.startToEnd) {
          _acceptRequest(index);
        } else {
          _declineRequest(index);
        }
      },
      child: TweenAnimationBuilder<double>(
        tween: Tween(begin: 0, end: 1),
        duration: Duration(milliseconds: 300 + index * 80),
        curve: Curves.easeOutCubic,
        builder: (_, v, child) => Opacity(
          opacity: v,
          child: Transform.translate(
            offset: Offset(0, (1 - v) * 12),
            child: child,
          ),
        ),
        child: Container(
          margin: const EdgeInsets.only(bottom: 12),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(16),
            border: Border(left: BorderSide(color: AppTheme.warning, width: 3)),
            boxShadow: [
              BoxShadow(
                color: AppTheme.warning.withAlpha(26),
                blurRadius: 12,
                offset: const Offset(0, 4),
              ),
            ],
            gradient: LinearGradient(
              colors: [AppTheme.warning.withAlpha(10), Colors.white],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
          ),
          child: Padding(
            padding: const EdgeInsets.all(14),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    // Avatar
                    Container(
                      width: 48,
                      height: 48,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        border: Border.all(
                          color: AppTheme.primary.withAlpha(77),
                          width: 2,
                        ),
                      ),
                      child: ClipOval(
                        child: hasImage
                            ? CustomImageWidget(
                                imageUrl: req['imageUrl'] as String,
                                width: 48,
                                height: 48,
                                fit: BoxFit.cover,
                                semanticLabel: req['semanticLabel'] as String,
                              )
                            : CircleAvatar(
                                backgroundColor: AppTheme.primary.withAlpha(38),
                                child: Text(
                                  (req['name'] as String)[0],
                                  style: GoogleFonts.dmSans(
                                    fontSize: 18,
                                    fontWeight: FontWeight.w700,
                                    color: AppTheme.primary,
                                  ),
                                ),
                              ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            req['name'] as String,
                            style: GoogleFonts.dmSans(
                              fontSize: 14,
                              fontWeight: FontWeight.w700,
                              color: AppTheme.bodyText,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            req['phone'] as String,
                            style: GoogleFonts.dmSans(
                              fontSize: 12,
                              color: AppTheme.mutedText,
                            ),
                          ),
                        ],
                      ),
                    ),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        // const StatusBadgeWidget(
                        //   status: ConnectionStatus.pending,
                        // ),
                     StatusBadgeWidget(
  status: BadgeStatus.active,
  label: "Active",
),
                      const SizedBox(height: 4),
                      Text(
                        req['sentTime'] as String,
                        style: GoogleFonts.dmSans(
                          fontSize: 10,
                          color: AppTheme.mutedText,
                        ),
                      ),
                      ],
                    ),
                  ],
                ),

                // Message if present
                if ((req['message'] as String).isNotEmpty) ...[
                  const SizedBox(height: 10),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 8,
                    ),
                    decoration: BoxDecoration(
                      color: AppTheme.primary.withAlpha(15),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Row(
                      children: [
                        Icon(
                          Icons.format_quote_rounded,
                          size: 14,
                          color: AppTheme.primary.withAlpha(153),
                        ),
                        const SizedBox(width: 6),
                        Expanded(
                          child: Text(
                            req['message'] as String,
                            style: GoogleFonts.dmSans(
                              fontSize: 12,
                              color: AppTheme.bodyText,
                              fontStyle: FontStyle.italic,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],

                const SizedBox(height: 12),

                // Swipe hint + action buttons
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        '← Swipe to accept or decline',
                        style: GoogleFonts.dmSans(
                          fontSize: 10,
                          color: AppTheme.mutedText,
                          fontStyle: FontStyle.italic,
                        ),
                      ),
                    ),
                    // Decline button
                    GestureDetector(
                      onTap: () => _declineRequest(index),
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 14,
                          vertical: 7,
                        ),
                        decoration: BoxDecoration(
                          color: AppTheme.error.withAlpha(20),
                          borderRadius: BorderRadius.circular(20),
                          border: Border.all(
                            color: AppTheme.error.withAlpha(64),
                          ),
                        ),
                        child: Text(
                          'Decline',
                          style: GoogleFonts.dmSans(
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                            color: AppTheme.error,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    // Accept button
                    GestureDetector(
                      onTap: () => _acceptRequest(index),
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 14,
                          vertical: 7,
                        ),
                        decoration: BoxDecoration(
                          color: AppTheme.success,
                          borderRadius: BorderRadius.circular(20),
                          boxShadow: [
                            BoxShadow(
                              color: AppTheme.success.withAlpha(77),
                              blurRadius: 8,
                              offset: const Offset(0, 3),
                            ),
                          ],
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const Icon(
                              Icons.favorite_rounded,
                              color: Colors.white,
                              size: 13,
                            ),
                            const SizedBox(width: 5),
                            Text(
                              'Accept',
                              style: GoogleFonts.dmSans(
                                fontSize: 12,
                                fontWeight: FontWeight.w600,
                                color: Colors.white,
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
          ),
        ),
      ),
    );
  }

  Widget _buildSwipeBackground({
    required Color color,
    required IconData icon,
    required String label,
    required Alignment alignment,
  }) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(16),
      ),
      alignment: alignment,
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (alignment == Alignment.centerLeft) ...[
            Icon(icon, color: Colors.white, size: 20),
            const SizedBox(width: 6),
            Text(
              label,
              style: GoogleFonts.dmSans(
                color: Colors.white,
                fontWeight: FontWeight.w600,
                fontSize: 13,
              ),
            ),
          ] else ...[
            Text(
              label,
              style: GoogleFonts.dmSans(
                color: Colors.white,
                fontWeight: FontWeight.w600,
                fontSize: 13,
              ),
            ),
            const SizedBox(width: 6),
            Icon(icon, color: Colors.white, size: 20),
          ],
        ],
      ),
    );
  }
}
