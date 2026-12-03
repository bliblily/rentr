import 'package:flutter/material.dart';
import 'package:rentr/core/core.dart';
import 'package:rentr/app/theme/theme.dart';

/// Tap-to-toggle amenity chips.
class AmenityChipSelector extends StatelessWidget {
  const AmenityChipSelector({
    super.key,
    required this.selected,
    required this.onChanged,
    this.options = Amenities.all,
  });

  final List<String> selected;
  final ValueChanged<List<String>> onChanged;
  final List<String> options;

  @override
  Widget build(BuildContext context) {
    return Wrap(
      spacing: 8,
      runSpacing: 8,
      children: [
        for (final option in options)
          FilterChip(
            label: Text(option),
            selected: selected.contains(option),
            showCheckmark: false,
            selectedColor: AppColors.ink,
            backgroundColor: AppColors.surface,
            shape: const StadiumBorder(),
            side: BorderSide(
              color: selected.contains(option) ? AppColors.ink : AppColors.fieldBorder,
            ),
            labelStyle: TextStyle(
              fontSize: 13,
              color: selected.contains(option) ? Colors.white : AppColors.ink,
            ),
            onSelected: (isOn) {
              final next = [...selected];
              if (isOn) {
                next.add(option);
              } else {
                next.remove(option);
              }
              onChanged(next);
            },
          ),
      ],
    );
  }
}
