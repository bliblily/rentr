import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:rentr/core/core.dart';

import 'payment_record.dart';

/// A confirmed tenant in a room. Document id: FirestorePaths.tenancyId(tenantId, houseId).
class Tenancy {
  const Tenancy({
    required this.id,
    required this.tenantId,
    required this.tenantName,
    required this.houseId,
    required this.houseName,
    required this.roomId,
    required this.roomLabel,
    required this.monthlyRate,
    this.tenantEmail = '',
    this.isManual = false,
    this.ownerId = '',
    this.dueDay = 5,
    this.depositAmount = 0,
    this.moveInDate,
    this.status = TenancyStatus.active,
  });

  final String id;
  final String tenantId;
  final String tenantName;
  final String houseId;
  final String houseName;
  final String roomId;
  final String roomLabel;
  final String tenantEmail;
  final bool isManual;
  final String ownerId;

  /// Current rent for the active tenancy; room edits update this amount.
  final num monthlyRate;

  /// Day of the month rent is due (1 to 31).
  final int dueDay;
  final num depositAmount;
  final DateTime? moveInDate;
  final TenancyStatus status;

  bool get isActive => status == TenancyStatus.active;

  /// Due date for the billing month: one month after its start, on the move-in day.
  DateTime dueDateFor(DateTime month) =>
      DateTime(month.year, month.month + 1).dueDate(dueDay);

  /// Payment status of [month] (any date inside it), given that month's record if one exists.
  PaymentStatus paymentStatusFor(
    DateTime month,
    PaymentRecord? record,
    DateTime now,
  ) {
    if (record != null) {
      return record.statusAt(now, dueDay, dueDate: dueDateFor(month));
    }
    final isLate = now.isAfter(dueDateFor(month));
    return isLate ? PaymentStatus.overdue : PaymentStatus.unpaid;
  }

  factory Tenancy.fromDoc(DocumentSnapshot<Map<String, dynamic>> doc) {
    final m = doc.data() ?? const <String, dynamic>{};
    return Tenancy(
      id: doc.id,
      tenantId: FirestoreConverters.string(m['tenantId']),
      tenantName: FirestoreConverters.string(m['tenantName']),
      houseId: FirestoreConverters.string(m['houseId']),
      houseName: FirestoreConverters.string(m['houseName']),
      roomId: FirestoreConverters.string(m['roomId']),
      roomLabel: FirestoreConverters.string(m['roomLabel']),
      monthlyRate: FirestoreConverters.number(m['monthlyRate']),
      tenantEmail: FirestoreConverters.string(m['tenantEmail']),
      isManual: m['isManual'] as bool? ?? false,
      ownerId: FirestoreConverters.string(m['ownerId']),
      dueDay: FirestoreConverters.number(m['dueDay'], 5).toInt(),
      depositAmount: FirestoreConverters.number(m['depositAmount']),
      moveInDate: FirestoreConverters.date(m['moveInDate']),
      status: TenancyStatus.fromValue(m['status'] as String?),
    );
  }

  Map<String, dynamic> toMap() => {
    'tenantId': tenantId,
    'tenantName': tenantName,
    'houseId': houseId,
    'houseName': houseName,
    'roomId': roomId,
    'roomLabel': roomLabel,
    'monthlyRate': monthlyRate,
    'tenantEmail': tenantEmail,
    'isManual': isManual,
    'dueDay': dueDay,
    'depositAmount': depositAmount,
    'moveInDate': FirestoreConverters.timestamp(moveInDate),
    'status': status.value,
  };
}
