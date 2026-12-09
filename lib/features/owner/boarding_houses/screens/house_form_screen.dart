import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:rentr/app/theme/theme.dart';
import 'package:rentr/core/core.dart';
import 'package:rentr/models/models.dart';
import 'package:rentr/shared/shared.dart';
import 'package:rentr/providers/providers.dart';

import '../providers/house_form_controller.dart';
import '../providers/house_providers.dart';

/// Add ([houseId] null) or edit a boarding house.
class HouseFormScreen extends ConsumerWidget {
  const HouseFormScreen({super.key, this.houseId});

  final String? houseId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final id = houseId;
    if (id == null) return const _HouseForm();

    return ref.watch(houseByIdProvider(id)).when(
          loading: () => const Scaffold(body: LoadingView()),
          error: (e, _) => Scaffold(appBar: AppBar(), body: ErrorView(error: e)),
          data: (house) => house == null
              ? Scaffold(appBar: AppBar(), body: const EmptyState(title: 'House not found'))
              : _HouseForm(initial: house),
        );
  }
}

class _HouseForm extends ConsumerStatefulWidget {
  const _HouseForm({this.initial});

  final BoardingHouse? initial;

  @override
  ConsumerState<_HouseForm> createState() => _HouseFormState();
}

class _HouseFormState extends ConsumerState<_HouseForm> {
  final _formKey = GlobalKey<FormState>();
  late final _name = TextEditingController(text: widget.initial?.name);
  late final _address = TextEditingController(text: widget.initial?.address);
  late final _description = TextEditingController(text: widget.initial?.description);
  late final _phone = TextEditingController(text: widget.initial?.contactNumber);
  late final _curfew = TextEditingController(text: widget.initial?.curfew);
  late final _rules = TextEditingController(text: widget.initial?.rules);
  late List<PhotoItem> _photos = [
    for (final url in widget.initial?.photoUrls ?? const <String>[]) PhotoItem.network(url),
  ];
  late List<String> _amenities = [...?widget.initial?.amenities];
  late bool _published = widget.initial?.isPublished ?? true;

  @override
  void dispose() {
    for (final c in [_name, _address, _description, _phone, _curfew, _rules]) {
      c.dispose();
    }
    super.dispose();
  }

  Future<void> _save() async {
    context.unfocus();
    if (!_formKey.currentState!.validate()) return;
    final ok = await ref.read(houseFormControllerProvider.notifier).save(HouseDraft(
          id: widget.initial?.id,
          name: _name.text.trim(),
          address: _address.text.trim(),
          description: _description.text.trim(),
          contactNumber: _phone.text.trim(),
          curfew: _curfew.text.trim(),
          rules: _rules.text.trim(),
          amenities: _amenities,
          photos: _photos,
          isPublished: _published,
        ));
    if (!mounted || !ok) return;
    context.showSuccess(widget.initial == null ? 'Boarding house added' : 'Changes saved');
    context.pop();
  }

  @override
  Widget build(BuildContext context) {
    listenForErrors(context, ref, houseFormControllerProvider);
    final loading = ref.watch(houseFormControllerProvider).isLoading;
    final isNew = widget.initial == null;
    const gap = SizedBox(height: 14);

    return Scaffold(
      appBar: AppBar(title: Text(isNew ? 'Add boarding house' : 'Edit boarding house')),
      body: SafeArea(
        child: Form(
          key: _formKey,
          child: ListView(
            padding: const EdgeInsets.fromLTRB(22, 8, 22, 32),
            children: [
              const SectionHeader(title: 'Photos'),
              Text(
                'Up to ${ImageUtils.maxHousePhotos} photos. The first one is the cover. '
                'Long-press a photo to make it the cover.',
                style: AppTextStyles.caption,
              ),
              const SizedBox(height: 12),
              PhotoPickerGrid(items: _photos, onChanged: (v) => setState(() => _photos = v)),
              const SizedBox(height: 24),
              const SectionHeader(title: 'Details'),
              SizedBox(
                width: double.infinity,
                child: AppTextField(
                  controller: _name,
                  label: 'Name',
                  hint: 'e.g. Sunrise Boarding House',
                  textCapitalization: TextCapitalization.words,
                  validator: (v) => Validators.required(v, 'Name'),
                ),
              ),
              gap,
              SizedBox(
                width: double.infinity,
                child: AppTextField(
                  controller: _address,
                  label: 'Address',
                  hint: 'Street, barangay, city',
                  textCapitalization: TextCapitalization.words,
                  validator: (v) => Validators.required(v, 'Address'),
                ),
              ),
              gap,
              SizedBox(
                width: double.infinity,
                child: AppTextField(
                  controller: _description,
                  label: 'Description',
                  hint: 'Tell tenants about the place',
                  minLines: 3,
                  maxLines: 6,
                  textCapitalization: TextCapitalization.sentences,
                ),
              ),
              gap,
              SizedBox(
                width: double.infinity,
                child: AppTextField(
                  controller: _phone,
                  label: 'Contact number',
                  hint: '09XX XXX XXXX',
                  keyboardType: TextInputType.phone,
                  validator: Validators.phone,
                ),
              ),
              gap,
              SizedBox(
                width: double.infinity,
                child: AppTextField(
                  controller: _curfew,
                  label: 'Curfew',
                  hint: 'e.g. 10:00 PM, or None',
                ),
              ),
              const SizedBox(height: 24),
              const SectionHeader(title: 'Amenities'),
              AmenityChipSelector(
                selected: _amenities,
                onChanged: (v) => setState(() => _amenities = v),
              ),
              const SizedBox(height: 24),
              SizedBox(
                width: double.infinity,
                child: AppTextField(
                  controller: _rules,
                  label: 'House rules',
                  hint: 'One rule per line',
                  minLines: 3,
                  maxLines: 8,
                  textCapitalization: TextCapitalization.sentences,
                ),
              ),
              const SizedBox(height: 16),
              AppCard(
                padding: const EdgeInsets.symmetric(horizontal: 8),
                child: SwitchListTile.adaptive(
                  value: _published,
                  onChanged: (v) => setState(() => _published = v),
                  title: const Text('Visible to tenants'),
                  subtitle: Text('Show this house in Browse', style: AppTextStyles.caption),
                ),
              ),
              const SizedBox(height: 24),
              PrimaryButton(
                label: isNew ? 'Add boarding house' : 'Save changes',
                loading: loading,
                onPressed: _save,
              ),
              if (loading) ...[
                const SizedBox(height: 8),
                Text(
                  'Saving. New photos are uploading...',
                  textAlign: TextAlign.center,
                  style: AppTextStyles.caption,
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
