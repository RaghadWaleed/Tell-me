import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lucide_icons/lucide_icons.dart';
import '../../../core/localization/app_strings.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_typography.dart';
import '../../models/passenger_model.dart';
import '../../models/trip_model.dart';
import '../../providers/trip_state_provider.dart';

enum ManifestFilter { all, missing, boarded }

class PassengerManifestView extends ConsumerStatefulWidget {
  final TripModel trip;
  final bool isArabic;

  const PassengerManifestView({
    super.key,
    required this.trip,
    required this.isArabic,
  });

  @override
  ConsumerState<PassengerManifestView> createState() => _PassengerManifestViewState();
}

class _PassengerManifestViewState extends ConsumerState<PassengerManifestView> {
  ManifestFilter _activeFilter = ManifestFilter.missing; // Default to missing so driver sees who is late immediately!
  String _searchQuery = '';

  @override
  Widget build(BuildContext context) {
    final trip = widget.trip;
    final isArabic = widget.isArabic;
    final tripNotifier = ref.read(tripStateProvider.notifier);

    final allPassengers = trip.passengers;
    final missingPassengers = allPassengers.where((p) => !p.isBoarded).toList();
    final boardedPassengers = allPassengers.where((p) => p.isBoarded).toList();

    List<PassengerModel> displayedList;
    switch (_activeFilter) {
      case ManifestFilter.all:
        displayedList = allPassengers;
        break;
      case ManifestFilter.missing:
        displayedList = missingPassengers;
        break;
      case ManifestFilter.boarded:
        displayedList = boardedPassengers;
        break;
    }

    if (_searchQuery.isNotEmpty) {
      displayedList = displayedList.where((p) {
        final name = p.getName(isArabic).toLowerCase();
        final seat = p.seat.toLowerCase();
        final query = _searchQuery.toLowerCase();
        return name.contains(query) || seat.contains(query);
      }).toList();
    }

    return Container(
      decoration: BoxDecoration(
        color: AppColors.surfaceWhite,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: AppColors.borderStone, width: 1.2),
        boxShadow: AppColors.cardShadow,
      ),
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header with Title & Live Stats
          Row(
            children: [
              Expanded(
                child: Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(8),
                      decoration: BoxDecoration(
                        color: AppColors.peachTint,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: const Icon(LucideIcons.users, size: 20, color: AppColors.fieryCoral),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        AppStrings.get('manifestTitle', isArabic: isArabic),
                        style: AppTypography.getDisplayFont(
                          isArabic,
                          fontSize: 16,
                          fontWeight: FontWeight.w800,
                        ),
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              Text(
                '${trip.boardedCount} / ${trip.totalSeats}',
                style: AppTypography.getTimerFont(
                  isArabic,
                  fontSize: 16,
                  fontWeight: FontWeight.w900,
                  color: trip.missingCount > 0 ? AppColors.fieryCoral : AppColors.sageEmerald,
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),

          // Filter Segmented Tabs
          Container(
            padding: const EdgeInsets.all(4),
            decoration: BoxDecoration(
              color: AppColors.warmIvory,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: AppColors.borderStone),
            ),
            child: Row(
              children: [
                _buildFilterTab(
                  filter: ManifestFilter.missing,
                  label: '${AppStrings.get('missing', isArabic: isArabic)} (${missingPassengers.length})',
                  isActive: _activeFilter == ManifestFilter.missing,
                  activeColor: AppColors.fieryCoral,
                  isArabic: isArabic,
                ),
                _buildFilterTab(
                  filter: ManifestFilter.boarded,
                  label: '${AppStrings.get('boarded', isArabic: isArabic)} (${boardedPassengers.length})',
                  isActive: _activeFilter == ManifestFilter.boarded,
                  activeColor: AppColors.sageEmerald,
                  isArabic: isArabic,
                ),
                _buildFilterTab(
                  filter: ManifestFilter.all,
                  label: '${AppStrings.get('all', isArabic: isArabic)} (${allPassengers.length})',
                  isActive: _activeFilter == ManifestFilter.all,
                  activeColor: AppColors.deepCharcoal,
                  isArabic: isArabic,
                ),
              ],
            ),
          ),
          const SizedBox(height: 14),

          // Search Field
          TextField(
            onChanged: (val) => setState(() => _searchQuery = val.trim()),
            decoration: InputDecoration(
              isDense: true,
              hintText: isArabic ? 'بحث بالاسم أو رقم المقعد...' : 'Search by name or seat...',
              prefixIcon: const Icon(LucideIcons.search, size: 18, color: AppColors.charcoalSubtle),
              suffixIcon: _searchQuery.isNotEmpty
                  ? IconButton(
                      icon: const Icon(LucideIcons.x, size: 16),
                      onPressed: () => setState(() => _searchQuery = ''),
                    )
                  : null,
            ),
          ),
          const SizedBox(height: 14),

          // Passenger Cards List
          if (displayedList.isEmpty)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 30),
              child: Center(
                child: Text(
                  isArabic ? 'لا توجد نتائج مطابقة' : 'No matching passengers found',
                  style: AppTypography.getBodyFont(isArabic, color: AppColors.charcoalMuted),
                ),
              ),
            )
          else
            ListView.separated(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: displayedList.length,
              separatorBuilder: (context, index) => const SizedBox(height: 10),
              itemBuilder: (context, index) {
                final passenger = displayedList[index];
                return _buildPassengerCard(
                  passenger: passenger,
                  isArabic: isArabic,
                  onToggle: () {
                    HapticFeedback.lightImpact();
                    tripNotifier.togglePassengerBoarding(passenger.id);
                  },
                );
              },
            ),
        ],
      ),
    );
  }

  Widget _buildFilterTab({
    required ManifestFilter filter,
    required String label,
    required bool isActive,
    required Color activeColor,
    required bool isArabic,
  }) {
    return Expanded(
      child: GestureDetector(
        onTap: () {
          HapticFeedback.selectionClick();
          setState(() => _activeFilter = filter);
        },
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          padding: const EdgeInsets.symmetric(vertical: 8),
          decoration: BoxDecoration(
            color: isActive ? Colors.white : Colors.transparent,
            borderRadius: BorderRadius.circular(12),
            boxShadow: isActive ? AppColors.cardShadow : null,
          ),
          alignment: Alignment.center,
          child: Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: AppTypography.getBodyFont(
              isArabic,
              fontSize: 12,
              fontWeight: isActive ? FontWeight.w800 : FontWeight.w600,
              color: isActive ? activeColor : AppColors.charcoalMuted,
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildPassengerCard({
    required PassengerModel passenger,
    required bool isArabic,
    required VoidCallback onToggle,
  }) {
    final isBoarded = passenger.isBoarded;

    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: isBoarded ? AppColors.warmIvory : AppColors.peachTint.withValues(alpha: 0.4),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: isBoarded ? AppColors.borderStone : AppColors.peachBorder,
          width: 1.1,
        ),
      ),
      child: Row(
        children: [
          // Seat Badge
          Container(
            width: 48,
            height: 48,
            decoration: BoxDecoration(
              color: isBoarded ? AppColors.mintTint : AppColors.peachTint,
              borderRadius: BorderRadius.circular(14),
              border: Border.all(
                color: isBoarded ? AppColors.mintBorder : AppColors.peachBorder,
                width: 1.5,
              ),
            ),
            alignment: Alignment.center,
            child: Text(
              passenger.seat,
              style: AppTypography.getTimerFont(
                isArabic,
                fontSize: 16,
                fontWeight: FontWeight.w900,
                color: isBoarded ? AppColors.sageEmerald : AppColors.fieryCoral,
              ),
            ),
          ),
          const SizedBox(width: 14),

          // Name and Details
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Flexible(
                      child: Text(
                        passenger.getName(isArabic),
                        style: AppTypography.getBodyFont(
                          isArabic,
                          fontSize: 14,
                          fontWeight: FontWeight.w700,
                          color: AppColors.deepCharcoal,
                        ),
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    if (passenger.id == 'p_14' ||
                        passenger.id == widget.trip.currentPassengerId) ...[
                      const SizedBox(width: 6),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                        decoration: BoxDecoration(
                          color: AppColors.peachTint,
                          borderRadius: BorderRadius.circular(6),
                        ),
                        child: Text(
                          isArabic ? 'أنت' : 'You',
                          style: AppTypography.getBodyFont(
                            isArabic,
                            fontSize: 10,
                            fontWeight: FontWeight.w800,
                            color: AppColors.fieryCoral,
                          ),
                        ),
                      ),
                    ],
                  ],
                ),
                const SizedBox(height: 3),
                Row(
                  children: [
                    const Icon(
                      LucideIcons.phone,
                      size: 11,
                      color: AppColors.charcoalSubtle,
                    ),
                    const SizedBox(width: 4),
                    Flexible(
                      child: Text(
                        passenger.phone,
                        style: AppTypography.getBodyFont(
                          isArabic,
                          fontSize: 11,
                          color: AppColors.charcoalMuted,
                        ),
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),

          // One-tap Manual Check-in Switch / Button
          InkWell(
            onTap: onToggle,
            borderRadius: BorderRadius.circular(12),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
              decoration: BoxDecoration(
                color: isBoarded ? AppColors.mintTint : AppColors.surfaceWhite,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(
                  color: isBoarded ? AppColors.mintBorder : AppColors.borderStone,
                  width: 1.2,
                ),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    isBoarded ? LucideIcons.checkCircle2 : LucideIcons.circle,
                    size: 16,
                    color: isBoarded ? AppColors.sageEmerald : AppColors.charcoalSubtle,
                  ),
                  const SizedBox(width: 5),
                  Text(
                    isBoarded
                        ? (isArabic ? 'صعد' : 'Boarded')
                        : (isArabic ? 'تحضير' : 'Check In'),
                    style: AppTypography.getBodyFont(
                      isArabic,
                      fontSize: 12,
                      fontWeight: FontWeight.w700,
                      color: isBoarded ? AppColors.sageEmerald : AppColors.deepCharcoal,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
