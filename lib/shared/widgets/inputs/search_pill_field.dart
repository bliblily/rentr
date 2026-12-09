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
  });

  final ValueChanged<String> onChanged;
  final TextEditingController? controller;
  final String hint;
  final Duration debounce;

  @override
  State<SearchPillField> createState() => _SearchPillFieldState();
}

class _SearchPillFieldState extends State<SearchPillField> {
  late final TextEditingController _controller = widget.controller ?? TextEditingController();
  late final Debouncer _debouncer = Debouncer(delay: widget.debounce);

  @override
  void dispose() {
    _debouncer.dispose();
    if (widget.controller == null) _controller.dispose();
    super.dispose();
  }

  void _clear() {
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
          const Icon(Icons.search_rounded, color: Color.fromARGB(255, 11, 11, 11), size: 22),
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
        ],
      ),
    );
  }
}
