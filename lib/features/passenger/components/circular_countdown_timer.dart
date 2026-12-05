import 'dart:math' as math;
import 'package:flutter/material.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_typography.dart';
import '../../../core/widgets/pulsing_ring.dart';

class CircularCountdownTimer extends StatelessWidget {
  final Duration remaining;
  final int totalMinutes;
  final bool isUrgent;
  final bool isArabic;

  const CircularCountdownTimer({
    super.key,
    required this.remaining,
    required this.totalMinutes,
    required this.isUrgent,
    required this.isArabic,
  });

  @override
  Widget build(BuildContext context) {
    final totalSeconds = (totalMinutes * 60).clamp(1, 999999);
    final remainingSeconds = remaining.inSeconds.clamp(0, totalSeconds);
    final progress = remainingSeconds / totalSeconds;

    final minutes = remaining.inMinutes;
    final seconds = remaining.inSeconds % 60;
    final formattedTime =
        '${minutes.toString().padLeft(2, '0')}:${seconds.toString().padLeft(2, '0')}';

    final Color ringColor = isUrgent ? AppColors.crimsonAlert : AppColors.fieryCoral;

    return Center(
      child: PulsingRing(
        animate: isUrgent,
        ringColor: ringColor,
        child: SizedBox(
          width: 210,
          height: 210,
          child: Stack(
            alignment: Alignment.center,
            children: [
              // Circular Track & Progress
              CustomPaint(
                size: const Size(210, 210),
                painter: _TimerRingPainter(
                  progress: progress,
                  primaryColor: ringColor,
                  trackColor: ringColor.withValues(alpha: 0.12),
                  strokeWidth: 12.0,
                ),
              ),

              // Digital Time Display & Label
              Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    isUrgent ? Icons.warning_amber_rounded : Icons.timer_outlined,
                    color: ringColor,
                    size: 24,
                  ),
                  const SizedBox(height: 4),
                  Text(
                    formattedTime,
                    style: AppTypography.getTimerFont(
                      isArabic,
                      fontSize: 44,
                      fontWeight: FontWeight.w900,
                      color: isUrgent ? AppColors.crimsonAlert : AppColors.deepCharcoal,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    isUrgent
                        ? (isArabic ? 'وقت المغادرة قريباً!' : 'Departing Soon!')
                        : (isArabic ? 'الوقت المتبقي' : 'Time Remaining'),
                    style: AppTypography.getBodyFont(
                      isArabic,
                      fontSize: 12,
                      fontWeight: FontWeight.w700,
                      color: isUrgent ? AppColors.crimsonAlert : AppColors.charcoalMuted,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _TimerRingPainter extends CustomPainter {
  final double progress;
  final Color primaryColor;
  final Color trackColor;
  final double strokeWidth;

  _TimerRingPainter({
    required this.progress,
    required this.primaryColor,
    required this.trackColor,
    required this.strokeWidth,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = (size.width - strokeWidth) / 2;

    // Track Paint
    final trackPaint = Paint()
      ..color = trackColor
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth;

    canvas.drawCircle(center, radius, trackPaint);

    // Progress Arc Paint
    final arcPaint = Paint()
      ..color = primaryColor
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round
      ..strokeWidth = strokeWidth;

    // Draw from top (-pi / 2)
    final sweepAngle = 2 * math.pi * progress;
    canvas.drawArc(
      Rect.fromCircle(center: center, radius: radius),
      -math.pi / 2,
      sweepAngle,
      false,
      arcPaint,
    );
  }

  @override
  bool shouldRepaint(covariant _TimerRingPainter oldDelegate) {
    return oldDelegate.progress != progress ||
        oldDelegate.primaryColor != primaryColor;
  }
}
