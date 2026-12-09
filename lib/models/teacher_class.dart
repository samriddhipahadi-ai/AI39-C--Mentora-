import 'package:cloud_firestore/cloud_firestore.dart';

/// One class made by a teacher (Firestore collection `classes`).
/// Story 4.2 creates it, story 4.3 edits and deletes it, and the teacher
/// home dashboard (story 4.1) reads it.
class TeacherClass {
  const TeacherClass({
    required this.id,
    required this.teacherId,
    required this.title,
    required this.subject,
    this.description = '',
    this.classType = 'Group',
    this.mode = 'Online',
    this.price = 0,
    this.durationMinutes = 60,
    this.maxStudents = 20,
    this.startsAt,
    this.status = draft,
    this.createdAt,
  });

  static const draft = 'draft';
  static const published = 'published';

  /// Same options as the dropdowns in the Create class form.
  static const classTypes = ['Group', 'One-to-one'];
  static const modes = ['Online', 'In person'];

  final String id;

  /// The teacher's Firebase user id.
  final String teacherId;

  final String title;
  final String subject;
  final String description;
  final String classType;
  final String mode;

  /// Price in Rs.
  final int price;

  final int durationMinutes;
  final int maxStudents;

  /// The "Date and time" chosen in the form.
  final DateTime? startsAt;

  final String status;
  final DateTime? createdAt;

  factory TeacherClass.fromMap(
      String id,
      Map<String, dynamic> map,
      ) {
    return TeacherClass(
      id: id,
      teacherId: (map['teacherId'] as String?) ?? '',
      title: (map['title'] as String?) ?? 'Untitled class',
      subject: (map['subject'] as String?) ?? '',
      description: (map['description'] as String?) ?? '',
      classType: (map['classType'] as String?) ?? 'Group',
      mode: (map['mode'] as String?) ?? 'Online',
      price: (map['price'] as num?)?.toInt() ?? 0,
      durationMinutes:
      (map['durationMinutes'] as num?)?.toInt() ?? 60,
      maxStudents: (map['maxStudents'] as num?)?.toInt() ?? 20,
      startsAt: _toDate(map['startsAt']),
      status: (map['status'] as String?) ?? draft,
      createdAt: _toDate(map['createdAt']),
    );
  }

  /// What is saved in Firestore.
  /// `id` and `createdAt` are left out:
  /// the id is the document name and Firestore sets createdAt itself.
  Map<String, dynamic> toMap() {
    final start = startsAt;

    return {
      'teacherId': teacherId,
      'title': title,
      'subject': subject,
      'description': description,
      'classType': classType,
      'mode': mode,
      'price': price,
      'durationMinutes': durationMinutes,
      'maxStudents': maxStudents,
      'startsAt': start == null
          ? null
          : Timestamp.fromDate(start),
      'status': status,
    };
  }

  TeacherClass copyWith({
    String? id,
    String? title,
    String? subject,
    String? description,
    String? classType,
    String? mode,
    int? price,
    int? durationMinutes,
    int? maxStudents,
    DateTime? startsAt,
    String? status,
  }) {
    return TeacherClass(
      id: id ?? this.id,
      teacherId: teacherId,
      title: title ?? this.title,
      subject: subject ?? this.subject,
      description: description ?? this.description,
      classType: classType ?? this.classType,
      mode: mode ?? this.mode,
      price: price ?? this.price,
      durationMinutes:
      durationMinutes ?? this.durationMinutes,
      maxStudents: maxStudents ?? this.maxStudents,
      startsAt: startsAt ?? this.startsAt,
      status: status ?? this.status,
      createdAt: createdAt,
    );
  }
}

/// Firestore saves dates as `Timestamp`.
/// Returns null when missing.
DateTime? _toDate(Object? value) {
  if (value is Timestamp) {
    return value.toDate();
  }

  if (value is DateTime) {
    return value;
  }

  return null;
}