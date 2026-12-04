import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:rentr/app/theme/theme.dart';
import 'package:rentr/core/core.dart';
import 'package:rentr/models/models.dart';
import 'package:rentr/providers/providers.dart';
import 'package:rentr/shared/shared.dart';

import '../../browse/providers/browse_providers.dart';
import '../providers/inquiry_providers.dart';

/// Ask the owner a question about a house, or about one room when [roomId] is set.
class SendInquiryScreen extends ConsumerStatefulWidget {
  const SendInquiryScreen({super.key, required this.houseId, this.roomId});

  final String houseId;
  final String? roomId;

  @override
  ConsumerState<SendInquiryScreen> createState() => _SendInquiryScreenState();
}

class _SendInquiryScreenState extends ConsumerState<SendInquiryScreen> {
  final _formKey = GlobalKey<FormState>();
  final _message = TextEditingController();

  @override
  void dispose() {
    _message.dispose();
    super.dispose();
  }

  Future<void> _send(BoardingHouse house, Room? room) async {
    context.unfocus();
    if (!_formKey.currentState!.validate()) return;
    final ok = await ref.read(inquiryControllerProvider.notifier).send(
          house: house,
          room: room,
          message: _message.text.trim(),
        );
    if (!mounted || !ok) return;
    context.showSuccess('Inquiry sent. The owner\'s reply will show under Applications.');
    context.pop();
  }

  @override
  Widget build(BuildContext context) {
    listenForErrors(context, ref, inquiryControllerProvider);
    final loading = ref.watch(inquiryControllerProvider).isLoading;
    final house = ref.watch(tenantHouseProvider(widget.houseId));
    final roomId = widget.roomId;
    final AsyncValue<Room?> room = roomId == null
        ? const AsyncData<Room?>(null)
        : ref.watch(tenantRoomProvider((houseId: widget.houseId, roomId: roomId)));

    return Scaffold(
      appBar: AppBar(title: const Text('Send inquiry')),
      body: () {
        final error = house.error ?? room.error;
        if (error != null) return ErrorView(error: error);
        if (!house.hasValue || !room.hasValue) return const LoadingView();
        final h = house.valueOrNull;
        if (h == null) return const EmptyState(title: 'House not found');
        final r = room.valueOrNull;

        return SafeArea(
          child: Form(
            key: _formKey,
            child: ListView(
              padding: const EdgeInsets.fromLTRB(22, 8, 22, 32),
              children: [
                Text(
                  'To the owner of ${h.name}${r == null ? '' : ' · ${r.label}'}',
                  style: AppTextStyles.caption,
                ),
                const SizedBox(height: 16),
                AppTextField(
                  controller: _message,
                  label: 'Your question',
                  hint: 'e.g. Is the room still available from next month?',
                  minLines: 4,
                  maxLines: 8,
                  maxLength: 500,
                  textCapitalization: TextCapitalization.sentences,
                  validator: (v) => Validators.required(v, 'Message'),
                ),
                const SizedBox(height: 16),
                PrimaryButton(
                  label: 'Send inquiry',
                  loading: loading,
                  onPressed: () => _send(h, r),
                ),
              ],
            ),
          ),
        );
      }(),
    );
  }
}
