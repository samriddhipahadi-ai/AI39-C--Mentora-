import 'package:cloud_firestore/cloud_firestore.dart';

import '../utils/firestore_dates.dart';

/// One scheduled lesson of a class (Firestore collection `schedules`).
/// Story 4.4 creates, edits, cancels and deletes these.
class ClassSession {
  const ClassSession({
    required this.id,
    required this.classId,
    required this.classTitle,
    required this.teacherId,
    required this.startAt,
    required this.endAt,
    this.status = scheduled,
    this.meetingLink = '',
    this.notes = '',
  });

  static const scheduled = 'scheduled';
  static const cancelled = 'cancelled';
  static const completed = 'completed';

  final String id;
  final String classId;

  /// Copied from the class, so lists do not need a second query.
  final String classTitle;
  final String teacherId;
  final DateTime startAt;
  final DateTime endAt;
  final String status;
  final String meetingLink;
  final String notes;

  bool get isScheduled => status == scheduled;
  bool get isCancelled => status == cancelled;
  Duration get length => endAt.difference(startAt);

  /// Returns null when the start or end time is missing, so a broken
  /// document is skipped instead of crashing the page.
  static ClassSession? fromMap(String id, Map<String, dynamic> map) {
    final start = FirestoreDates.read(map['startAt']);
    final end = FirestoreDates.read(map['endAt']);
    if (start == null || end == null) return null;

    return ClassSession(
      id: id,
      classId: (map['classId'] as String?) ?? '',
      classTitle: (map['classTitle'] as String?) ?? 'Untitled class',
      teacherId: (map['teacherId'] as String?) ?? '',
      startAt: start,
      endAt: end,
      status: (map['status'] as String?) ?? scheduled,
      meetingLink: (map['meetingLink'] as String?) ?? '',
      notes: (map['notes'] as String?) ?? '',
    );
  }

  Map<String, dynamic> toMap() => {
    'classId': classId,
    'classTitle': classTitle,
    'teacherId': teacherId,
    'startAt': Timestamp.fromDate(startAt),
    'endAt': Timestamp.fromDate(endAt),
    'status': status,
    'meetingLink': meetingLink,
    'notes': notes,
  };

  ClassSession copyWith({
    String? id,
    String? classId,
    String? classTitle,
    DateTime? startAt,
    DateTime? endAt,
    String? status,
    String? meetingLink,
    String? notes,
  }) {
    return ClassSession(
      id: id ?? this.id,
      classId: classId ?? this.classId,
      classTitle: classTitle ?? this.classTitle,
      teacherId: teacherId,
      startAt: startAt ?? this.startAt,
      endAt: endAt ?? this.endAt,
      status: status ?? this.status,
      meetingLink: meetingLink ?? this.meetingLink,
      notes: notes ?? this.notes,
    );
  }
}