import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:rentr/models/models.dart';
import 'package:rentr/providers/providers.dart';
import 'package:rentr/shared/shared.dart';
import 'package:flutter/material.dart';

/// Dropdown to choose which of the owner's houses a screen is showing.
class HouseSwitcher extends ConsumerWidget {
  const HouseSwitcher({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final houses = ref.watch(ownerHousesProvider).valueOrNull ?? const <BoardingHouse>[];
    final selected = ref.watch(selectedHouseProvider);
    if (houses.isEmpty || selected == null) return const SizedBox.shrink();

    final names = {for (final h in houses) h.id: h.name};
    return DropdownField<String>(
      items: names.keys.toList(),
      labelOf: (id) => names[id] ?? '',
      value: selected.id,
      onChanged: (id) => ref.read(selectedHouseIdProvider.notifier).state = id,
    );
  }
}
