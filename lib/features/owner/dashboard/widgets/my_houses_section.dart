import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:rentr/app/router/route_names.dart';
import 'package:rentr/app/theme/theme.dart';
import 'package:rentr/models/models.dart';
import 'package:rentr/shared/shared.dart';
import '../../boarding_houses/widgets/house_menu.dart';

/// The owner's houses as image cards (3-dot menu: edit, delete). Tap to open.
class MyHousesSection extends ConsumerStatefulWidget {
  const MyHousesSection({super.key, required this.houses});

  final List<BoardingHouse> houses;

  @override
  ConsumerState<MyHousesSection> createState() => _MyHousesSectionState();
}

class _MyHousesSectionState extends ConsumerState<MyHousesSection> {
  late final PageController _controller = PageController(
    viewportFraction: 0.88,
  );
  int _currentPage = 0;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final ref = this.ref;
    final houses = widget.houses;
    if (houses.isEmpty) {
      return AppCard(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'No boarding houses yet',
              style: TextStyle(fontWeight: FontWeight.w600),
            ),
            const SizedBox(height: 4),
            Text(
              'Add your first one with photos and details.',
              style: AppTextStyles.caption,
            ),
            const SizedBox(height: 12),
            PrimaryButton(
              label: 'Add boarding house',
              expand: false,
              onPressed: () => openAddHouse(context, ref),
            ),
          ],
        ),
      );
    }
    return Column(
      children: [
        SizedBox(
          height: 190,
          child: PageView.builder(
            controller: _controller,
            itemCount: houses.length,
            onPageChanged: (index) => setState(() => _currentPage = index),
            itemBuilder: (context, index) {
              final house = houses[index];
              return Padding(
                padding: const EdgeInsets.only(right: 10, bottom: 8),
                child: HouseImageCard(
                  title: house.name,
                  address: house.address,
                  imageUrls: house.photoUrls,
                  onTap: () => context.push(RouteNames.ownerHouse(house.id)),
                  onMenuPressed: () => showHouseMenu(context, ref, house),
                ),
              );
            },
          ),
        ),
        if (houses.length > 1)
          Padding(
            padding: const EdgeInsets.only(top: 8),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                for (var index = 0; index < houses.length; index++)
                  AnimatedContainer(
                    duration: const Duration(milliseconds: 180),
                    margin: const EdgeInsets.symmetric(horizontal: 4),
                    width: index == _currentPage ? 18 : 8,
                    height: 8,
                    decoration: BoxDecoration(
                      color: index == _currentPage
                          ? AppColors.accent
                          : AppColors.line,
                      borderRadius: BorderRadius.circular(
                        AppSpacing.radiusPill,
                      ),
                    ),
                  ),
              ],
            ),
          ),
      ],
    );
  }
}
