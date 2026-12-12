import 'package:flutter_test/flutter_test.dart';
import 'package:mentora/models/class_session.dart';
import 'package:mentora/utils/schedule_rules.dart';

ClassSession _session(
    String id,
    DateTime start,
    DateTime end, {
      String status = ClassSession.scheduled,
    }) {
  return ClassSession(
    id: id,
    classId: 'c1',
    classTitle: 'Physics',
    teacherId: 't1',
    startAt: start,
    endAt: end,
    status: status,
  );
}

void main() {
  final now = DateTime(2026, 12, 15, 9);
  final start = DateTime(2026, 12, 16, 10);

  group('checkClass', () {
    test('asks for a class when none is chosen', () {
      expect(ScheduleRules.checkClass(null), 'Please choose a class');
      expect(ScheduleRules.checkClass('   '), 'Please choose a class');
    });

    test('accepts a chosen class', () {
      expect(ScheduleRules.checkClass('c1'), isNull);
    });
  });

  group('checkTimes', () {
    test('accepts a normal one hour session', () {
      final end = start.add(const Duration(hours: 1));
      expect(ScheduleRules.checkTimes(start: start, end: end, now: now), isNull);
    });

    test('rejects an end time before the start time', () {
      final end = start.subtract(const Duration(hours: 1));
      expect(ScheduleRules.checkTimes(start: start, end: end, now: now),
          'End time must be after start time');
    });

    test('rejects an end time equal to the start time', () {
      expect(ScheduleRules.checkTimes(start: start, end: start, now: now),
          'End time must be after start time');
    });

    test('rejects a session shorter than 15 minutes', () {
      final end = start.add(const Duration(minutes: 10));
      expect(ScheduleRules.checkTimes(start: start, end: end, now: now),
          'A session must be at least 15 minutes long');
    });

    test('accepts exactly 15 minutes and exactly 8 hours', () {
      expect(
        ScheduleRules.checkTimes(
            start: start,
            end: start.add(const Duration(minutes: 15)),
            now: now),
        isNull,
      );
      expect(
        ScheduleRules.checkTimes(
            start: start, end: start.add(const Duration(hours: 8)), now: now),
        isNull,
      );
    });

    test('rejects a session longer than 8 hours', () {
      final end = start.add(const Duration(hours: 9));
      expect(ScheduleRules.checkTimes(start: start, end: end, now: now),
          'A session cannot be longer than 8 hours');
    });

    test('rejects a start time in the past', () {
      final pastStart = DateTime(2026, 12, 14, 10);
      final end = pastStart.add(const Duration(hours: 1));
      expect(ScheduleRules.checkTimes(start: pastStart, end: end, now: now),
          'Start time cannot be in the past');
    });

    test('allows a past start time when requireFuture is false', () {
      final pastStart = DateTime(2026, 12, 14, 10);
      final end = pastStart.add(const Duration(hours: 1));
      expect(
        ScheduleRules.checkTimes(
            start: pastStart, end: end, now: now, requireFuture: false),
        isNull,
      );
    });
  });

  group('checkLink', () {
    test('an empty link is fine because it is optional', () {
      expect(ScheduleRules.checkLink(''), isNull);
      expect(ScheduleRules.checkLink(null), isNull);
    });

    test('accepts http and https links', () {
      expect(ScheduleRules.checkLink('https://meet.jit.si/mentora'), isNull);
      expect(ScheduleRules.checkLink('http://example.com/room'), isNull);
    });

    test('rejects links that are not http or https', () {
      const message = 'Enter a link that starts with http:// or https://';
      expect(ScheduleRules.checkLink('ftp://example.com'), message);
      expect(ScheduleRules.checkLink('not a link'), message);
      expect(ScheduleRules.checkLink('https://'), message);
    });

    test('rejects a link longer than 300 characters', () {
      final long = 'https://example.com/${'a' * 300}';
      expect(ScheduleRules.checkLink(long),
          'The link must be at most 300 characters');
    });
  });

  group('checkNotes', () {
    test('accepts 300 characters and rejects 301', () {
      expect(ScheduleRules.checkNotes('a' * 300), isNull);
      expect(ScheduleRules.checkNotes('a' * 301),
          'Notes must be at most 300 characters');
    });
  });

  group('findOverlap', () {
    final existing = [
      _session('s1', DateTime(2026, 12, 16, 10), DateTime(2026, 12, 16, 11)),
    ];

    test('finds a session that overlaps', () {
      final clash = ScheduleRules.findOverlap(existing,
          DateTime(2026, 12, 16, 10, 30), DateTime(2026, 12, 16, 11, 30));
      expect(clash?.id, 's1');
    });

    test('back-to-back sessions do not overlap', () {
      expect(
        ScheduleRules.findOverlap(existing, DateTime(2026, 12, 16, 11),
            DateTime(2026, 12, 16, 12)),
        isNull,
      );
      expect(
        ScheduleRules.findOverlap(existing, DateTime(2026, 12, 16, 9),
            DateTime(2026, 12, 16, 10)),
        isNull,
      );
    });

    test('a cancelled session does not block the time', () {
      final withCancelled = [
        _session('s1', DateTime(2026, 12, 16, 10), DateTime(2026, 12, 16, 11),
            status: ClassSession.cancelled),
      ];
      expect(
        ScheduleRules.findOverlap(withCancelled, DateTime(2026, 12, 16, 10),
            DateTime(2026, 12, 16, 11)),
        isNull,
      );
    });

    test('the session being edited is ignored', () {
      expect(
        ScheduleRules.findOverlap(existing, DateTime(2026, 12, 16, 10, 15),
            DateTime(2026, 12, 16, 10, 45),
            ignoreId: 's1'),
        isNull,
      );
    });
  });
}