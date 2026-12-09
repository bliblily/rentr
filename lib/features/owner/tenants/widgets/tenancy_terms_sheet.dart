import 'package:flutter/material.dart';
import 'package:rentr/app/theme/theme.dart';
import 'package:rentr/core/core.dart';
import 'package:rentr/shared/shared.dart';

import '../providers/tenants_controller.dart';

/// Bottom sheet to enter rent, due day, deposit (and move-in date).
/// Used when approving an application and when editing a tenant's terms.
abstract final class TenancyTermsSheet {
  /// Returns the entered terms, or null if dismissed.
  static Future<TenancyTerms?> show(
    BuildContext context, {
    required String title,
    required String confirmLabel,
    required num defaultRate,
    int defaultDueDay = 5,
    num defaultDeposit = 0,
    bool askMoveInDate = true,
  }) {
    return showModalBottomSheet<TenancyTerms>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      backgroundColor: AppColors.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(
          top: Radius.circular(AppSpacing.radiusXl),
        ),
      ),
      builder: (_) => _Sheet(
        title: title,
        confirmLabel: confirmLabel,
        defaultRate: defaultRate,
        defaultDueDay: defaultDueDay,
        defaultDeposit: defaultDeposit,
        askMoveInDate: askMoveInDate,
      ),
    );
  }
}

String _plain(num n) => n % 1 == 0 ? '${n.toInt()}' : '$n';

class _Sheet extends StatefulWidget {
  const _Sheet({
    required this.title,
    required this.confirmLabel,
    required this.defaultRate,
    required this.defaultDueDay,
    required this.defaultDeposit,
    required this.askMoveInDate,
  });

  final String title;
  final String confirmLabel;
  final num defaultRate;
  final int defaultDueDay;
  final num defaultDeposit;
  final bool askMoveInDate;

  @override
  State<_Sheet> createState() => _SheetState();
}

class _SheetState extends State<_Sheet> {
  final _formKey = GlobalKey<FormState>();
  late final _rate = TextEditingController(text: _plain(widget.defaultRate));
  late final _dueDay = TextEditingController(
    text: '${widget.askMoveInDate ? DateTime.now().day : widget.defaultDueDay}',
  );
  late final _deposit = TextEditingController(
    text: _plain(widget.defaultDeposit),
  );
  DateTime _moveIn = DateTime.now();
  late final _moveInText = TextEditingController(text: _moveIn.shortDate);

  @override
  void dispose() {
    for (final c in [_rate, _dueDay, _deposit, _moveInText]) {
      c.dispose();
    }
    super.dispose();
  }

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
      if (widget.askMoveInDate) _dueDay.text = '${picked.day}';
    });
  }

  void _submit() {
    if (!_formKey.currentState!.validate()) return;
    final deposit = _deposit.text.replaceAll(',', '').trim();
    Navigator.pop(
      context,
      TenancyTerms(
        monthlyRate: num.parse(_rate.text.replaceAll(',', '').trim()),
        dueDay: int.parse(_dueDay.text.trim()),
        deposit: deposit.isEmpty ? 0 : num.parse(deposit),
        moveInDate: widget.askMoveInDate ? _moveIn : null,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    const gap = SizedBox(height: 14);
    return Padding(
      padding: EdgeInsets.fromLTRB(
        22,
        0,
        22,
        22 + MediaQuery.viewInsetsOf(context).bottom,
      ),
      child: SingleChildScrollView(
        child: Form(
          key: _formKey,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(widget.title, style: AppTextStyles.screenTitle),
              const SizedBox(height: 16),
              AppTextField(
                controller: _rate,
                label: 'Monthly rent (PHP)',
                keyboardType: const TextInputType.numberWithOptions(
                  decimal: true,
                ),
                validator: (v) => Validators.positiveNumber(v, 'Rent'),
              ),
              gap,
              if (!widget.askMoveInDate)
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      child: AppTextField(
                        controller: _dueDay,
                        label: 'Due day of month',
                        keyboardType: TextInputType.number,
                        validator: (v) {
                          final n = int.tryParse((v ?? '').trim());
                          return (n == null || n < 1 || n > 31)
                              ? 'Enter 1 to 31'
                              : null;
                        },
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: AppTextField(
                        controller: _deposit,
                        label: 'Deposit (PHP)',
                        keyboardType: const TextInputType.numberWithOptions(
                          decimal: true,
                        ),
                        validator: (v) {
                          final t = (v ?? '').replaceAll(',', '').trim();
                          if (t.isEmpty) return null;
                          final n = num.tryParse(t);
                          return (n == null || n < 0)
                              ? 'Enter a valid amount'
                              : null;
                        },
                      ),
                    ),
                  ],
                ),
              if (widget.askMoveInDate) ...[
                gap,
                AppTextField(
                  controller: _deposit,
                  label: 'Deposit (PHP)',
                  keyboardType: const TextInputType.numberWithOptions(
                    decimal: true,
                  ),
                  validator: (v) {
                    final text = (v ?? '').replaceAll(',', '').trim();
                    if (text.isEmpty) return null;
                    final amount = num.tryParse(text);
                    return amount == null || amount < 0
                        ? 'Enter a valid amount'
                        : null;
                  },
                ),
              ],
              if (widget.askMoveInDate) ...[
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
                    'First rent payment due ${_firstDueDate(_moveIn).shortDate}',
                    style: const TextStyle(fontWeight: FontWeight.w600),
                  ),
                ),
              ],
              const SizedBox(height: 20),
              PrimaryButton(label: widget.confirmLabel, onPressed: _submit),
            ],
          ),
        ),
      ),
    );
  }

  DateTime _firstDueDate(DateTime moveIn) =>
      DateTime(moveIn.year, moveIn.month + 1).dueDate(moveIn.day);
}
