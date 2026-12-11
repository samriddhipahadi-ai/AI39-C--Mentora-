import '../models/class_session.dart';
import '../utils/schedule_rules.dart';
import 'schedule_repository.dart';

/// Thrown when something the teacher entered breaks a rule.
/// The message can be shown to the teacher as it is.
class ScheduleException implements Exception {
  const ScheduleException(this.message);

  final String message;

  @override
  String toString() => message;
}

/// Story 4.4: create, edit, cancel and delete class sessions.
/// It checks every rule first, then saves through [ScheduleRepository].
class ScheduleService {
  ScheduleService({ScheduleRepository? repository, DateTime Function()? clock})
      : _repository = repository ?? ScheduleRepository.instance,
        _clock = clock ?? DateTime.now;

  final ScheduleRepository _repository;
  final DateTime Function() _clock;

  Future<List<ClassSession>> load(String teacherId) =>
      _repository.fetchFor(teacherId);

  Future<ClassSession> create({
    required String teacherId,
    required String? classId,
    required String classTitle,
    required DateTime start,
    required DateTime end,
    String meetingLink = '',
    String notes = '',
  }) async {
    _fail(ScheduleRules.checkClass(classId));
    _fail(ScheduleRules.checkTimes(start: start, end: end, now: _clock()));
    _fail(ScheduleRules.checkLink(meetingLink));
    _fail(ScheduleRules.checkNotes(notes));

    final existing = await _repository.fetchFor(teacherId);
    _failOnOverlap(existing, start, end);

    return _repository.add(ClassSession(
      id: '',
      classId: classId!.trim(),
      classTitle: classTitle,
      teacherId: teacherId,
      startAt: start,
      endAt: end,
      meetingLink: meetingLink.trim(),
      notes: notes.trim(),
    ));
  }

  /// Change the time, link or notes of a session that is still scheduled.
  /// Leave a value out (null) to keep it as it is.
  Future<ClassSession> update(
      ClassSession original, {
        DateTime? start,
        DateTime? end,
        String? meetingLink,
        String? notes,
      }) async {
    if (!original.isScheduled) {
      throw const ScheduleException('Only scheduled sessions can be edited.');
    }

    final newStart = start ?? original.startAt;
    final newEnd = end ?? original.endAt;
    final timesChanged =
        newStart != original.startAt || newEnd != original.endAt;

    if (timesChanged) {
      _fail(ScheduleRules.checkTimes(start: newStart, end: newEnd, now: _clock()));
    }
    if (meetingLink != null) _fail(ScheduleRules.checkLink(meetingLink));
    if (notes != null) _fail(ScheduleRules.checkNotes(notes));

    if (timesChanged) {
      final existing = await _repository.fetchFor(original.teacherId);
      _failOnOverlap(existing, newStart, newEnd, ignoreId: original.id);
    }

    final updated = original.copyWith(
      startAt: newStart,
      endAt: newEnd,
      meetingLink: meetingLink?.trim(),
      notes: notes?.trim(),
    );
    await _repository.update(updated);
    return updated;
  }

  Future<ClassSession> cancel(ClassSession session) async {
    if (!session.isScheduled) {
      throw const ScheduleException('Only scheduled sessions can be cancelled.');
    }
    final updated = session.copyWith(status: ClassSession.cancelled);
    await _repository.update(updated);
    return updated;
  }

  Future<void> delete(String id) => _repository.delete(id);

  /// Story 4.3 uses this: when a class is deleted, its sessions go too.
  Future<void> deleteAllForClass(String teacherId, String classId) async {
    final all = await _repository.fetchFor(teacherId);
    for (final s in all) {
      if (s.classId == classId) {
        await _repository.delete(s.id);
      }
    }
  }

  /// Story 4.3 uses this: when a class is renamed, its sessions show the new name.
  Future<void> renameClass(
      String teacherId,
      String classId,
      String newTitle,
      ) async {
    final all = await _repository.fetchFor(teacherId);
    for (final s in all) {
      if (s.classId == classId && s.classTitle != newTitle) {
        await _repository.update(s.copyWith(classTitle: newTitle));
      }
    }
  }

  void _fail(String? message) {
    if (message != null) throw ScheduleException(message);
  }

  void _failOnOverlap(
      List<ClassSession> existing,
      DateTime start,
      DateTime end, {
        String? ignoreId,
      }) {
    final clash =
    ScheduleRules.findOverlap(existing, start, end, ignoreId: ignoreId);
    if (clash != null) {
      throw ScheduleException(
          'This time overlaps with your "${clash.classTitle}" session.');
    }
  }
}