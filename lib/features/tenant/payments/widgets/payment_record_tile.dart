import 'package:flutter/material.dart';
import 'package:rentr/core/core.dart';
import 'package:rentr/shared/shared.dart';

import '../providers/payment_providers.dart';

/// One month of rent: amounts, how it was paid, and a status badge.
class PaymentRecordTile extends StatelessWidget {
  const PaymentRecordTile({super.key, required this.line});

  final LedgerLine line;

  @override
  Widget build(BuildContext context) {
    final record = line.record;
    final subtitle = record == null
        ? '${line.due.peso} due'
        : [
            '${line.paid.peso} of ${line.due.peso}',
            if (record.waterBill > 0) 'Water ${record.waterBill.peso}',
            if (record.electricityBill > 0)
              'Electricity ${record.electricityBill.peso}',
            if (record.otherDues > 0) 'Other dues ${record.otherDues.peso}',
            if (record.method != null) record.method!.label,
            if (record.paidDate != null) record.paidDate!.shortDate,
          ].join(' · ');

    return InfoListTile(
      title: line.monthStart.monthLabel,
      subtitle: subtitle,
      leadingIcon: Icons.receipt_long_outlined,
      trailing: StatusBadge.payment(line.status),
    );
  }
}
