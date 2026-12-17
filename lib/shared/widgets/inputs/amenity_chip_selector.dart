import 'package:flutter/material.dart';
import 'package:rentr/core/core.dart';
import 'package:rentr/app/theme/theme.dart';

import '../house/amenity_icon_data.dart';

/// Tap-to-toggle amenity icons.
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
    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      itemCount: options.length,
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 4,
        crossAxisSpacing: 6,
        mainAxisSpacing: 12,
        mainAxisExtent: 82,
      ),
      itemBuilder: (context, index) {
        final option = options[index];
        return _AmenityOption(
          label: option,
          selected: selected.contains(option),
          onTap: () {
            final next = [...selected];
            if (next.contains(option)) {
              next.remove(option);
            } else {
              next.add(option);
            }
            onChanged(next);
          },
        );
      },
    );
  }
}

class _AmenityOption extends StatelessWidget {
  const _AmenityOption({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      selected: selected,
      label: label,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(AppSpacing.radiusSm),
        child: SizedBox(
          width: double.infinity,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              SizedBox(
                width: 46,
                height: 46,
                child: Stack(
                  clipBehavior: Clip.none,
                  children: [
                    AnimatedContainer(
                      duration: const Duration(milliseconds: 150),
                      width: 44,
                      height: 44,
                      decoration: BoxDecoration(
                        color: AppColors.ink,
                        shape: BoxShape.circle,
                        border: Border.all(
                          color: selected ? AppColors.accent : AppColors.ink,
                          width: selected ? 2 : 0,
                        ),
                      ),
                      child: Icon(
                        AmenityIconData.forAmenity(label),
                        size: 20,
                        color: Colors.white,
                      ),
                    ),
                    if (selected)
                      Positioned(
                        top: -1,
                        right: -1,
                        child: Container(
                          width: 16,
                          height: 16,
                          decoration: const BoxDecoration(
                            color: AppColors.accent,
                            shape: BoxShape.circle,
                          ),
                          child: const Icon(
                            Icons.check_rounded,
                            size: 11,
                            color: Colors.white,
                          ),
                        ),
                      ),
                  ],
                ),
              ),
              const SizedBox(height: 5),
              Text(
                label,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                textAlign: TextAlign.center,
                style: AppTextStyles.caption.copyWith(
                  fontSize: 10,
                  fontWeight: selected ? FontWeight.w600 : FontWeight.w400,
                  color: selected ? AppColors.ink : AppColors.mute,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
