import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:rentr/app/theme/theme.dart';
import 'package:rentr/core/core.dart';
import 'package:rentr/models/models.dart';
import 'package:rentr/shared/shared.dart';
import 'package:rentr/providers/providers.dart';

import '../providers/room_form_controller.dart';
import '../providers/room_providers.dart';

/// Add ([roomId] null) or edit a room of [houseId].
class RoomFormScreen extends ConsumerWidget {
  const RoomFormScreen({super.key, required this.houseId, this.roomId});

  final String houseId;
  final String? roomId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final id = roomId;
    if (id == null) return _RoomForm(houseId: houseId);

    return ref.watch(roomByIdProvider((houseId: houseId, roomId: id))).when(
          loading: () => const Scaffold(body: LoadingView()),
          error: (e, _) => Scaffold(appBar: AppBar(), body: ErrorView(error: e)),
          data: (room) => room == null
              ? Scaffold(appBar: AppBar(), body: const EmptyState(title: 'Room not found'))
              : _RoomForm(houseId: houseId, initial: room),
        );
  }
}

class _RoomForm extends ConsumerStatefulWidget {
  const _RoomForm({required this.houseId, this.initial});

  final String houseId;
  final Room? initial;

  @override
  ConsumerState<_RoomForm> createState() => _RoomFormState();
}

class _RoomFormState extends ConsumerState<_RoomForm> {
  final _formKey = GlobalKey<FormState>();
  late final _label = TextEditingController(text: widget.initial?.label ?? _suggestedLabel());
  late final _rate = TextEditingController(text: _plain(widget.initial?.monthlyRate));
  late final _capacity = TextEditingController(text: '${widget.initial?.capacity ?? 1}');
  late final _description = TextEditingController(text: widget.initial?.description);
  late RoomType _type = widget.initial?.type ?? RoomType.single;
  late List<String> _amenities = [...?widget.initial?.amenities];
  late List<PhotoItem> _photos = [
    for (final url in widget.initial?.photoUrls ?? const <String>[]) PhotoItem.network(url),
  ];

  String _suggestedLabel() {
    final count = ref.read(roomsOfHouseProvider(widget.houseId)).valueOrNull?.length ?? 0;
    return 'Room ${count + 1}';
  }

  static String _plain(num? n) => n == null ? '' : (n % 1 == 0 ? '${n.toInt()}' : '$n');

  @override
  void dispose() {
    for (final c in [_label, _rate, _capacity, _description]) {
      c.dispose();
    }
    super.dispose();
  }

  Future<void> _save() async {
    context.unfocus();
    if (!_formKey.currentState!.validate()) return;
    final ok = await ref.read(roomFormControllerProvider.notifier).save(RoomDraft(
          id: widget.initial?.id,
          houseId: widget.houseId,
          label: _label.text.trim(),
          type: _type,
          monthlyRate: num.parse(_rate.text.replaceAll(',', '').trim()),
          capacity: int.parse(_capacity.text.trim()),
          description: _description.text.trim(),
          amenities: _amenities,
          photos: _photos,
          status: widget.initial?.status ?? RoomStatus.vacant,
        ));
    if (!mounted || !ok) return;
    context.showSuccess(widget.initial == null ? 'Room added' : 'Changes saved');
    context.pop();
  }

  @override
  Widget build(BuildContext context) {
    listenForErrors(context, ref, roomFormControllerProvider);
    final loading = ref.watch(roomFormControllerProvider).isLoading;
    final isNew = widget.initial == null;
    const gap = SizedBox(height: 14);

    return Scaffold(
      appBar: AppBar(title: Text(isNew ? 'Add room' : 'Edit room')),
      body: SafeArea(
        child: Form(
          key: _formKey,
          child: ListView(
            padding: const EdgeInsets.fromLTRB(22, 8, 22, 32),
            children: [
              const SectionHeader(title: 'Photos'),
              Text('Up to ${ImageUtils.maxRoomPhotos} photos.', style: AppTextStyles.caption),
              const SizedBox(height: 12),
              PhotoPickerGrid(
                items: _photos,
                maxPhotos: ImageUtils.maxRoomPhotos,
                onChanged: (v) => setState(() => _photos = v),
              ),
              const SizedBox(height: 24),
              const SectionHeader(title: 'Details'),
              AppTextField(
                controller: _label,
                label: 'Room name',
                hint: 'e.g. Room 4',
                validator: (v) => Validators.required(v, 'Room name'),
              ),
              gap,
              DropdownField<RoomType>(
                label: 'Type',
                items: RoomType.values,
                labelOf: (t) => t.label,
                value: _type,
                onChanged: (t) => setState(() => _type = t ?? _type),
              ),
              gap,
              AppTextField(
                controller: _rate,
                label: 'Monthly rate (PHP)',
                hint: 'e.g. 3500',
                keyboardType: const TextInputType.numberWithOptions(decimal: true),
                validator: (v) => Validators.positiveNumber(v, 'Rate'),
              ),
              gap,
              AppTextField(
                controller: _capacity,
                label: 'Capacity (people)',
                keyboardType: TextInputType.number,
                validator: (v) {
                  final n = int.tryParse((v ?? '').trim());
                  return (n == null || n < 1 || n > 20) ? 'Enter a number from 1 to 20' : null;
                },
              ),
              gap,
              AppTextField(
                controller: _description,
                label: 'Description',
                hint: 'Window, bathroom, furniture...',
                minLines: 2,
                maxLines: 5,
                textCapitalization: TextCapitalization.sentences,
              ),
              const SizedBox(height: 24),
              const SectionHeader(title: 'Amenities'),
              AmenityChipSelector(
                selected: _amenities,
                onChanged: (v) => setState(() => _amenities = v),
              ),
              const SizedBox(height: 24),
              PrimaryButton(
                label: isNew ? 'Add room' : 'Save changes',
                loading: loading,
                onPressed: _save,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
