import 'package:flutter/material.dart';
import 'package:rentr/app/theme/theme.dart';

/// Generic dropdown with an optional label above it.
class DropdownField<T> extends StatelessWidget {
  const DropdownField({
    super.key,
    required this.items,
    required this.labelOf,
    required this.onChanged,
    this.value,
    this.label,
    this.hint,
    this.validator,
  });

  final List<T> items;
  final String Function(T item) labelOf;
  final ValueChanged<T?>? onChanged;
  final T? value;
  final String? label;
  final String? hint;
  final FormFieldValidator<T>? validator;

  @override
  Widget build(BuildContext context) {
    final field = DropdownButtonFormField<T>(
      // Rebuild when the value changes from outside (initialValue is read once).
      key: ValueKey(value),
      initialValue: value,
      isExpanded: true,
      validator: validator,
      onChanged: onChanged,
      hint: hint == null ? null : Text(hint!),
      borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
      items: [
        for (final item in items) DropdownMenuItem<T>(value: item, child: Text(labelOf(item))),
      ],
    );
    if (label == null) return field;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label!, style: AppTextStyles.caption),
        const SizedBox(height: 6),
        field,
      ],
    );
  }
}
