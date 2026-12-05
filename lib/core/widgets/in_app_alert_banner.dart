import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lucide_icons/lucide_icons.dart';
import '../localization/locale_provider.dart';
import '../services/notification_service.dart';
import '../theme/app_colors.dart';
import '../theme/app_typography.dart';

class InAppAlertOverlay extends ConsumerStatefulWidget {
  final Widget child;

  const InAppAlertOverlay({super.key, required this.child});

  @override
  ConsumerState<InAppAlertOverlay> createState() => _InAppAlertOverlayState();
}

class _InAppAlertOverlayState extends ConsumerState<InAppAlertOverlay>
    with SingleTickerProviderStateMixin {
  StreamSubscription<InAppAlert>? _subscription;
  InAppAlert? _currentAlert;
  Timer? _dismissTimer;
  late AnimationController _animController;
  late Animation<Offset> _slideAnimation;

  @override
  void initState() {
    super.initState();
    _animController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 350),
    );
    _slideAnimation = Tween<Offset>(
      begin: const Offset(0, -1.2),
      end: Offset.zero,
    ).animate(CurvedAnimation(
      parent: _animController,
      curve: Curves.easeOutCubic,
    ));

    _subscription = NotificationAlertService().inAppAlertStream.listen(_showAlert);
  }

  void _showAlert(InAppAlert alert) {
    _dismissTimer?.cancel();
    setState(() {
      _currentAlert = alert;
    });
    _animController.forward(from: 0.0);

    _dismissTimer = Timer(const Duration(seconds: 5), () {
      _hideAlert();
    });
  }

  void _hideAlert() {
    _animController.reverse().then((_) {
      if (mounted) {
        setState(() {
          _currentAlert = null;
        });
      }
    });
  }

  @override
  void dispose() {
    _subscription?.cancel();
    _dismissTimer?.cancel();
    _animController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isArabic = ref.watch(isArabicProvider);

    return Stack(
      children: [
        widget.child,
        if (_currentAlert != null)
          Positioned(
            top: 0,
            left: 0,
            right: 0,
            child: SafeArea(
              child: SlideTransition(
                position: _slideAnimation,
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                  child: Material(
                    elevation: 12,
                    borderRadius: BorderRadius.circular(18),
                    shadowColor: (_currentAlert!.isUrgent
                            ? AppColors.crimsonAlert
                            : AppColors.fieryCoral)
                        .withValues(alpha: 0.35),
                    child: Container(
                      decoration: BoxDecoration(
                        color: _currentAlert!.isUrgent
                            ? AppColors.crimsonAlert
                            : AppColors.deepCharcoal,
                        borderRadius: BorderRadius.circular(18),
                        border: Border.all(
                          color: Colors.white.withValues(alpha: 0.2),
                          width: 1.2,
                        ),
                      ),
                      padding: const EdgeInsets.symmetric(
                          horizontal: 16, vertical: 14),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Container(
                            padding: const EdgeInsets.all(8),
                            decoration: BoxDecoration(
                              color: Colors.white.withValues(alpha: 0.15),
                              shape: BoxShape.circle,
                            ),
                            child: Icon(
                              _currentAlert!.isUrgent
                                  ? LucideIcons.alertTriangle
                                  : LucideIcons.bellRing,
                              color: Colors.white,
                              size: 20,
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Text(
                                  _currentAlert!.title,
                                  style: AppTypography.getBodyFont(
                                    isArabic,
                                    fontSize: 15,
                                    fontWeight: FontWeight.w800,
                                    color: Colors.white,
                                  ),
                                ),
                                const SizedBox(height: 3),
                                Text(
                                  _currentAlert!.message,
                                  style: AppTypography.getBodyFont(
                                    isArabic,
                                    fontSize: 13,
                                    fontWeight: FontWeight.w500,
                                    color: Colors.white.withValues(alpha: 0.9),
                                  ),
                                ),
                              ],
                            ),
                          ),
                          IconButton(
                            icon: const Icon(LucideIcons.x,
                                size: 18, color: Colors.white70),
                            onPressed: _hideAlert,
                            padding: EdgeInsets.zero,
                            constraints: const BoxConstraints(),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
      ],
    );
  }
}
