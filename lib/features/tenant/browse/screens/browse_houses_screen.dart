import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:rentr/app/router/route_names.dart';
import 'package:rentr/app/theme/theme.dart';
import 'package:rentr/core/core.dart';
import 'package:rentr/providers/providers.dart';
import 'package:rentr/shared/shared.dart';

import '../providers/browse_providers.dart';

/// Guest home: search and browse published boarding houses.
class BrowseHousesScreen extends ConsumerWidget {
  const BrowseHousesScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final items = ref.watch(browseItemsProvider);
    final query = ref.watch(browseQueryProvider).trim();
    final filters = ref.watch(browseFiltersProvider);
    final savedIds =
        ref.watch(savedHouseIdsProvider).valueOrNull ?? const <String>[];
    final searching = query.isNotEmpty || filters.activeCount > 0;
    final profileName = ref.watch(appUserProvider).valueOrNull?.name.trim();
    final firstName = (profileName == null || profileName.isEmpty)
        ? null
        : profileName.split(' ').first;

    return ListView(
      padding: const EdgeInsets.fromLTRB(22, 8, 22, 24),
      children: [
        Text(
          firstName == null ? 'Hi there' : 'Hi, $firstName',
          style: AppTextStyles.screenTitle.copyWith(fontSize: 24),
        ),
        const SizedBox(height: 3),
        Text(
          'Find a boarding house that feels like home.',
          style: AppTextStyles.caption.copyWith(fontSize: 14),
        ),
        const SizedBox(height: 16),
        SearchPillField(
          value: query,
          hint: 'Search name, area, or amenity',
          onChanged: (value) =>
              ref.read(browseQueryProvider.notifier).state = value,
          filterCount: filters.activeCount,
          onFilterPressed: () => _showFilters(context, ref),
        ),
        const SizedBox(height: 16),
        _PromoCard(
          onTap: () => ref.read(browseFiltersProvider.notifier).state = filters
              .copyWith(availability: BrowseAvailability.availableOnly),
        ),
        const SizedBox(height: 16),
        _CategoryChips(filters: filters),
        const SizedBox(height: 20),
        Row(
          children: [
            Expanded(
              child: Text('Houses Near You', style: AppTextStyles.screenTitle),
            ),
            if (searching)
              TextButton(
                onPressed: () {
                  ref.read(browseQueryProvider.notifier).state = '';
                  ref.read(browseFiltersProvider.notifier).state =
                      const BrowseFilters();
                },
                child: const Text('Clear all'),
              ),
          ],
        ),
        const SizedBox(height: 8),
        const AppCard(
          color: AppColors.neutralBg,
          padding: EdgeInsets.symmetric(horizontal: 14, vertical: 10),
          child: Text(
            AppStrings.lockedFeaturesNotice,
            style: TextStyle(fontSize: 12.5, color: AppColors.neutral),
          ),
        ),
        const SizedBox(height: 16),
        items.when(
          loading: () =>
              const Padding(padding: EdgeInsets.all(24), child: LoadingView()),
          error: (e, _) => ErrorView(
            error: e,
            onRetry: () {
              ref.invalidate(publishedHousesProvider);
              ref.invalidate(allVacantRoomsProvider);
            },
          ),
          data: (list) => list.isEmpty
              ? EmptyState(
                  title: searching
                      ? 'No matches found'
                      : 'No boarding houses yet',
                  message: searching
                      ? 'Try a different search or loosen your filters.'
                      : 'Check back soon.',
                  icon: Icons.search_off_rounded,
                )
              : Column(
                  children: [
                    for (final item in list)
                      Padding(
                        padding: const EdgeInsets.only(bottom: 12),
                        child: HouseImageCard(
                          title: item.house.name,
                          address: item.house.address,
                          imageUrls: item.house.photoUrls,
                          details: item.vacantCount == 0
                              ? 'No vacancies'
                              : '${Formatters.count(item.vacantCount, 'room')} vacant · '
                                    'from ${item.fromRate!.peso}',
                          showBookmark: true,
                          isSaved: savedIds.contains(item.house.id),
                          onBookmarkPressed: () => _setHouseSaved(
                            context,
                            ref,
                            item.house.id,
                            !savedIds.contains(item.house.id),
                          ),
                          onTap: () => context.push(
                            RouteNames.guestHouse(item.house.id),
                          ),
                        ),
                      ),
                  ],
                ),
        ),
      ],
    );
  }

  Future<void> _setHouseSaved(
    BuildContext context,
    WidgetRef ref,
    String houseId,
    bool isSaved,
  ) async {
    final uid = ref.read(currentUserIdProvider);
    if (uid == null) return;
    try {
      await ref
          .read(savedHouseRepositoryProvider)
          .setSaved(uid, houseId, isSaved);
      if (!context.mounted) return;
      context.showSuccess(
        isSaved ? 'Saved to your list' : 'Removed from saved',
      );
    } catch (_) {
      if (context.mounted) {
        context.showError('Could not update saved houses.');
      }
    }
  }

  Future<void> _showFilters(BuildContext context, WidgetRef ref) async {
    final current = ref.read(browseFiltersProvider);
    final result = await showModalBottomSheet<BrowseFilters>(
      context: context,
      isScrollControlled: true,
      backgroundColor: AppColors.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(
          top: Radius.circular(AppSpacing.radiusXl),
        ),
      ),
      builder: (_) => _FiltersSheet(initial: current),
    );
    if (result != null) {
      ref.read(browseFiltersProvider.notifier).state = result;
    }
  }
}

class _PromoCard extends StatelessWidget {
  const _PromoCard({required this.onTap});

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppColors.ink,
      elevation: 1.5,
      shadowColor: const Color(0x1F000000),
      clipBehavior: Clip.antiAlias,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppSpacing.radiusLg),
      ),
      child: InkWell(
        onTap: onTap,
        child: Stack(
          children: [
            Positioned(
              right: -28,
              top: -38,
              child: Container(
                width: 118,
                height: 118,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: Colors.white.withValues(alpha: 0.06),
                ),
              ),
            ),
            Positioned(
              right: 40,
              bottom: -46,
              child: Container(
                width: 92,
                height: 92,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: Colors.white.withValues(alpha: 0.04),
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(18, 18, 16, 18),
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          'Rooms open near you',
                          style: AppTextStyles.screenTitle.copyWith(
                            fontSize: 17,
                            color: Colors.white,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          'See which boarding houses have vacancies this week.',
                          style: AppTextStyles.caption.copyWith(
                            fontSize: 12.5,
                            color: Colors.white70,
                            height: 1.35,
                          ),
                        ),
                        const SizedBox(height: 12),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 12,
                            vertical: 6,
                          ),
                          decoration: BoxDecoration(
                            color: Colors.white.withValues(alpha: 0.14),
                            borderRadius: BorderRadius.circular(
                              AppSpacing.radiusPill,
                            ),
                          ),
                          child: const Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Text(
                                'Browse available',
                                style: TextStyle(
                                  fontSize: 12,
                                  fontWeight: FontWeight.w600,
                                  color: Colors.white,
                                ),
                              ),
                              SizedBox(width: 4),
                              Icon(
                                Icons.arrow_forward_rounded,
                                size: 14,
                                color: Colors.white,
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 12),
                  Container(
                    width: 50,
                    height: 50,
                    decoration: const BoxDecoration(
                      color: AppColors.accent,
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(
                      Icons.arrow_outward_rounded,
                      color: Colors.white,
                      size: 24,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _CategoryChips extends ConsumerWidget {
  const _CategoryChips({required this.filters});

  final BrowseFilters filters;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    void setFilters(BrowseFilters next) =>
        ref.read(browseFiltersProvider.notifier).state = next;

    Widget chip({
      required String label,
      required bool selected,
      required VoidCallback onTap,
      IconData? icon,
    }) {
      return Padding(
        padding: const EdgeInsets.only(right: 8),
        child: FilterChip(
          selected: selected,
          showCheckmark: false,
          visualDensity: VisualDensity.compact,
          materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
          avatar: icon == null
              ? null
              : Icon(
                  icon,
                  size: 16,
                  color: selected ? Colors.white : AppColors.ink,
                ),
          label: Text(label),
          labelStyle: TextStyle(
            fontSize: 12.5,
            fontWeight: FontWeight.w600,
            color: selected ? Colors.white : AppColors.ink,
          ),
          backgroundColor: AppColors.surface,
          selectedColor: AppColors.ink,
          side: BorderSide(color: selected ? AppColors.ink : AppColors.line),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(AppSpacing.radiusPill),
          ),
          onSelected: (_) => onTap(),
        ),
      );
    }

    final quickAmenities = <String>['Wi-Fi', 'Aircon', 'Parking', 'Laundry'];

    return SizedBox(
      height: 40,
      child: ListView(
        scrollDirection: Axis.horizontal,
        children: [
          chip(
            label: 'All',
            icon: Icons.apps_rounded,
            selected: filters.activeCount == 0,
            onTap: () => setFilters(const BrowseFilters()),
          ),
          chip(
            label: 'Available',
            icon: Icons.meeting_room_outlined,
            selected: filters.availability == BrowseAvailability.availableOnly,
            onTap: () => setFilters(
              filters.copyWith(
                availability:
                    filters.availability == BrowseAvailability.availableOnly
                    ? BrowseAvailability.all
                    : BrowseAvailability.availableOnly,
              ),
            ),
          ),
          chip(
            label: 'Budget',
            icon: Icons.savings_outlined,
            selected: filters.priceRange == BrowsePriceRange.budget,
            onTap: () => setFilters(
              filters.copyWith(
                priceRange: filters.priceRange == BrowsePriceRange.budget
                    ? BrowsePriceRange.any
                    : BrowsePriceRange.budget,
              ),
            ),
          ),
          for (final type in RoomType.values)
            chip(
              label: type.label,
              icon: Icons.bed_outlined,
              selected: filters.types.contains(type),
              onTap: () {
                final next = {...filters.types};
                if (next.contains(type)) {
                  next.remove(type);
                } else {
                  next.add(type);
                }
                setFilters(filters.copyWith(types: next));
              },
            ),
          for (final amenity in quickAmenities)
            chip(
              label: amenity,
              selected: filters.amenities.contains(amenity),
              onTap: () {
                final next = {...filters.amenities};
                if (next.contains(amenity)) {
                  next.remove(amenity);
                } else {
                  next.add(amenity);
                }
                setFilters(filters.copyWith(amenities: next));
              },
            ),
        ],
      ),
    );
  }
}

class _FiltersSheet extends StatefulWidget {
  const _FiltersSheet({required this.initial});

  final BrowseFilters initial;

  @override
  State<_FiltersSheet> createState() => _FiltersSheetState();
}

class _FiltersSheetState extends State<_FiltersSheet> {
  late BrowseAvailability _availability = widget.initial.availability;
  late BrowsePriceRange _priceRange = widget.initial.priceRange;
  late Set<String> _amenities = {...widget.initial.amenities};
  late Set<RoomType> _types = {...widget.initial.types};

  @override
  Widget build(BuildContext context) {
    final bottom = MediaQuery.viewPaddingOf(context).bottom;

    return SafeArea(
      top: false,
      child: Padding(
        padding: EdgeInsets.fromLTRB(20, 8, 20, 16 + bottom),
        child: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Center(
                child: Container(
                  width: 40,
                  height: 4,
                  decoration: BoxDecoration(
                    color: AppColors.line,
                    borderRadius: BorderRadius.circular(99),
                  ),
                ),
              ),
              const SizedBox(height: 16),
              Row(
                children: [
                  Expanded(
                    child: Text(
                      'Filter houses',
                      style: AppTextStyles.screenTitle.copyWith(fontSize: 20),
                    ),
                  ),
                  TextButton(
                    onPressed: () => setState(() {
                      _availability = BrowseAvailability.all;
                      _priceRange = BrowsePriceRange.any;
                      _amenities = <String>{};
                      _types = <RoomType>{};
                    }),
                    child: const Text('Reset'),
                  ),
                ],
              ),
              const SizedBox(height: 6),
              Text(
                'Narrow down places by availability, room type, price, and amenities.',
                style: AppTextStyles.caption,
              ),
              const SizedBox(height: 18),
              const _FilterLabel('Availability'),
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  for (final option in BrowseAvailability.values)
                    ChoiceChip(
                      label: Text(option.label),
                      selected: _availability == option,
                      onSelected: (_) => setState(() => _availability = option),
                      selectedColor: AppColors.ink,
                      labelStyle: TextStyle(
                        color: _availability == option
                            ? Colors.white
                            : AppColors.ink,
                        fontWeight: FontWeight.w600,
                      ),
                      backgroundColor: AppColors.surface,
                      side: BorderSide(
                        color: _availability == option
                            ? AppColors.ink
                            : AppColors.line,
                      ),
                    ),
                ],
              ),
              const SizedBox(height: 18),
              const _FilterLabel('Room type'),
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  for (final type in RoomType.values)
                    FilterChip(
                      label: Text(type.label),
                      selected: _types.contains(type),
                      onSelected: (_) => setState(() {
                        if (_types.contains(type)) {
                          _types.remove(type);
                        } else {
                          _types.add(type);
                        }
                      }),
                      selectedColor: AppColors.ink,
                      checkmarkColor: Colors.white,
                      labelStyle: TextStyle(
                        color: _types.contains(type)
                            ? Colors.white
                            : AppColors.ink,
                      ),
                      backgroundColor: AppColors.surface,
                      side: BorderSide(
                        color: _types.contains(type)
                            ? AppColors.ink
                            : AppColors.line,
                      ),
                    ),
                ],
              ),
              const SizedBox(height: 18),
              const _FilterLabel('Price range'),
              const SizedBox(height: 8),
              RadioGroup<BrowsePriceRange>(
                groupValue: _priceRange,
                onChanged: (v) =>
                    setState(() => _priceRange = v ?? BrowsePriceRange.any),
                child: Column(
                  children: [
                    for (final option in BrowsePriceRange.values)
                      RadioListTile<BrowsePriceRange>(
                        value: option,
                        dense: true,
                        contentPadding: EdgeInsets.zero,
                        activeColor: AppColors.ink,
                        title: Text(
                          option.label,
                          style: const TextStyle(fontWeight: FontWeight.w600),
                        ),
                        subtitle: Text(option.description),
                      ),
                  ],
                ),
              ),
              const SizedBox(height: 10),
              const _FilterLabel('Amenities'),
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  for (final amenity in Amenities.all)
                    FilterChip(
                      label: Text(amenity),
                      selected: _amenities.contains(amenity),
                      onSelected: (_) => setState(() {
                        if (_amenities.contains(amenity)) {
                          _amenities.remove(amenity);
                        } else {
                          _amenities.add(amenity);
                        }
                      }),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(
                          AppSpacing.radiusPill,
                        ),
                      ),
                      selectedColor: AppColors.ink,
                      checkmarkColor: Colors.white,
                      labelStyle: TextStyle(
                        color: _amenities.contains(amenity)
                            ? Colors.white
                            : AppColors.ink,
                      ),
                      backgroundColor: AppColors.surface,
                      side: BorderSide(
                        color: _amenities.contains(amenity)
                            ? AppColors.ink
                            : AppColors.line,
                      ),
                    ),
                ],
              ),
              const SizedBox(height: 20),
              SizedBox(
                width: double.infinity,
                child: FilledButton(
                  onPressed: () => Navigator.of(context).pop(
                    BrowseFilters(
                      availability: _availability,
                      priceRange: _priceRange,
                      amenities: _amenities,
                      types: _types,
                    ),
                  ),
                  style: FilledButton.styleFrom(
                    backgroundColor: AppColors.ink,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(vertical: 14),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(
                        AppSpacing.radiusPill,
                      ),
                    ),
                  ),
                  child: const Text('Apply filters'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _FilterLabel extends StatelessWidget {
  const _FilterLabel(this.text);
  final String text;

  @override
  Widget build(BuildContext context) {
    return Text(
      text,
      style: const TextStyle(
        fontSize: 14,
        fontWeight: FontWeight.w700,
        color: AppColors.ink,
      ),
    );
  }
}
