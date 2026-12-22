import 'package:cloud_firestore/cloud_firestore.dart';

/// A student's request to join a class (story 6.1).
/// Stored in the Firestore collection `enrollments`.
class Enrollment {
  const Enrollment({
    required this.id,
    required this.classId,
    required this.classTitle,
    required this.teacherId,
    required this.teacherName,
    required this.studentId,
    required this.studentName,
    required this.studentEmail,
    required this.status,
    this.reason = '',
    this.requestedAt,
  });

  static const String pending = 'pending';
  static const String approved = 'approved';
  static const String rejected = 'rejected';
  static const String removed = 'removed';

  final String id;
  final String classId;
  final String classTitle;
  final String teacherId;
  final String teacherName;
  final String studentId;
  final String studentName;
  final String studentEmail;

  /// "pending", "approved", "rejected" or "removed".
  final String status;

  /// Why the teacher rejected or removed the student.
  final String reason;
  final DateTime? requestedAt;

  bool get isPending => status == pending;
  bool get isApproved => status == approved;
  bool get isRejected => status == rejected;

  /// One request per student per class: the id is made from both.
  static String idFor(String classId, String studentId) =>
      '${classId}_$studentId';

  factory Enrollment.fromMap(String id, Map<String, dynamic> map) {
    String text(String key) => (map[key] ?? '').toString();

    var status = text('status').toLowerCase();
    if (status != approved && status != rejected && status != removed) {
      status = pending;
    }
    final at = map['requestedAt'];

    return Enrollment(
      id: id,
      classId: text('classId'),
      classTitle: text('classTitle'),
      teacherId: text('teacherId'),
      teacherName: text('teacherName'),
      studentId: text('studentId'),
      studentName: text('studentName'),
      studentEmail: text('studentEmail'),
      status: status,
      reason: text('reason'),
      requestedAt: at is Timestamp ? at.toDate() : null,
    );
  }
}