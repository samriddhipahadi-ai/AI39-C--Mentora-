import 'package:flutter_test/flutter_test.dart';
import 'package:mentora/models/class_session.dart';
import 'package:mentora/models/teacher_class.dart';
import 'package:mentora/services/class_manage_service.dart';
import 'package:mentora/services/class_repository.dart';
import 'package:mentora/services/class_service.dart';
import 'package:mentora/services/schedule_repository.dart';
import 'package:mentora/services/schedule_service.dart';

Matcher _failsWith(String message) => throwsA(
  isA<ClassException>().having((e) => e.message, 'message', message),
);

void main() {
  late InMemoryClassRepository classRepo;
  late InMemoryScheduleRepository scheduleRepo;
  late ClassManageService manage;

  final now = DateTime(2026, 12, 15, 9);

  Future<TeacherClass> addClass({
    String title = 'Physics',
    DateTime? startsAt,
  }) {
    return classRepo.create(TeacherClass(
      id: '',
      teacherId: 't1',
      title: title,
      subject: 'Physics',
      price: 1000,
      startsAt: startsAt ?? DateTime(2026, 12, 20, 10),
    ));
  }

  Future<ClassSession> addSession(String classId, String title, int hour) {
    return scheduleRepo.add(ClassSession(
      id: '',
      classId: classId,
      classTitle: title,
      teacherId: 't1',
      startAt: DateTime(2026, 12, 21, hour),
      endAt: DateTime(2026, 12, 21, hour + 1),
    ));
  }

  Future<TeacherClass> edit(
      TeacherClass original, {
        String title = 'Physics',
        String classType = 'Group',
        int? price = 1000,
        DateTime? startsAt,
      }) {
    return manage.edit(
      original,
      title: title,
      subject: 'Physics',
      classType: classType,
      mode: 'Online',
      price: price,
      durationMinutes: 60,
      maxStudents: 20,
      startsAt: startsAt ?? original.startsAt,
    );
  }

  setUp(() {
    classRepo = InMemoryClassRepository();
    scheduleRepo = InMemoryScheduleRepository();
    manage = ClassManageService(
      classes: classRepo,
      schedules: ScheduleService(repository: scheduleRepo, clock: () => now),
      clock: () => now,
    );
  });

  group('edit', () {
    test('saves the changes and cleans the text', () async {
      final original = await addClass();
      final updated = await edit(original, title: '  Advanced Physics ', price: 1500);

      expect(updated.title, 'Advanced Physics');
      expect(updated.price, 1500);
      expect(classRepo.classes.first.title, 'Advanced Physics');
      expect(classRepo.classes.first.price, 1500);
    });

    test('rejects a bad title and saves nothing', () async {
      final original = await addClass();
      await expectLater(
        edit(original, title: 'ab'),
        _failsWith('Title must be at least 3 letters'),
      );
      expect(classRepo.classes.first.title, 'Physics');
    });

    test('rejects a price of zero', () async {
      final original = await addClass();
      await expectLater(
        edit(original, price: 0),
        _failsWith('Enter a valid price'),
      );
    });

    test('an old start time is fine if it was not changed', () async {
      final original = await addClass(startsAt: DateTime(2026, 12, 10, 10));
      final updated = await edit(original, title: 'Physics Revision');
      expect(updated.title, 'Physics Revision');
    });

    test('moving the start time to the past is rejected', () async {
      final original = await addClass();
      await expectLater(
        edit(original, startsAt: DateTime(2026, 12, 11, 10)),
        _failsWith('The class cannot start in the past'),
      );
    });

    test('a one-to-one class always has one student', () async {
      final original = await addClass();
      final updated = await edit(original, classType: 'One-to-one');
      expect(updated.maxStudents, 1);
    });

    test('renaming a class renames its sessions', () async {
      final original = await addClass();
      await addSession(original.id, 'Physics', 10);

      await edit(original, title: 'Advanced Physics');

      expect(scheduleRepo.sessions.first.classTitle, 'Advanced Physics');
    });
  });

  group('delete', () {
    test('removes the class and its sessions, but not other classes', () async {
      final physics = await addClass(title: 'Physics');
      final maths = await addClass(title: 'Maths');
      await addSession(physics.id, 'Physics', 10);
      await addSession(maths.id, 'Maths', 12);

      await manage.delete(physics);

      expect(classRepo.classes.map((c) => c.id), [maths.id]);
      expect(scheduleRepo.sessions, hasLength(1));
      expect(scheduleRepo.sessions.first.classId, maths.id);
    });
  });
}