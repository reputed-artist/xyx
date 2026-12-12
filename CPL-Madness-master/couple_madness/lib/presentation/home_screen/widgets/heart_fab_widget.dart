import 'package:flutter/material.dart';
import '../../../theme/app_theme.dart';

class HeartFabWidget extends StatefulWidget {
  final bool isAnimating;
  final VoidCallback onTap;

  const HeartFabWidget({
    super.key,
    required this.isAnimating,
    required this.onTap,
  });

  @override
  State<HeartFabWidget> createState() => _HeartFabWidgetState();
}

class _HeartFabWidgetState extends State<HeartFabWidget>
    with TickerProviderStateMixin {
  late AnimationController _pulseController;
  late Animation<double> _wave1Size;
  late Animation<double> _wave1Opacity;
  late Animation<double> _wave2Size;
  late Animation<double> _wave2Opacity;

  @override
  void initState() {
    super.initState();
    _pulseController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 900),
    );
    _wave1Size = Tween<double>(
      begin: 56.0,
      end: 110.0,
    ).animate(CurvedAnimation(parent: _pulseController, curve: const Interval(0.0, 0.85, curve: Curves.easeOut)));
    _wave1Opacity = Tween<double>(
      begin: 0.28,
      end: 0.0,
    ).animate(CurvedAnimation(parent: _pulseController, curve: const Interval(0.0, 0.75, curve: Curves.easeOut)));
    _wave2Size = Tween<double>(
      begin: 56.0,
      end: 130.0,
    ).animate(CurvedAnimation(parent: _pulseController, curve: const Interval(0.2, 1.0, curve: Curves.easeOut)));
    _wave2Opacity = Tween<double>(
      begin: 0.22,
      end: 0.0,
    ).animate(CurvedAnimation(parent: _pulseController, curve: const Interval(0.2, 1.0, curve: Curves.easeOut)));
  }

  @override
  void didUpdateWidget(HeartFabWidget oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.isAnimating && !oldWidget.isAnimating) {
      _pulseController.forward(from: 0);
    }
  }

  @override
  void dispose() {
    _pulseController.dispose();
    super.dispose();
  }

  void _handleTap() {
    _pulseController.forward(from: 0);
    widget.onTap();
  }

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 130,
      height: 130,
      child: AnimatedBuilder(
        animation: _pulseController,
        builder: (context, child) {
          return Stack(
            alignment: Alignment.center,
            children: [
              if (widget.isAnimating)
                ...[
                  Align(
                    alignment: Alignment.center,
                    child: Container(
                      width: _wave2Size.value,
                      height: _wave2Size.value,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: AppTheme.primary.withOpacity(_wave2Opacity.value),
                      ),
                    ),
                  ),
                  Align(
                    alignment: Alignment.center,
                    child: Container(
                      width: _wave1Size.value,
                      height: _wave1Size.value,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: AppTheme.primary.withOpacity(_wave1Opacity.value),
                      ),
                    ),
                  ),
                ],
              Align(
                alignment: Alignment.center,
                child: GestureDetector(
                  onTap: _handleTap,
                  child: Container(
                    width: 56,
                    height: 56,
                    decoration: BoxDecoration(
                      gradient: const LinearGradient(
                        colors: [AppTheme.primary, AppTheme.primaryDark],
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                      ),
                      shape: BoxShape.circle,
                      boxShadow: [
                        BoxShadow(
                          color: AppTheme.primary.withAlpha(102),
                          blurRadius: 16,
                          offset: const Offset(0, 6),
                        ),
                      ],
                    ),
                    child: const Align(
                      alignment: Alignment(0, 0.25),
                      child: Icon(
                        Icons.favorite_rounded,
                        color: Colors.white,
                        size: 26,
                      ),
                    ),
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}