import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:rentr/core/core.dart';

/// A rent payment encoded manually by the owner. No payment gateway.
class PaymentRecord {
  const PaymentRecord({
    required this.id,
    required this.tenancyId,
    required this.tenantId,
    required this.tenantName,
    required this.houseId,
    required this.roomId,
    required this.roomLabel,
    required this.month,
    required this.amountDue,
    this.amountPaid = 0,
    this.waterBill = 0,
    this.electricityBill = 0,
    this.otherDues = 0,
    this.method,
    this.referenceNo,
    this.paidDate,
    this.notes,
    this.receiptUrl,
    this.recordedBy = '',
    this.createdAt,
  });

  final String id;
  final String tenancyId;
  final String tenantId;
  final String tenantName;
  final String houseId;
  final String roomId;
  final String roomLabel;

  /// Month key, e.g. "2026-11" (see DateX.monthKey).
  final String month;
  final num amountDue;
  final num amountPaid;
  final num waterBill;
  final num electricityBill;
  final num otherDues;
  final PaymentMethod? method;
  final String? referenceNo;
  final DateTime? paidDate;
  final String? notes;
  final String? receiptUrl;

  /// Owner uid who encoded this record.
  final String recordedBy;
  final DateTime? createdAt;

  num get balance => (amountDue - amountPaid).clamp(0, double.infinity);

  /// Stored status (paid, partial, unpaid). Use [statusAt] to include overdue.
  PaymentStatus get status => statusFor(amountDue, amountPaid);

  static PaymentStatus statusFor(num due, num paid) {
    if (paid >= due && due > 0) return PaymentStatus.paid;
    if (paid > 0) return PaymentStatus.partial;
    return PaymentStatus.unpaid;
  }

  /// Status including `overdue` when unsettled after the due date.
  PaymentStatus statusAt(DateTime now, int dueDay, {DateTime? dueDate}) {
    final s = status;
    if (s == PaymentStatus.paid) return s;
    final parts = month.split('-');
    if (parts.length != 2) return s;
    final y = int.tryParse(parts[0]);
    final mo = int.tryParse(parts[1]);
    if (y == null || mo == null) return s;
    return now.isAfter(dueDate ?? DateTime(y, mo).dueDate(dueDay))
        ? PaymentStatus.overdue
        : s;
  }

  factory PaymentRecord.fromDoc(DocumentSnapshot<Map<String, dynamic>> doc) {
    final m = doc.data() ?? const <String, dynamic>{};
    final method = m['method'] as String?;
    return PaymentRecord(
      id: doc.id,
      tenancyId: FirestoreConverters.string(m['tenancyId']),
      tenantId: FirestoreConverters.string(m['tenantId']),
      tenantName: FirestoreConverters.string(m['tenantName']),
      houseId: FirestoreConverters.string(m['houseId']),
      roomId: FirestoreConverters.string(m['roomId']),
      roomLabel: FirestoreConverters.string(m['roomLabel']),
      month: FirestoreConverters.string(m['month']),
      amountDue: FirestoreConverters.number(m['amountDue']),
      amountPaid: FirestoreConverters.number(m['amountPaid']),
      waterBill: FirestoreConverters.number(m['waterBill']),
      electricityBill: FirestoreConverters.number(m['electricityBill']),
      otherDues: FirestoreConverters.number(m['otherDues']),
      method: method == null ? null : PaymentMethod.fromValue(method),
      referenceNo: m['referenceNo'] as String?,
      paidDate: FirestoreConverters.date(m['paidDate']),
      notes: m['notes'] as String?,
      receiptUrl: m['receiptUrl'] as String?,
      recordedBy: FirestoreConverters.string(m['recordedBy']),
      createdAt: FirestoreConverters.date(m['createdAt']),
    );
  }

  Map<String, dynamic> toMap() => {
        'tenancyId': tenancyId,
        'tenantId': tenantId,
        'tenantName': tenantName,
        'houseId': houseId,
        'roomId': roomId,
        'roomLabel': roomLabel,
        'month': month,
        'amountDue': amountDue,
        'amountPaid': amountPaid,
        'waterBill': waterBill,
        'electricityBill': electricityBill,
        'otherDues': otherDues,
        'status': status.value,
        'method': method?.value,
        'referenceNo': referenceNo,
        'paidDate': FirestoreConverters.timestamp(paidDate),
        'notes': notes,
        'receiptUrl': receiptUrl,
        'recordedBy': recordedBy,
      };
}
