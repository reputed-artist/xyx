import 'package:flutter/material.dart';
import 'dart:math' as math;
import '../../../theme/app_theme.dart';

class AuthLogoWidget extends StatefulWidget {
  const AuthLogoWidget({super.key});

  @override
  State<AuthLogoWidget> createState() => _AuthLogoWidgetState();
}

class _AuthLogoWidgetState extends State<AuthLogoWidget>
    with SingleTickerProviderStateMixin {
  late AnimationController _blobController;

  @override
  void initState() {
    super.initState();
    _blobController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 3000),
    )..repeat(reverse: true);
  }

  @override
  void dispose() {
    _blobController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        AnimatedBuilder(
          animation: _blobController,
          builder: (context, child) {
            return SizedBox(
              width: 120,
              height: 120,
              child: CustomPaint(
                painter: _BlobPainter(
                  progress: _blobController.value,
                  color: AppTheme.primary,
                ),
                child: Center(
                  child: Icon(
                    Icons.favorite_rounded,
                    color: Colors.white,
                    size: 48,
                  ),
                ),
              ),
            );
          },
        ),
        const SizedBox(height: 16),
        const Text(
          'CoupleMadness',
          style: TextStyle(
            fontSize: 26,
            fontWeight: FontWeight.w800,
            color: AppTheme.textPrimary,
            letterSpacing: -0.5,
          ),
        ),
        const SizedBox(height: 6),
        const Text(
          'Your shared love story, every day',
          style: TextStyle(
            fontSize: 14,
            color: AppTheme.textSecondary,
            fontWeight: FontWeight.w400,
          ),
        ),
      ],
    );
  }
}

class _BlobPainter extends CustomPainter {
  final double progress;
  final Color color;

  _BlobPainter({required this.progress, required this.color});

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()..color = color;
    final cx = size.width / 2;
    final cy = size.height / 2;
    final baseR = size.width * 0.42;

    final path = Path();
    final points = 8;
    for (int i = 0; i <= points * 10; i++) {
      final angle = (i / (points * 10)) * 2 * math.pi;
      final noise =
          math.sin(angle * 3 + progress * 2 * math.pi) * 0.12 +
          math.cos(angle * 2 + progress * math.pi) * 0.08;
      final r = baseR * (1 + noise);
      final x = cx + r * math.cos(angle);
      final y = cy + r * math.sin(angle);
      if (i == 0) {
        path.moveTo(x, y);
      } else {
        path.lineTo(x, y);
      }
    }
    path.close();
    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(_BlobPainter old) => old.progress != progress;
}
