import 'package:flutter/material.dart';
import 'package:rentr/core/core.dart';
import 'package:rentr/shared/shared.dart';

import '../providers/payment_providers.dart';

/// Current month's balance, plus any unpaid amount from earlier months.
class BalanceCard extends StatelessWidget {
  const BalanceCard({super.key, required this.lines, required this.dueDay});

  /// Newest first; the first line is the current month.
  final List<LedgerLine> lines;
  final int dueDay;

  @override
  Widget build(BuildContext context) {
    final current = lines.first;
    final earlier = lines.skip(1).fold<num>(0, (sum, l) => sum + l.balance);
    final settled = current.balance <= 0;

    final footer = [
      'Monthly rent ${current.due.peso} · due ${current.monthStart.dueDate(dueDay).shortDate}',
      if (earlier > 0) 'Plus ${earlier.peso} unpaid from earlier months',
    ].join('\n');

    return HeroSummaryCard(
      title: settled ? 'All paid for ${current.monthStart.monthLabel}' : 'Balance due',
      value: current.balance.peso,
      progress: current.due > 0 ? (current.paid / current.due).toDouble() : null,
      footer: footer,
    );
  }
}
