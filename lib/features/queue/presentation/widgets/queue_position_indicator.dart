import 'dart:math' as math;
import 'package:flutter/material.dart';
import '../../../../core/constants/app_strings.dart';
import '../../../../core/theme/app_colors.dart';

/// Indicateur circulaire animé de la position dans la file
class QueuePositionIndicator extends StatefulWidget {
  final int position;
  final double progress;
  final bool isUserTurn;
  final double size;

  const QueuePositionIndicator({
    super.key,
    required this.position,
    required this.progress,
    this.isUserTurn = false,
    this.size = 180,
  });

  @override
  State<QueuePositionIndicator> createState() =>
      _QueuePositionIndicatorState();
}

class _QueuePositionIndicatorState extends State<QueuePositionIndicator>
    with TickerProviderStateMixin {
  late final AnimationController _progressController;
  late final AnimationController _pulseController;
  late Animation<double> _progressAnimation;

  @override
  void initState() {
    super.initState();
    _progressController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 800),
    );
    _pulseController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1500),
    );

    _progressAnimation = Tween<double>(
      begin: 0.0,
      end: widget.progress,
    ).animate(CurvedAnimation(
      parent: _progressController,
      curve: Curves.easeOutCubic,
    ));

    _progressController.forward();
    if (widget.isUserTurn) _pulseController.repeat(reverse: true);
  }

  @override
  void didUpdateWidget(covariant QueuePositionIndicator oldWidget) {
    super.didUpdateWidget(oldWidget);

    if (oldWidget.progress != widget.progress) {
      _progressAnimation = Tween<double>(
        begin: _progressAnimation.value,
        end: widget.progress,
      ).animate(CurvedAnimation(
        parent: _progressController,
        curve: Curves.easeOutCubic,
      ));
      _progressController
        ..reset()
        ..forward();
    }

    if (widget.isUserTurn && !_pulseController.isAnimating) {
      _pulseController.repeat(reverse: true);
    }
  }

  @override
  void dispose() {
    _progressController.dispose();
    _pulseController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final Color progressColor =
        widget.isUserTurn ? AppColors.success : AppColors.primary;

    return SizedBox(
      width: widget.size,
      height: widget.size,
      child: AnimatedBuilder(
        animation: Listenable.merge([_progressAnimation, _pulseController]),
        builder: (final context, final child) {
          final double pulseScale = widget.isUserTurn
              ? 1.0 + (_pulseController.value * 0.05)
              : 1.0;

          return Transform.scale(
            scale: pulseScale,
            child: CustomPaint(
              painter: _CircularProgressPainter(
                progress: _progressAnimation.value,
                progressColor: progressColor,
                backgroundColor: AppColors.border,
                strokeWidth: 10,
              ),
              child: Center(child: _buildCenter(context, progressColor)),
            ),
          );
        },
      ),
    );
  }

  Widget _buildCenter(BuildContext context, Color color) => Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (widget.isUserTurn)
            const Icon(
              Icons.check_circle_rounded,
              color: AppColors.success,
              size: 40,
            )
          else
            Text(
              '${widget.position}',
              style: Theme.of(context).textTheme.displayLarge?.copyWith(
                    color: color,
                    fontWeight: FontWeight.w800,
                    fontSize: widget.size * 0.28,
                  ),
            ),
          const SizedBox(height: 2),
          Text(
            widget.isUserTurn ? AppStrings.yourTurnShort : AppStrings.position,
            style: Theme.of(context).textTheme.bodySmall?.copyWith(
                  color: AppColors.textSecondary,
                  fontSize: 13,
                ),
          ),
        ],
      );
}

/// Dessinateur du cercle de progression
class _CircularProgressPainter extends CustomPainter {
  final double progress;
  final Color progressColor;
  final Color backgroundColor;
  final double strokeWidth;

  const _CircularProgressPainter({
    required this.progress,
    required this.progressColor,
    required this.backgroundColor,
    required this.strokeWidth,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final Offset center = Offset(size.width / 2, size.height / 2);
    final double radius = (size.width - strokeWidth) / 2;

    final Paint bgPaint = Paint()
      ..color = backgroundColor
      ..strokeWidth = strokeWidth
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round;

    canvas.drawCircle(center, radius, bgPaint);

    if (progress > 0) {
      final Paint progressPaint = Paint()
        ..shader = SweepGradient(
          startAngle: -math.pi / 2,
          endAngle: 3 * math.pi / 2,
          colors: [
            progressColor.withValues(alpha: 0.6),
            progressColor,
          ],
        ).createShader(Rect.fromCircle(center: center, radius: radius))
        ..strokeWidth = strokeWidth
        ..style = PaintingStyle.stroke
        ..strokeCap = StrokeCap.round;

      canvas.drawArc(
        Rect.fromCircle(center: center, radius: radius),
        -math.pi / 2,
        2 * math.pi * progress,
        false,
        progressPaint,
      );
    }
  }

  @override
  bool shouldRepaint(covariant _CircularProgressPainter oldDelegate) =>
      oldDelegate.progress != progress ||
      oldDelegate.progressColor != progressColor;
}
