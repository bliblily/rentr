import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:rentr/app/theme/theme.dart';
import 'package:rentr/core/core.dart';
import 'package:rentr/models/models.dart';
import 'package:rentr/providers/providers.dart';
import 'package:rentr/shared/shared.dart';

import '../../boarding_houses/providers/house_providers.dart';
import '../../rooms/providers/room_providers.dart';
import '../providers/tenants_controller.dart';

/// Adds a tenant who already lives in a vacant room and has no Rentr account.
class AddExistingTenantScreen extends ConsumerStatefulWidget {
  const AddExistingTenantScreen({super.key, required this.houseId});

  final String houseId;

  @override
  ConsumerState<AddExistingTenantScreen> createState() =>
      _AddExistingTenantScreenState();
}

class _AddExistingTenantScreenState
    extends ConsumerState<AddExistingTenantScreen> {
  final _formKey = GlobalKey<FormState>();
  final _name = TextEditingController();
  final _email = TextEditingController();
  final _rate = TextEditingController();
  final _deposit = TextEditingController(text: '0');
  DateTime _moveIn = DateTime.now();
  late final _moveInText = TextEditingController(text: _moveIn.shortDate);
  String? _roomId;

  @override
  void dispose() {
    for (final c in [_name, _email, _rate, _deposit, _moveInText]) {
      c.dispose();
    }
    super.dispose();
  }

  static String _plain(num n) => n % 1 == 0 ? '${n.toInt()}' : '$n';

  Future<void> _pickDate() async {
    final now = DateTime.now();
    final picked = await showDatePicker(
      context: context,
      initialDate: _moveIn,
      firstDate: DateTime(now.year - 5),
      lastDate: now.add(const Duration(days: 60)),
    );
    if (picked == null) return;
    setState(() {
      _moveIn = picked;
      _moveInText.text = picked.shortDate;
    });
  }

  Future<void> _save(BoardingHouse house, List<Room> vacant) async {
    context.unfocus();
    if (!_formKey.currentState!.validate()) return;
    final room = vacant.firstWhere((r) => r.id == _roomId);
    final deposit = _deposit.text.replaceAll(',', '').trim();

    final ok = await ref
        .read(tenantsControllerProvider.notifier)
        .addManualTenant(
          house: house,
          room: room,
          tenantName: _name.text.trim(),
          tenantEmail: _email.text.trim().toLowerCase(),
          terms: TenancyTerms(
            monthlyRate: num.parse(_rate.text.replaceAll(',', '').trim()),
            dueDay: _moveIn.day,
            deposit: deposit.isEmpty ? 0 : num.parse(deposit),
            moveInDate: _moveIn,
          ),
        );
    if (!mounted || !ok) return;
    context.showSuccess(
      'Tenant added. Ask them to verify this email and open Claim rental.',
    );
    context.pop();
  }

  @override
  Widget build(BuildContext context) {
    listenForErrors(context, ref, tenantsControllerProvider);
    final loading = ref.watch(tenantsControllerProvider).isLoading;
    final house = ref.watch(houseByIdProvider(widget.houseId));
    final rooms = ref.watch(roomsOfHouseProvider(widget.houseId));

    return Scaffold(
      appBar: AppBar(title: const Text('Add tenant')),
      body: house.when(
        loading: () => const LoadingView(),
        error: (e, _) => ErrorView(error: e),
        data: (h) => rooms.when(
          loading: () => const LoadingView(),
          error: (e, _) => ErrorView(error: e),
          data: (all) {
            final vacant = all.where((r) => r.isVacant).toList();
            if (h == null) return const EmptyState(title: 'House not found');
            if (vacant.isEmpty) {
              return const EmptyState(
                title: 'No vacant rooms',
                message:
                    'Add a room, or end a tenancy, before adding a tenant.',
                icon: Icons.meeting_room_outlined,
              );
            }
            // First time only: select the first vacant room and prefill its rate.
            if (_roomId == null || !vacant.any((r) => r.id == _roomId)) {
              _roomId = vacant.first.id;
              _rate.text = _plain(vacant.first.monthlyRate);
            }
            return _form(h, vacant, loading);
          },
        ),
      ),
    );
  }

  Widget _form(BoardingHouse house, List<Room> vacant, bool loading) {
    const gap = SizedBox(height: 14);
    final labels = {for (final r in vacant) r.id: r.label};

    return SafeArea(
      child: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(22, 8, 22, 32),
          children: [
            Text(
              'For someone who already lives here and does not use Rentr yet. '
              'They can create a tenant account with the email below, verify it, '
              'then claim this rental.',
              style: AppTextStyles.caption,
            ),
            const SizedBox(height: 16),
            AppTextField(
              controller: _name,
              label: 'Tenant name',
              textCapitalization: TextCapitalization.words,
              validator: (v) => Validators.required(v, 'Name'),
            ),
            gap,
            AppTextField(
              controller: _email,
              label: 'Tenant email',
              hint: 'Email they will use to sign up',
              keyboardType: TextInputType.emailAddress,
              textInputAction: TextInputAction.next,
              autofillHints: const [AutofillHints.email],
              validator: Validators.email,
            ),
            gap,
            DropdownField<String>(
              label: 'Room',
              items: labels.keys.toList(),
              labelOf: (id) => labels[id] ?? '',
              value: _roomId,
              onChanged: (id) {
                if (id == null) return;
                setState(() {
                  _roomId = id;
                  _rate.text = _plain(
                    vacant.firstWhere((r) => r.id == id).monthlyRate,
                  );
                });
              },
            ),
            gap,
            AppTextField(
              controller: _rate,
              label: 'Monthly rent (PHP)',
              keyboardType: const TextInputType.numberWithOptions(
                decimal: true,
              ),
              validator: (v) => Validators.positiveNumber(v, 'Rent'),
            ),
            gap,
            AppTextField(
              controller: _deposit,
              label: 'Deposit (PHP)',
              keyboardType: const TextInputType.numberWithOptions(
                decimal: true,
              ),
              validator: (v) {
                final t = (v ?? '').replaceAll(',', '').trim();
                if (t.isEmpty) return null;
                final n = num.tryParse(t);
                return (n == null || n < 0) ? 'Enter a valid amount' : null;
              },
            ),
            gap,
            AppTextField(
              controller: _moveInText,
              label: 'Move-in date',
              readOnly: true,
              onTap: _pickDate,
              suffix: const Icon(Icons.calendar_today_outlined, size: 20),
            ),
            gap,
            AppCard(
              child: Text(
                'First rent payment due ${DateTime(_moveIn.year, _moveIn.month + 1).dueDate(_moveIn.day).shortDate}',
                style: const TextStyle(fontWeight: FontWeight.w600),
              ),
            ),
            const SizedBox(height: 24),
            PrimaryButton(
              label: 'Add tenant',
              loading: loading,
              onPressed: () => _save(house, vacant),
            ),
          ],
        ),
      ),
    );
  }
}
