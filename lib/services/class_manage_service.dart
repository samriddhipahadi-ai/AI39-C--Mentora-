import '../models/teacher_class.dart';
import '../utils/class_form_rules.dart';
import 'class_repository.dart';
import 'class_service.dart';
import 'schedule_service.dart';

/// Story 4.3: edit and delete a class.
/// Uses the same rules as the Create class form.
class ClassManageService {
  ClassManageService({
    ClassRepository? classes,
    ScheduleService? schedules,
    DateTime Function()? clock,
  })  : _classes = classes ?? ClassRepository.instance,
        _schedules = schedules ?? ScheduleService(),
        _clock = clock ?? DateTime.now;

  final ClassRepository _classes;
  final ScheduleService _schedules;
  final DateTime Function() _clock;

  Future<TeacherClass> edit(
      TeacherClass original, {
        required String title,
        required String subject,
        String description = '',
        required String classType,
        required String mode,
        required int? price,
        required int? durationMinutes,
        required int? maxStudents,
        required DateTime? startsAt,
      }) async {
    // A start time in the past is fine if the teacher did not change it.
    final startChanged = !_sameMoment(startsAt, original.startsAt);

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
      requireFutureStart: startChanged,
    );
    if (error != null) throw ClassException(error);

    // A one-to-one class always has exactly one student.
    final seats = classType == 'One-to-one' ? 1 : maxStudents!;

    final updated = original.copyWith(
      title: title.trim(),
      subject: subject.trim(),
      description: description.trim(),
      classType: classType,
      mode: mode,
      price: price!,
      durationMinutes: durationMinutes!,
      maxStudents: seats,
      startsAt: startsAt,
    );

    await _classes.update(updated);

    // Sessions keep a copy of the class title, so keep it up to date.
    if (updated.title != original.title) {
      await _schedules.renameClass(
          original.teacherId, original.id, updated.title);
    }
    return updated;
  }

  /// Deletes the class and all of its scheduled sessions.
  Future<void> delete(TeacherClass item) async {
    await _schedules.deleteAllForClass(item.teacherId, item.id);
    await _classes.delete(item.id);
  }

  bool _sameMoment(DateTime? a, DateTime? b) {
    if (a == null || b == null) return a == b;
    return a.isAtSameMomentAs(b);
  }
}