import 'package:flutter_test/flutter_test.dart';
import 'package:rentr/core/core.dart';
import 'package:rentr/models/models.dart';

void main() {
  final tenancy = Tenancy(
    id: 'tenant_house',
    tenantId: 'tenant',
    tenantName: 'Tenant',
    houseId: 'house',
    houseName: 'House',
    roomId: 'room',
    roomLabel: 'Room 1',
    monthlyRate: 1000,
    dueDay: 31,
    moveInDate: DateTime(2026, 1, 31),
  );

  test('first rent is due one month after move-in and clamps month length', () {
    expect(tenancy.dueDateFor(DateTime(2026, 1)), DateTime(2026, 2, 28));
    expect(tenancy.dueDateFor(DateTime(2026, 2)), DateTime(2026, 3, 31));
  });

  test('move-in month becomes overdue after the first due date', () {
    expect(
      tenancy.paymentStatusFor(DateTime(2026, 1), null, DateTime(2026, 2, 27)),
      PaymentStatus.unpaid,
    );
    expect(
      tenancy.paymentStatusFor(
        DateTime(2026, 1),
        null,
        DateTime(2026, 2, 28, 12),
      ),
      PaymentStatus.overdue,
    );
  });
}
