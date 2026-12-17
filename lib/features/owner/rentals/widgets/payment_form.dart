import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:rentr/app/theme/theme.dart';
import 'package:rentr/core/core.dart';
import 'package:rentr/models/models.dart';
import 'package:rentr/providers/providers.dart';
import 'package:rentr/shared/shared.dart';

import '../providers/rental_controller.dart';

/// Full-page form to encode (or correct) one month's payment for a tenant.
class PaymentForm extends ConsumerStatefulWidget {
  const PaymentForm({
    super.key,
    required this.tenancy,
    required this.month,
    this.existing,
  });

  final Tenancy tenancy;

  /// Month key, e.g. "2026-11".
  final String month;
  final PaymentRecord? existing;

  @override
  ConsumerState<PaymentForm> createState() => _PaymentFormState();
}

class _PaymentFormState extends ConsumerState<PaymentForm> {
  final _formKey = GlobalKey<FormState>();
  // New record: prefill the full amount, since the usual case is "paid in full".
  late final _paid = TextEditingController(
    text: _plain(
      widget.existing?.amountPaid ??
          (widget.existing?.amountDue ?? widget.tenancy.monthlyRate),
    ),
  );
  late final _reference = TextEditingController(
    text: widget.existing?.referenceNo,
  );
  late final _notes = TextEditingController(text: widget.existing?.notes);
  late DateTime _date = widget.existing?.paidDate ?? DateTime.now();
  late final _dateText = TextEditingController(text: _date.shortDate);
  late PaymentMethod _method = widget.existing?.method ?? PaymentMethod.cash;
  late List<PhotoItem> _receipt = [
    if (widget.existing?.receiptUrl != null)
      PhotoItem.network(widget.existing!.receiptUrl!),
  ];

  static String _plain(num n) => n % 1 == 0 ? '${n.toInt()}' : '$n';
  static num? _parse(String s) => num.tryParse(s.replaceAll(',', '').trim());

  num get _totalDue => widget.existing?.amountDue ?? widget.tenancy.monthlyRate;

  @override
  void dispose() {
    for (final c in [_paid, _reference, _notes, _dateText]) {
      c.dispose();
    }
    super.dispose();
  }

  Future<void> _pickDate() async {
    final now = DateTime.now();
    final picked = await showDatePicker(
      context: context,
      initialDate: _date.isAfter(now) ? now : _date,
      firstDate: DateTime(now.year - 3),
      lastDate: now,
    );
    if (picked == null) return;
    setState(() {
      _date = picked;
      _dateText.text = picked.shortDate;
    });
  }

  Future<void> _save() async {
    context.unfocus();
    if (!_formKey.currentState!.validate()) return;
    final reference = _reference.text.trim();
    final notes = _notes.text.trim();
    final ok = await ref
        .read(rentalControllerProvider.notifier)
        .recordPayment(
          RecordPaymentDraft(
            tenancy: widget.tenancy,
            month: widget.month,
            amountDue: _totalDue,
            amountPaid: _parse(_paid.text)!,
            createdAt: widget.existing?.createdAt,
            waterBill: widget.existing?.waterBill ?? 0,
            electricityBill: widget.existing?.electricityBill ?? 0,
            otherDues: widget.existing?.otherDues ?? 0,
            method: _method,
            referenceNo: reference.isEmpty ? null : reference,
            paidDate: _date,
            notes: notes.isEmpty ? null : notes,
            receipt: _receipt,
          ),
        );
    if (!mounted || !ok) return;
    context.showSuccess('Payment saved');
    context.pop();
  }

  Future<void> _delete() async {
    final existing = widget.existing;
    if (existing == null) return;
    final confirmed = await ConfirmDialog.show(
      context,
      title: 'Delete this record?',
      message: 'The month goes back to unpaid.',
      confirmLabel: 'Delete',
      destructive: true,
    );
    if (!confirmed || !mounted) return;

    final controller = ref.read(rentalControllerProvider.notifier);
    final ok = await controller.deletePayment(existing.id);
    if (!mounted) return;
    if (ok) {
      context.showSuccess('Record deleted');
      context.pop();
    } else {
      context.showError(controller.errorMessage);
    }
  }

  @override
  Widget build(BuildContext context) {
    listenForErrors(context, ref, rentalControllerProvider);
    final loading = ref.watch(rentalControllerProvider).isLoading;
    final t = widget.tenancy;
    const gap = SizedBox(height: 14);

    final paid = _parse(_paid.text) ?? 0;
    final status = PaymentRecord.statusFor(_totalDue, paid);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Record payment'),
        actions: [
          if (widget.existing != null)
            IconButton(
              tooltip: 'Delete record',
              icon: const Icon(Icons.delete_outline_rounded),
              onPressed: _delete,
            ),
        ],
      ),
      body: SafeArea(
        child: Form(
          key: _formKey,
          child: ListView(
            padding: const EdgeInsets.fromLTRB(22, 8, 22, 32),
            children: [
              Row(
                children: [
                  UserAvatar(name: t.tenantName, radius: 22),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          t.tenantName,
                          style: const TextStyle(fontWeight: FontWeight.w600),
                        ),
                        Text(
                          '${t.roomLabel} · ${Formatters.monthKeyLabel(widget.month)}',
                          style: AppTextStyles.caption,
                        ),
                      ],
                    ),
                  ),
                  StatusBadge.payment(status),
                ],
              ),
              const SizedBox(height: 20),
              if (status == PaymentStatus.partial) ...[
                AppCard(
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text('Monthly rent'),
                      Text(
                        t.monthlyRate.peso,
                        style: const TextStyle(fontWeight: FontWeight.w600),
                      ),
                    ],
                  ),
                ),
                gap,
                AppCard(
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text('Partial payment'),
                      Text(
                        paid.peso,
                        style: const TextStyle(fontWeight: FontWeight.w600),
                      ),
                    ],
                  ),
                ),
                gap,
              ],
              AppCard(
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text('Total amount due'),
                    Text(
                      _totalDue.peso,
                      style: const TextStyle(fontWeight: FontWeight.w700),
                    ),
                  ],
                ),
              ),
              gap,
              AppTextField(
                controller: _paid,
                label: 'Amount (PHP)',
                hint: 'e.g. 1,000',
                keyboardType: const TextInputType.numberWithOptions(
                  decimal: true,
                ),
                onChanged: (_) => setState(() {}),
                validator: (v) {
                  final n = _parse(v ?? '');
                  return (n == null || n < 0) ? 'Enter 0 or more' : null;
                },
              ),
              gap,
              DropdownField<PaymentMethod>(
                label: 'Payment method',
                items: PaymentMethod.values,
                labelOf: (m) => m.label,
                value: _method,
                onChanged: (m) => setState(() => _method = m ?? _method),
              ),
              gap,
              AppTextField(
                controller: _reference,
                label: 'Reference number (optional)',
                hint: 'Receipt or transaction number',
              ),
              gap,
              AppTextField(
                controller: _dateText,
                label: 'Date paid',
                readOnly: true,
                onTap: _pickDate,
                suffix: const Icon(Icons.calendar_today_outlined, size: 20),
              ),
              gap,
              AppTextField(
                controller: _notes,
                label: 'Notes (optional)',
                minLines: 2,
                maxLines: 4,
                textCapitalization: TextCapitalization.sentences,
              ),
              const SizedBox(height: 20),
              const SectionHeader(title: 'Receipt photo'),
              Text(
                'Optional. A photo of the receipt or transfer.',
                style: AppTextStyles.caption,
              ),
              const SizedBox(height: 12),
              PhotoPickerGrid(
                items: _receipt,
                maxPhotos: ImageUtils.maxProofPhotos,
                onChanged: (v) => setState(() => _receipt = v),
              ),
              const SizedBox(height: 24),
              PrimaryButton(
                label: 'Save payment',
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
