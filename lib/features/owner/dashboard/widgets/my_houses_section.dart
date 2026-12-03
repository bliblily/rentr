import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:rentr/app/router/route_names.dart';
import 'package:rentr/app/theme/theme.dart';
import 'package:rentr/models/models.dart';
import 'package:rentr/shared/shared.dart';
import '../../boarding_houses/widgets/house_menu.dart';

/// The owner's houses as image cards (3-dot menu: edit, delete). Tap to open.
class MyHousesSection extends ConsumerWidget {
  const MyHousesSection({super.key, required this.houses});

  final List<BoardingHouse> houses;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    if (houses.isEmpty) {
      return AppCard(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('No boarding houses yet', style: TextStyle(fontWeight: FontWeight.w600)),
            const SizedBox(height: 4),
            Text('Add your first one with photos and details.', style: AppTextStyles.caption),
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
        for (final house in houses)
          Padding(
            padding: const EdgeInsets.only(bottom: 12),
            child: HouseImageCard(
              title: house.name,
              address: house.address,
              imageUrls: house.photoUrls,
              onTap: () => context.push(RouteNames.ownerHouse(house.id)),
              onMenuPressed: () => showHouseMenu(context, ref, house),
            ),
          ),
      ],
    );
  }
}
