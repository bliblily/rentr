import 'package:flutter/material.dart';
import 'package:rentr/app/theme/theme.dart';
import 'package:rentr/shared/shared.dart';

/// Bottom sheet that asks for an optional message before applying.
abstract final class ApplyRoomSheet {
  /// Returns the message (may be empty) when the tenant sends, or null if dismissed.
  static Future<String?> show(
    BuildContext context, {
    required String houseName,
    required String roomLabel,
  }) {
    return showModalBottomSheet<String>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      backgroundColor: AppColors.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(AppSpacing.radiusXl)),
      ),
      builder: (_) => _ApplySheet(houseName: houseName, roomLabel: roomLabel),
    );
  }
}

class _ApplySheet extends StatefulWidget {
  const _ApplySheet({required this.houseName, required this.roomLabel});

  final String houseName;
  final String roomLabel;

  @override
  State<_ApplySheet> createState() => _ApplySheetState();
}

class _ApplySheetState extends State<_ApplySheet> {
  final _message = TextEditingController();

  @override
  void dispose() {
    _message.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.fromLTRB(22, 0, 22, 22 + MediaQuery.viewInsetsOf(context).bottom),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Apply for ${widget.roomLabel}', style: AppTextStyles.screenTitle),
          Text(widget.houseName, style: AppTextStyles.caption),
          const SizedBox(height: 16),
          AppTextField(
            controller: _message,
            label: 'Message to the owner (optional)',
            hint: 'Introduce yourself, ask about move-in dates...',
            minLines: 3,
            maxLines: 5,
            maxLength: 300,
            textCapitalization: TextCapitalization.sentences,
          ),
          const SizedBox(height: 16),
          PrimaryButton(
            label: 'Send application',
            onPressed: () => Navigator.pop(context, _message.text.trim()),
          ),
        ],
      ),
    );
  }
}