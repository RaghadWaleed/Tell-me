import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:lucide_icons/lucide_icons.dart';
import '../theme/app_colors.dart';
import '../theme/app_typography.dart';

class TourStepItem {
  final GlobalKey targetKey;
  final String titleAr;
  final String titleEn;
  final String descriptionAr;
  final String descriptionEn;
  final IconData icon;

  const TourStepItem({
    required this.targetKey,
    required this.titleAr,
    required this.titleEn,
    required this.descriptionAr,
    required this.descriptionEn,
    this.icon = LucideIcons.sparkles,
  });
}

/// Interactive spotlight coach-mark overlay for first-time user guidance.
/// Wraps any screen child and highlights target GlobalKeys in sequence.
class CoachMarkTourOverlay extends StatefulWidget {
  final Widget child;
  final List<TourStepItem> steps;
  final bool isActive;
  final bool isArabic;
  final VoidCallback onComplete;

  const CoachMarkTourOverlay({
    super.key,
    required this.child,
    required this.steps,
    required this.isActive,
    required this.isArabic,
    required this.onComplete,
  });

  @override
  State<CoachMarkTourOverlay> createState() => _CoachMarkTourOverlayState();
}

class _CoachMarkTourOverlayState extends State<CoachMarkTourOverlay> {
  final GlobalKey _stackKey = GlobalKey();
  int _currentIndex = 0;
  Rect? _targetRect;

  @override
  void initState() {
    super.initState();
    if (widget.isActive) {
      WidgetsBinding.instance.addPostFrameCallback((_) => _prepareStep(0));
    }
  }

  @override
  void didUpdateWidget(covariant CoachMarkTourOverlay oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.isActive && !oldWidget.isActive) {
      _currentIndex = 0;
      WidgetsBinding.instance.addPostFrameCallback((_) => _prepareStep(0));
    }
  }

  Future<void> _prepareStep(int index) async {
    if (!mounted || !widget.isActive || index >= widget.steps.length) return;
    setState(() {
      _currentIndex = index;
    });
    final targetContext = widget.steps[index].targetKey.currentContext;
    if (targetContext != null) {
      try {
        await Scrollable.ensureVisible(
          targetContext,
          duration: const Duration(milliseconds: 280),
          alignment: 0.35,
          curve: Curves.easeOutCubic,
        );
      } catch (_) {}
    }
    if (!mounted) return;
    _measureTarget(index);
  }

  void _measureTarget(int index) {
    if (!mounted || !widget.isActive || index >= widget.steps.length) return;
    final overlayObj = _stackKey.currentContext?.findRenderObject();
    final targetObj = widget.steps[index].targetKey.currentContext?.findRenderObject();
    if (overlayObj is RenderBox &&
        targetObj is RenderBox &&
        overlayObj.hasSize &&
        targetObj.hasSize) {
      final offset = targetObj.localToGlobal(Offset.zero, ancestor: overlayObj);
      final rawRect = offset & targetObj.size;
      setState(() {
        _currentIndex = index;
        _targetRect = rawRect.inflate(5);
      });
    } else {
      setState(() {
        _currentIndex = index;
        _targetRect = null;
      });
    }
  }

  void _nextStep() {
    HapticFeedback.selectionClick();
    if (_currentIndex + 1 < widget.steps.length) {
      _prepareStep(_currentIndex + 1);
    } else {
      widget.onComplete();
    }
  }

  void _skipTour() {
    HapticFeedback.lightImpact();
    widget.onComplete();
  }

  @override
  Widget build(BuildContext context) {
    return Stack(
      key: _stackKey,
      children: [
        widget.child,
        if (widget.isActive && widget.steps.isNotEmpty)
          Positioned.fill(
            child: LayoutBuilder(
              builder: (context, constraints) {
                final step = widget.steps[_currentIndex.clamp(0, widget.steps.length - 1)];
                final isLast = _currentIndex == widget.steps.length - 1;
                final isArabic = widget.isArabic;

                final overlaySize = Size(constraints.maxWidth, constraints.maxHeight);
                final rect = _targetRect;

                // Determine whether to place tooltip below or above the spotlight
                bool placeBelow = true;
                double cardTop = 100;
                if (rect != null) {
                  final spaceBelow = overlaySize.height - rect.bottom;
                  final spaceAbove = rect.top;
                  if (spaceBelow >= 210 || spaceBelow >= spaceAbove) {
                    placeBelow = true;
                    cardTop = (rect.bottom + 14).clamp(16.0, overlaySize.height - 220);
                  } else {
                    placeBelow = false;
                    cardTop = (rect.top - 210).clamp(16.0, overlaySize.height - 220);
                  }
                } else {
                  cardTop = (overlaySize.height * 0.35).clamp(24.0, overlaySize.height - 220);
                }

                return Material(
                  color: Colors.transparent,
                  child: Stack(
                    children: [
                      // Dimmed Backdrop with Spotlight Cutout
                      Positioned.fill(
                        child: GestureDetector(
                          behavior: HitTestBehavior.opaque,
                          onTap: _nextStep,
                          child: CustomPaint(
                            painter: _SpotlightPainter(
                              targetRect: rect,
                              overlayColor: Colors.black.withValues(alpha: 0.68),
                              highlightColor: AppColors.fieryCoral,
                            ),
                          ),
                        ),
                      ),

                      // Floating Simple Guide Card
                      Positioned(
                        left: 16,
                        right: 16,
                        top: placeBelow ? cardTop : null,
                        bottom: placeBelow
                            ? null
                            : (overlaySize.height - (rect?.top ?? overlaySize.height * 0.65) + 14)
                                .clamp(16.0, overlaySize.height - 220),
                        child: Container(
                          padding: const EdgeInsets.all(16),
                          decoration: BoxDecoration(
                            color: AppColors.surfaceWhite,
                            borderRadius: BorderRadius.circular(22),
                            border: Border.all(
                              color: AppColors.fieryCoral.withValues(alpha: 0.45),
                              width: 1.5,
                            ),
                            boxShadow: [
                              BoxShadow(
                                color: Colors.black.withValues(alpha: 0.25),
                                blurRadius: 24,
                                offset: const Offset(0, 10),
                              ),
                            ],
                          ),
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              // Step Header + Progress Badge
                              Row(
                                children: [
                                  Container(
                                    padding: const EdgeInsets.all(7),
                                    decoration: BoxDecoration(
                                      gradient: AppColors.coralHeroGradient,
                                      borderRadius: BorderRadius.circular(11),
                                    ),
                                    child: Icon(step.icon, color: Colors.white, size: 17),
                                  ),
                                  const SizedBox(width: 10),
                                  Expanded(
                                    child: Text(
                                      isArabic ? step.titleAr : step.titleEn,
                                      style: AppTypography.getDisplayFont(
                                        isArabic,
                                        fontSize: 15,
                                        fontWeight: FontWeight.w900,
                                        color: AppColors.deepCharcoal,
                                      ),
                                      overflow: TextOverflow.ellipsis,
                                    ),
                                  ),
                                  const SizedBox(width: 8),
                                  Container(
                                    padding: const EdgeInsets.symmetric(
                                        horizontal: 8, vertical: 3),
                                    decoration: BoxDecoration(
                                      color: AppColors.peachTint,
                                      borderRadius: BorderRadius.circular(10),
                                    ),
                                    child: Text(
                                      '${_currentIndex + 1} / ${widget.steps.length}',
                                      style: AppTypography.getBodyFont(
                                        isArabic,
                                        fontSize: 11,
                                        fontWeight: FontWeight.w800,
                                        color: AppColors.fieryCoral,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 10),

                              // Simple, clear explanation text
                              Text(
                                isArabic ? step.descriptionAr : step.descriptionEn,
                                style: AppTypography.getBodyFont(
                                  isArabic,
                                  fontSize: 13,
                                  fontWeight: FontWeight.w600,
                                  color: AppColors.charcoalLight,
                                  height: 1.45,
                                ),
                              ),
                              const SizedBox(height: 14),

                              // Dots + Skip / Next / Got it buttons
                              Row(
                                children: [
                                  Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: List.generate(widget.steps.length, (i) {
                                      final active = i == _currentIndex;
                                      return AnimatedContainer(
                                        duration: const Duration(milliseconds: 200),
                                        margin: const EdgeInsets.symmetric(horizontal: 2.5),
                                        width: active ? 16 : 6,
                                        height: 6,
                                        decoration: BoxDecoration(
                                          color: active
                                              ? AppColors.fieryCoral
                                              : AppColors.borderStone,
                                          borderRadius: BorderRadius.circular(4),
                                        ),
                                      );
                                    }),
                                  ),
                                  const Spacer(),
                                  TextButton(
                                    key: const Key('tour_skip_button'),
                                    onPressed: _skipTour,
                                    style: TextButton.styleFrom(
                                      padding: const EdgeInsets.symmetric(
                                          horizontal: 10, vertical: 6),
                                      minimumSize: Size.zero,
                                    ),
                                    child: Text(
                                      isArabic ? 'تخطي' : 'Skip',
                                      style: AppTypography.getBodyFont(
                                        isArabic,
                                        fontSize: 12,
                                        fontWeight: FontWeight.w700,
                                        color: AppColors.charcoalMuted,
                                      ),
                                    ),
                                  ),
                                  const SizedBox(width: 6),
                                  ElevatedButton(
                                    key: const Key('tour_next_button'),
                                    onPressed: _nextStep,
                                    style: ElevatedButton.styleFrom(
                                      backgroundColor: isLast
                                          ? AppColors.sageEmerald
                                          : AppColors.fieryCoral,
                                      padding: const EdgeInsets.symmetric(
                                          horizontal: 14, vertical: 8),
                                      minimumSize: Size.zero,
                                      shape: RoundedRectangleBorder(
                                        borderRadius: BorderRadius.circular(12),
                                      ),
                                    ),
                                    child: Text(
                                      isLast
                                          ? (isArabic ? 'فهمت ✓' : 'Got it ✓')
                                          : (isArabic ? 'التالي' : 'Next'),
                                      style: AppTypography.getBodyFont(
                                        isArabic,
                                        fontSize: 12,
                                        fontWeight: FontWeight.w800,
                                        color: Colors.white,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                );
              },
            ),
          ),
      ],
    );
  }
}

class _SpotlightPainter extends CustomPainter {
  final Rect? targetRect;
  final Color overlayColor;
  final Color highlightColor;

  _SpotlightPainter({
    required this.targetRect,
    required this.overlayColor,
    required this.highlightColor,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final fullPath = Path()..addRect(Offset.zero & size);
    if (targetRect == null) {
      canvas.drawPath(fullPath, Paint()..color = overlayColor);
      return;
    }

    final rrect = RRect.fromRectAndRadius(targetRect!, const Radius.circular(20));
    final holePath = Path()..addRRect(rrect);
    final combined = Path.combine(PathOperation.difference, fullPath, holePath);

    canvas.drawPath(combined, Paint()..color = overlayColor);

    final borderPaint = Paint()
      ..color = highlightColor
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.5;
    canvas.drawRRect(rrect, borderPaint);
  }

  @override
  bool shouldRepaint(covariant _SpotlightPainter oldDelegate) {
    return oldDelegate.targetRect != targetRect;
  }
}
