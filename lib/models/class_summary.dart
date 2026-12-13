import '../utils/firestore_dates.dart';

/// One class made by a teacher (Firestore collection `classes`).
/// Story 4.2 creates these. Story 4.1 and 4.4 only READ them,
/// so every field has a safe default.
class ClassSummary {
  const ClassSummary({
    required this.id,
    required this.teacherId,
    required this.title,
    this.subject = '',
    this.createdAt,
  });

  final String id;

  /// The teacher's Firebase user id.
  final String teacherId;
  final String title;
  final String subject;
  final DateTime? createdAt;

  factory ClassSummary.fromMap(String id, Map<String, dynamic> map) {
    return ClassSummary(
      id: id,
      teacherId: (map['teacherId'] as String?) ?? '',
      title: (map['title'] as String?) ?? 'Untitled class',
      subject: (map['subject'] as String?) ?? '',
      createdAt: FirestoreDates.read(map['createdAt']),
    );
  }
}