import 'package:flutter/material.dart';
import 'package:rentr/core/core.dart';
import 'package:rentr/app/theme/theme.dart';

/// Pill-shaped search bar. [onChanged] is debounced.
class SearchPillField extends StatefulWidget {
  const SearchPillField({
    super.key,
    required this.onChanged,
    this.controller,
    this.hint = 'Search by name or area',
    this.debounce = const Duration(milliseconds: 250),
    this.onFilterPressed,
    this.filterCount = 0,
    this.value,
  });

  final ValueChanged<String> onChanged;
  final TextEditingController? controller;
  final String hint;
  final Duration debounce;
  final VoidCallback? onFilterPressed;
  final int filterCount;

  /// When provided, the field syncs to this value (used for external clear).
  final String? value;

  @override
  State<SearchPillField> createState() => _SearchPillFieldState();
}

class _SearchPillFieldState extends State<SearchPillField> {
  late final TextEditingController _controller =
      widget.controller ?? TextEditingController();
  late final Debouncer _debouncer = Debouncer(delay: widget.debounce);

  @override
  void didUpdateWidget(covariant SearchPillField oldWidget) {
    super.didUpdateWidget(oldWidget);
    final value = widget.value;
    // Only sync on an actual external change (e.g. "Clear all"). Comparing
    // against the previous value avoids wiping in-flight typing when the
    // parent rebuilds for unrelated reasons before the debounce fires.
    if (value != null &&
        value != oldWidget.value &&
        value != _controller.text) {
      _controller.value = TextEditingValue(
        text: value,
        selection: TextSelection.collapsed(offset: value.length),
      );
    }
  }

  @override
  void dispose() {
    _debouncer.dispose();
    if (widget.controller == null) _controller.dispose();
    super.dispose();
  }

  void _clear() {
    _debouncer.cancel();
    _controller.clear();
    setState(() {});
    widget.onChanged('');
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 44,
      padding: const EdgeInsets.only(left: 14, right: 4),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(AppSpacing.radiusPill),
        border: Border.all(color: AppColors.ink, width: 1.0),
      ),
      child: Row(
        children: [
          const Icon(
            Icons.search_rounded,
            color: Color.fromARGB(255, 11, 11, 11),
            size: 22,
          ),
          const SizedBox(width: 8),
          Expanded(
            child: TextField(
              controller: _controller,
              textInputAction: TextInputAction.search,
              onChanged: (value) {
                setState(() {});
                _debouncer.run(() => widget.onChanged(value));
              },
              decoration: InputDecoration(
                hintText: widget.hint,
                hintStyle: const TextStyle(color: AppColors.mute),
                filled: false,
                isDense: true,
                border: InputBorder.none,
                enabledBorder: InputBorder.none,
                focusedBorder: InputBorder.none,
                contentPadding: EdgeInsets.zero,
              ),
            ),
          ),
          if (_controller.text.isNotEmpty)
            IconButton(
              tooltip: 'Clear search',
              icon: const Icon(Icons.close_rounded, size: 20),
              onPressed: _clear,
            ),
          if (widget.onFilterPressed != null)
            _FilterButton(
              count: widget.filterCount,
              onPressed: widget.onFilterPressed!,
            ),
        ],
      ),
    );
  }
}

class _FilterButton extends StatelessWidget {
  const _FilterButton({required this.count, required this.onPressed});

  final int count;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final active = count > 0;
    return Padding(
      padding: const EdgeInsets.only(right: 2),
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          IconButton(
            tooltip: 'Filters',
            onPressed: onPressed,
            icon: Icon(
              Icons.tune_rounded,
              size: 20,
              color: active ? AppColors.ink : AppColors.mute,
            ),
          ),
          if (active)
            Positioned(
              right: 6,
              top: 6,
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 1),
                constraints: const BoxConstraints(minWidth: 16),
                decoration: BoxDecoration(
                  color: AppColors.ink,
                  borderRadius: BorderRadius.circular(999),
                ),
                child: Text(
                  '$count',
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 9,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}
