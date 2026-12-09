import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:rentr/app/theme/theme.dart';
import 'package:rentr/core/core.dart';
import 'package:rentr/models/models.dart';
import 'package:rentr/providers/providers.dart';
import 'package:rentr/shared/shared.dart';

import '../providers/rental_controller.dart';

/// Sets this month's variable charges independently from the payment record.
class MonthlyDuesForm extends ConsumerStatefulWidget {
  const MonthlyDuesForm({
    super.key,
    required this.tenancy,
    required this.room,
    required this.month,
    this.existing,
  });

  final Tenancy tenancy;
  final Room room;
  final String month;
  final PaymentRecord? existing;

  @override
  ConsumerState<MonthlyDuesForm> createState() => _MonthlyDuesFormState();
}

class _MonthlyDuesFormState extends ConsumerState<MonthlyDuesForm> {
  final _formKey = GlobalKey<FormState>();
  late final _water = TextEditingController(
    text: _plain(widget.existing?.waterBill ?? 0),
  );
  late final _electricity = TextEditingController(
    text: _plain(widget.existing?.electricityBill ?? 0),
  );
  late final _other = TextEditingController(
    text: _plain(widget.existing?.otherDues ?? 0),
  );

  static String _plain(num value) =>
      value % 1 == 0 ? '${value.toInt()}' : '$value';
  static num? _parse(String text) =>
      num.tryParse(text.replaceAll(',', '').trim());

  num _value(TextEditingController controller) => _parse(controller.text) ?? 0;

  num get _totalDue =>
      widget.tenancy.monthlyRate +
      (widget.room.waterIncluded ? 0 : _value(_water)) +
      (widget.room.electricityIncluded ? 0 : _value(_electricity)) +
      _value(_other);

  @override
  void dispose() {
    _water.dispose();
    _electricity.dispose();
    _other.dispose();
    super.dispose();
  }

  String? _validateAmount(String? value, String label) {
    final text = (value ?? '').replaceAll(',', '').trim();
    if (text.isEmpty) return null;
    final amount = num.tryParse(text);
    return amount == null || amount < 0 ? 'Enter a valid $label amount' : null;
  }

  Future<void> _save() async {
    context.unfocus();
    if (!_formKey.currentState!.validate()) return;

    final ok = await ref
        .read(rentalControllerProvider.notifier)
        .updateDues(
          tenancy: widget.tenancy,
          month: widget.month,
          waterBill: widget.room.waterIncluded ? 0 : _value(_water),
          electricityBill: widget.room.electricityIncluded
              ? 0
              : _value(_electricity),
          otherDues: _value(_other),
          createdAt: widget.existing?.createdAt,
        );
    if (!mounted || !ok) return;
    context.showSuccess(
      'Monthly dues updated. The tenant can now see the amount.',
    );
    context.pop();
  }

  @override
  Widget build(BuildContext context) {
    listenForErrors(context, ref, rentalControllerProvider);
    final loading = ref.watch(rentalControllerProvider).isLoading;
    const gap = SizedBox(height: 14);
    final monthLabel = Formatters.monthKeyLabel(widget.month);

    return Scaffold(
      appBar: AppBar(title: const Text('Update monthly dues')),
      body: SafeArea(
        child: Form(
          key: _formKey,
          child: ListView(
            padding: const EdgeInsets.fromLTRB(22, 8, 22, 32),
            children: [
              Text(
                '${widget.tenancy.tenantName} · ${widget.tenancy.roomLabel}',
                style: AppTextStyles.screenTitle.copyWith(fontSize: 18),
              ),
              Text(monthLabel, style: AppTextStyles.caption),
              const SizedBox(height: 18),
              AppCard(
                child: Column(
                  children: [
                    _AmountRow(
                      label: 'Fixed monthly rent',
                      amount: widget.tenancy.monthlyRate,
                    ),
                    if (widget.room.waterIncluded) ...[
                      const Divider(height: 20),
                      const _IncludedRow(label: 'Water'),
                    ],
                    if (widget.room.electricityIncluded) ...[
                      const Divider(height: 20),
                      const _IncludedRow(label: 'Electricity'),
                    ],
                  ],
                ),
              ),
              const SizedBox(height: 12),
              AppCard(
                color: AppColors.neutralBg,
                child: Text(
                  'Enter or update the variable bills for $monthLabel. Your tenant will see the updated amount as soon as you save.',
                  style: AppTextStyles.caption,
                ),
              ),
              gap,
              if (!widget.room.waterIncluded) ...[
                AppTextField(
                  controller: _water,
                  label: 'Water bill for $monthLabel (PHP)',
                  hint: 'Enter 0 if there is no charge',
                  keyboardType: const TextInputType.numberWithOptions(
                    decimal: true,
                  ),
                  onChanged: (_) => setState(() {}),
                  validator: (value) => _validateAmount(value, 'water bill'),
                ),
                gap,
              ],
              if (!widget.room.electricityIncluded) ...[
                AppTextField(
                  controller: _electricity,
                  label: 'Electricity bill for $monthLabel (PHP)',
                  hint: 'Enter 0 if there is no charge',
                  keyboardType: const TextInputType.numberWithOptions(
                    decimal: true,
                  ),
                  onChanged: (_) => setState(() {}),
                  validator: (value) =>
                      _validateAmount(value, 'electricity bill'),
                ),
                gap,
              ],
              AppTextField(
                controller: _other,
                label: 'Other dues (PHP)',
                hint: 'Optional',
                keyboardType: const TextInputType.numberWithOptions(
                  decimal: true,
                ),
                onChanged: (_) => setState(() {}),
                validator: (value) => _validateAmount(value, 'other dues'),
              ),
              gap,
              AppCard(
                child: _AmountRow(
                  label: 'Total amount due',
                  amount: _totalDue,
                  emphasized: true,
                ),
              ),
              const SizedBox(height: 22),
              PrimaryButton(
                label: 'Save dues',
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

class _AmountRow extends StatelessWidget {
  const _AmountRow({
    required this.label,
    required this.amount,
    this.emphasized = false,
  });

  final String label;
  final num amount;
  final bool emphasized;

  @override
  Widget build(BuildContext context) => Row(
    mainAxisAlignment: MainAxisAlignment.spaceBetween,
    children: [
      Text(
        label,
        style: TextStyle(
          fontWeight: emphasized ? FontWeight.w700 : FontWeight.w400,
        ),
      ),
      Text(
        amount.peso,
        style: TextStyle(
          fontWeight: emphasized ? FontWeight.w700 : FontWeight.w600,
        ),
      ),
    ],
  );
}

class _IncludedRow extends StatelessWidget {
  const _IncludedRow({required this.label});

  final String label;

  @override
  Widget build(BuildContext context) => Row(
    mainAxisAlignment: MainAxisAlignment.spaceBetween,
    children: [
      Text(label),
      const Text('Included in rent', style: TextStyle(color: AppColors.mute)),
    ],
  );
}
