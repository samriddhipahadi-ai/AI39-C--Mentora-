import '../models/teacher_class.dart';
import '../utils/class_form_rules.dart';
import 'class_repository.dart';

/// Thrown when something the teacher entered breaks a rule.
/// The message can be shown to the teacher as it is.
class ClassException implements Exception {
  const ClassException(this.message);

  final String message;

  @override
  String toString() => message;
}

/// Story 4.2: checks every rule, then saves a new class.
class ClassService {
  ClassService({ClassRepository? repository, DateTime Function()? clock})
      : _repository = repository ?? ClassRepository.instance,
        _clock = clock ?? DateTime.now;

  final ClassRepository _repository;
  final DateTime Function() _clock;

  Future<TeacherClass> create({
    required String teacherId,
    required String title,
    required String subject,
    String description = '',
    String classType = 'Group',
    String mode = 'Online',
    required int? price,
    required int? durationMinutes,
    required int? maxStudents,
    required DateTime? startsAt,
  }) async {
    if (teacherId.trim().isEmpty) {
      throw const ClassException('Please sign in again.');
    }

    final error = ClassFormRules.checkAll(
      title: title,
      subject: subject,
      description: description,
      classType: classType,
      mode: mode,
      price: price,
      durationMinutes: durationMinutes,
      maxStudents: maxStudents,
      startsAt: startsAt,
      now: _clock(),
    );
    if (error != null) throw ClassException(error);

    // The same teacher cannot make the same class twice at the same time.
    final existing = await _repository.fetchFor(teacherId);
    final cleanTitle = title.trim();
    final isDuplicate = existing.any((c) =>
    c.title.trim().toLowerCase() == cleanTitle.toLowerCase() &&
        c.startsAt != null &&
        c.startsAt!.isAtSameMomentAs(startsAt!));
    if (isDuplicate) {
      throw const ClassException(
          'You already have a class with this title at this time.');
    }

    // A one-to-one class always has exactly one student.
    final seats = classType == 'One-to-one' ? 1 : maxStudents!;

    return _repository.create(TeacherClass(
      id: '',
      teacherId: teacherId,
      title: cleanTitle,
      subject: subject.trim(),
      description: description.trim(),
      classType: classType,
      mode: mode,
      price: price!,
      durationMinutes: durationMinutes!,
      maxStudents: seats,
      startsAt: startsAt,
      status: TeacherClass.draft,
    ));
  }
}