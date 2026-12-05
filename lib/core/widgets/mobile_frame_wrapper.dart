import 'package:flutter/material.dart';
import '../theme/app_colors.dart';
import '../theme/app_typography.dart';

class MobileFrameWrapper extends StatelessWidget {
  final Widget child;

  const MobileFrameWrapper({super.key, required this.child});

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        // If the screen is a desktop or tablet browser (> 600px wide)
        if (constraints.maxWidth > 600) {
          return Scaffold(
            backgroundColor: const Color(0xFFF0ECE4),
            body: Stack(
              children: [
                // Background subtle ambient radial gradient
                Positioned.fill(
                  child: Container(
                    decoration: const BoxDecoration(
                      gradient: RadialGradient(
                        center: Alignment.center,
                        radius: 1.2,
                        colors: [
                          Color(0xFFFAF8F5),
                          Color(0xFFEBE4D8),
                        ],
                      ),
                    ),
                  ),
                ),

                // Top Info Bar for Judges / Reviewers on Desktop (Flexible & Non-overflowing)
                Positioned(
                  top: 14,
                  left: 20,
                  right: 20,
                  child: Row(
                    children: [
                      Expanded(
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Container(
                              width: 10,
                              height: 10,
                              decoration: const BoxDecoration(
                                color: AppColors.fieryCoral,
                                shape: BoxShape.circle,
                              ),
                            ),
                            const SizedBox(width: 8),
                            Flexible(
                              child: Text(
                                'Tell Me (أخبرني) • نموذج العرض التفاعلي للجنة التحكيم',
                                style: AppTypography.getBodyFont(
                                  true,
                                  fontSize: 13,
                                  fontWeight: FontWeight.w700,
                                  color: AppColors.deepCharcoal,
                                ),
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 10),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                        decoration: BoxDecoration(
                          color: Colors.white.withValues(alpha: 0.8),
                          borderRadius: BorderRadius.circular(20),
                          border: Border.all(color: AppColors.borderStone),
                        ),
                        child: Text(
                          'حافلات الرائد #204',
                          style: AppTypography.getBodyFont(
                            true,
                            fontSize: 11,
                            fontWeight: FontWeight.w600,
                            color: AppColors.charcoalMuted,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),

                // Centered Realistic Smartphone Frame
                Center(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(vertical: 24),
                    child: Container(
                      width: 410,
                      height: (constraints.maxHeight - 48).clamp(600.0, 880.0),
                      decoration: BoxDecoration(
                        color: const Color(0xFF1C1C1E),
                        borderRadius: BorderRadius.circular(46),
                        border: Border.all(
                          color: const Color(0xFF323236),
                          width: 4.0,
                        ),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withValues(alpha: 0.22),
                            blurRadius: 40,
                            spreadRadius: 4,
                            offset: const Offset(0, 16),
                          ),
                          BoxShadow(
                            color: AppColors.fieryCoral.withValues(alpha: 0.08),
                            blurRadius: 60,
                            spreadRadius: 10,
                          ),
                        ],
                      ),
                      padding: const EdgeInsets.all(10),
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(36),
                        child: Stack(
                          children: [
                            // Main App Content inside device
                            child,

                            // Dynamic Island / Speaker cutout at top
                            Positioned(
                              top: 8,
                              left: 0,
                              right: 0,
                              child: Center(
                                child: Container(
                                  width: 100,
                                  height: 22,
                                  decoration: BoxDecoration(
                                    color: Colors.black,
                                    borderRadius: BorderRadius.circular(20),
                                  ),
                                  child: Row(
                                    mainAxisAlignment: MainAxisAlignment.end,
                                    children: [
                                      Container(
                                        width: 9,
                                        height: 9,
                                        margin: const EdgeInsets.only(right: 12),
                                        decoration: const BoxDecoration(
                                          color: Color(0xFF1A1A2E),
                                          shape: BoxShape.circle,
                                        ),
                                      ),
                                    ],
                                  ),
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
          );
        }

        // On mobile devices (screen width <= 600px)
        return child;
      },
    );
  }
}
