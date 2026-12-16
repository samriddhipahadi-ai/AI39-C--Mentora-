import 'package:cloud_firestore/cloud_firestore.dart';

/// One payment a student made for a teacher's class
/// (Firestore collection `payments`). Story 4.5 shows these to the teacher.
class PaymentRecord {
  const PaymentRecord({
    required this.id,
    required this.teacherId,
    required this.classId,
    required this.classTitle,
    required this.studentName,
    required this.amount,
    this.status = pending,
    this.method = '',
    this.createdAt,
  });

  static const paid = 'paid';
  static const pending = 'pending';
  static const failed = 'failed';

  final String id;

  /// The teacher who gets the payment (Firebase user id).
  final String teacherId;
  final String classId;
  final String classTitle;
  final String studentName;

  /// Amount in Rs.
  final int amount;

  /// `paid`, `pending` or `failed`.
  final String status;

  /// For example eSewa or Khalti. Can be empty.
  final String method;
  final DateTime? createdAt;

  bool get isPaid => status == paid;
  bool get isPending => status == pending;
  bool get isFailed => status == failed;

  /// Text shown on the status chip.
  String get statusLabel {
    if (isPaid) return 'Paid';
    if (isFailed) return 'Failed';
    return 'Pending';
  }

  factory PaymentRecord.fromMap(String id, Map<String, dynamic> map) {
    return PaymentRecord(
      id: id,
      teacherId: (map['teacherId'] as String?) ?? '',
      classId: (map['classId'] as String?) ?? '',
      classTitle: (map['classTitle'] as String?) ?? 'Untitled class',
      studentName: (map['studentName'] as String?) ?? 'Student',
      amount: (map['amount'] as num?)?.toInt() ?? 0,
      status: (map['status'] as String?) ?? pending,
      method: (map['method'] as String?) ?? '',
      createdAt: _toDate(map['createdAt']),
    );
  }
}

/// Firestore saves dates as `Timestamp`. Returns null when missing.
DateTime? _toDate(Object? value) {
  if (value is Timestamp) return value.toDate();
  if (value is DateTime) return value;
  return null;
}
