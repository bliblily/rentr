import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:rentr/app/theme/theme.dart';
import 'package:rentr/core/core.dart';
import 'package:rentr/shared/shared.dart';

import '../../rooms/providers/room_providers.dart';
import '../providers/rental_providers.dart';

/// One tenant's separate monthly dues and payment panels.
class RentStatusTile extends ConsumerStatefulWidget {
  const RentStatusTile({
    super.key,
    required this.row,
    required this.onUpdateDues,
    required this.onRecordPayment,
    required this.onEditRent,
  });

  final RentRow row;
  final VoidCallback onUpdateDues;
  final VoidCallback onRecordPayment;
  final VoidCallback onEditRent;

  @override
  ConsumerState<RentStatusTile> createState() => _RentStatusTileState();
}

class _RentStatusTileState extends ConsumerState<RentStatusTile> {
  bool _expanded = false;

  @override
  Widget build(BuildContext context) {
    final row = widget.row;
    final t = row.tenancy;
    final room = ref.watch(
      roomByIdProvider((houseId: t.houseId, roomId: t.roomId)),
    );
    final roomData = room.valueOrNull;
    final record = row.record;
    final now = DateTime.now();
    return Column(
      children: [
        AppCard(
          padding: EdgeInsets.zero,
          child: Column(
            children: [
              InkWell(
                borderRadius: BorderRadius.circular(AppSpacing.radiusLg),
                onTap: () => setState(() => _expanded = !_expanded),
                child: Padding(
                  padding: const EdgeInsets.all(AppSpacing.lg),
                  child: Row(
                    children: [
                      UserAvatar(name: t.tenantName, radius: 22),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              t.tenantName,
                              style: const TextStyle(
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            Text(t.roomLabel, style: AppTextStyles.caption),
                          ],
                        ),
                      ),
                      StatusBadge.payment(row.statusAt(now)),
                      const SizedBox(width: 8),
                      Icon(
                        _expanded
                            ? Icons.expand_less_rounded
                            : Icons.expand_more_rounded,
                        color: AppColors.mute,
                      ),
                    ],
                  ),
                ),
              ),
              if (_expanded) ...[
                const Padding(
                  padding: EdgeInsets.symmetric(horizontal: AppSpacing.lg),
                  child: Divider(height: 1),
                ),
                Padding(
                  padding: const EdgeInsets.all(AppSpacing.lg),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _AmountLine(
                        label: 'Monthly rent',
                        amount: t.monthlyRate.peso,
                        trailing: TextButton(
                          onPressed: widget.onEditRent,
                          child: const Text('Edit'),
                        ),
                      ),
                      if (room.hasError)
                        ErrorView(error: room.error!)
                      else if (roomData == null)
                        const Padding(
                          padding: EdgeInsets.symmetric(vertical: 8),
                          child: LinearProgressIndicator(),
                        )
                      else ...[
                        if (roomData.waterIncluded)
                          const _AmountLine(
                            label: 'Water',
                            amount: 'Included in rent',
                          )
                        else
                          _AmountLine(
                            label: 'Water bill',
                            amount: record == null
                                ? 'Not updated'
                                : record.waterBill.peso,
                          ),
                        if (roomData.electricityIncluded)
                          const _AmountLine(
                            label: 'Electricity',
                            amount: 'Included in rent',
                          )
                        else
                          _AmountLine(
                            label: 'Electricity bill',
                            amount: record == null
                                ? 'Not updated'
                                : record.electricityBill.peso,
                          ),
                      ],
                      if ((record?.otherDues ?? 0) > 0)
                        _AmountLine(
                          label: 'Other dues',
                          amount: record!.otherDues.peso,
                        ),
                      const SizedBox(height: 8),
                      Text(
                        'Utility amounts are due ${t.dueDateFor(row.month).shortDate}.',
                        style: AppTextStyles.caption,
                      ),
                      const SizedBox(height: 12),
                      SizedBox(
                        width: double.infinity,
                        child: OutlinedButton.icon(
                          onPressed: widget.onUpdateDues,
                          icon: const Icon(Icons.edit_note_rounded),
                          label: const Text('Update dues'),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ],
          ),
        ),
        if (_expanded) ...[
          const SizedBox(height: 8),
          AppCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Payment details', style: AppTextStyles.sectionLabel),
                const SizedBox(height: 10),
                _AmountLine(
                  label: 'Total due',
                  amount: row.due.peso,
                  emphasized: true,
                ),
                _AmountLine(label: 'Paid', amount: row.paid.peso),
                _AmountLine(
                  label: 'Balance',
                  amount: (row.due - row.paid).clamp(0, double.infinity).peso,
                ),
                const SizedBox(height: 12),
                PrimaryButton(
                  label: 'Record payment',
                  icon: Icons.payments_outlined,
                  onPressed: widget.onRecordPayment,
                ),
              ],
            ),
          ),
        ],
      ],
    );
  }
}

class _AmountLine extends StatelessWidget {
  const _AmountLine({
    required this.label,
    required this.amount,
    this.trailing,
    this.emphasized = false,
  });

  final String label;
  final String amount;
  final Widget? trailing;
  final bool emphasized;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 4),
    child: Row(
      children: [
        Expanded(
          child: Text(
            label,
            style: TextStyle(
              fontWeight: emphasized ? FontWeight.w700 : FontWeight.w400,
            ),
          ),
        ),
        Text(
          amount,
          style: TextStyle(
            fontWeight: emphasized ? FontWeight.w700 : FontWeight.w500,
            color: amount == 'Not updated' ? AppColors.mute : null,
          ),
        ),
        if (trailing != null) trailing!,
      ],
    ),
  );
}
