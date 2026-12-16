import 'package:flutter_test/flutter_test.dart';
import 'package:mentora/models/class_session.dart';
import 'package:mentora/services/schedule_repository.dart';
import 'package:mentora/services/schedule_service.dart';

Matcher _failsWith(String message) => throwsA(
  isA<ScheduleException>().having((e) => e.message, 'message', message),
);

void main() {
  late InMemoryScheduleRepository repo;
  late ScheduleService service;

  final now = DateTime(2026, 12, 15, 9);

  Future<ClassSession> make({
    String teacherId = 't1',
    String classId = 'c1',
    String classTitle = 'Physics',
    int day = 16,
    int startHour = 10,
    int startMinute = 0,
    int endHour = 11,
    int endMinute = 0,
  }) {
    return service.create(
      teacherId: teacherId,
      classId: classId,
      classTitle: classTitle,
      start: DateTime(2026, 12, day, startHour, startMinute),
      end: DateTime(2026, 12, day, endHour, endMinute),
    );
  }

  setUp(() {
    repo = InMemoryScheduleRepository();
    service = ScheduleService(repository: repo, clock: () => now);
  });

  group('create', () {
    test('saves a valid session and cleans the text', () async {
      final saved = await service.create(
        teacherId: 't1',
        classId: 'c1',
        classTitle: 'Physics',
        start: DateTime(2026, 12, 16, 10),
        end: DateTime(2026, 12, 16, 11),
        meetingLink: ' https://meet.jit.si/mentora ',
        notes: ' bring your book ',
      );

      expect(saved.id, 'session-1');
      expect(saved.isScheduled, isTrue);
      expect(saved.meetingLink, 'https://meet.jit.si/mentora');
      expect(saved.notes, 'bring your book');
      expect(repo.sessions, hasLength(1));
    });

    test('rejects a missing class', () async {
      await expectLater(
        service.create(
          teacherId: 't1',
          classId: null,
          classTitle: '',
          start: DateTime(2026, 12, 16, 10),
          end: DateTime(2026, 12, 16, 11),
        ),
        _failsWith('Please choose a class'),
      );
      expect(repo.sessions, isEmpty);
    });

    test('rejects a start time in the past', () async {
      await expectLater(
        service.create(
          teacherId: 't1',
          classId: 'c1',
          classTitle: 'Physics',
          start: DateTime(2026, 12, 14, 10),
          end: DateTime(2026, 12, 14, 11),
        ),
        _failsWith('Start time cannot be in the past'),
      );
    });

    test('rejects a bad meeting link', () async {
      await expectLater(
        service.create(
          teacherId: 't1',
          classId: 'c1',
          classTitle: 'Physics',
          start: DateTime(2026, 12, 16, 10),
          end: DateTime(2026, 12, 16, 11),
          meetingLink: 'ftp://nope',
        ),
        _failsWith('Enter a link that starts with http:// or https://'),
      );
    });

    test('rejects a time that overlaps another session', () async {
      await make();
      await expectLater(
        make(startHour: 10, startMinute: 30, endHour: 11, endMinute: 30),
        _failsWith('This time overlaps with your "Physics" session.'),
      );
      expect(repo.sessions, hasLength(1));
    });

    test('allows back-to-back sessions', () async {
      await make();
      await make(startHour: 11, endHour: 12);
      expect(repo.sessions, hasLength(2));
    });

    test('another teacher at the same time does not block', () async {
      await make(teacherId: 't2');
      await make(teacherId: 't1');
      expect(repo.sessions, hasLength(2));
    });
  });

  group('update', () {
    test('changes only the notes', () async {
      final created = await make();
      final updated = await service.update(created, notes: ' new notes ');
      expect(updated.notes, 'new notes');
      expect(updated.startAt, created.startAt);
      expect(repo.sessions.first.notes, 'new notes');
    });

    test('can move a session into its own old time', () async {
      final created = await make();
      final updated = await service.update(
        created,
        start: DateTime(2026, 12, 16, 10, 30),
        end: DateTime(2026, 12, 16, 11, 30),
      );
      expect(updated.startAt, DateTime(2026, 12, 16, 10, 30));
    });

    test('rejects moving into another session', () async {
      await make();
      final second =
      await make(classTitle: 'Maths', startHour: 12, endHour: 13);
      await expectLater(
        service.update(
          second,
          start: DateTime(2026, 12, 16, 10, 30),
          end: DateTime(2026, 12, 16, 11, 30),
        ),
        _failsWith('This time overlaps with your "Physics" session.'),
      );
    });

    test('rejects moving to a time in the past', () async {
      final created = await make();
      await expectLater(
        service.update(
          created,
          start: DateTime(2026, 12, 14, 10),
          end: DateTime(2026, 12, 14, 11),
        ),
        _failsWith('Start time cannot be in the past'),
      );
    });

    test('a cancelled session cannot be edited', () async {
      final created = await make();
      final cancelled = await service.cancel(created);
      await expectLater(
        service.update(cancelled, notes: 'x'),
        _failsWith('Only scheduled sessions can be edited.'),
      );
    });
  });

  group('cancel and delete', () {
    test('cancel marks the session and frees the time', () async {
      final created = await make();
      final cancelled = await service.cancel(created);
      expect(cancelled.isCancelled, isTrue);

      // The same time can be used again.
      await make();
      expect(repo.sessions, hasLength(2));
    });

    test('a session cannot be cancelled twice', () async {
      final created = await make();
      final cancelled = await service.cancel(created);
      await expectLater(
        service.cancel(cancelled),
        _failsWith('Only scheduled sessions can be cancelled.'),
      );
    });

    test('delete removes the session', () async {
      final created = await make();
      await service.delete(created.id);
      expect(repo.sessions, isEmpty);
    });

    test('deleteAllForClass removes only that class', () async {
      await make(classId: 'c1');
      await make(classId: 'c2', startHour: 12, endHour: 13);
      await service.deleteAllForClass('t1', 'c1');
      expect(repo.sessions, hasLength(1));
      expect(repo.sessions.first.classId, 'c2');
    });

    test('renameClass updates the title on its sessions', () async {
      await make(classId: 'c1');
      await make(classId: 'c2', classTitle: 'Maths', startHour: 12, endHour: 13);
      await service.renameClass('t1', 'c1', 'Advanced Physics');

      final titles = {for (final s in repo.sessions) s.classId: s.classTitle};
      expect(titles['c1'], 'Advanced Physics');
      expect(titles['c2'], 'Maths');
    });
  });
}