import 'package:flutter_test/flutter_test.dart';
import 'package:mentora/models/class_session.dart';
import 'package:mentora/models/class_summary.dart';
import 'package:mentora/services/schedule_repository.dart';
import 'package:mentora/services/teacher_class_lookup.dart';
import 'package:mentora/services/teacher_dashboard_service.dart';
import 'package:mentora/utils/dashboard_summary.dart';

ClassSession _session(
    String id,
    DateTime start,
    DateTime end, {
      String status = ClassSession.scheduled,
      String teacherId = 't1',
    }) {
  return ClassSession(
    id: id,
    classId: 'c1',
    classTitle: 'Physics',
    teacherId: teacherId,
    startAt: start,
    endAt: end,
    status: status,
  );
}

ClassSummary _class(String id, DateTime createdAt, {String teacherId = 't1'}) {
  return ClassSummary(
    id: id,
    teacherId: teacherId,
    title: 'Class $id',
    createdAt: createdAt,
  );
}

void main() {
  // Today is 15 December 2026, 12:00.
  final now = DateTime(2026, 12, 15, 12);

  group('DashboardSummary.build', () {
    test('everything is zero for a new teacher', () {
      final summary =
      DashboardSummary.build(classes: [], sessions: [], now: now);
      expect(summary.totalClasses, 0);
      expect(summary.upcomingSessions, 0);
      expect(summary.todaySessions, 0);
      expect(summary.nextSession, isNull);
      expect(summary.todayList, isEmpty);
      expect(summary.recentClasses, isEmpty);
    });

    test('counts upcoming and today sessions and picks the next one', () {
      final finishedToday =
      _session('a', DateTime(2026, 12, 15, 9), DateTime(2026, 12, 15, 10));
      final laterToday =
      _session('b', DateTime(2026, 12, 15, 15), DateTime(2026, 12, 15, 16));
      final tomorrow =
      _session('c', DateTime(2026, 12, 16, 10), DateTime(2026, 12, 16, 11));
      final cancelled = _session(
          'd', DateTime(2026, 12, 16, 12), DateTime(2026, 12, 16, 13),
          status: ClassSession.cancelled);
      final completed = _session(
          'e', DateTime(2026, 12, 14, 10), DateTime(2026, 12, 14, 11),
          status: ClassSession.completed);

      final summary = DashboardSummary.build(
        classes: [_class('1', DateTime(2026, 12, 1))],
        sessions: [tomorrow, cancelled, laterToday, completed, finishedToday],
        now: now,
      );

      expect(summary.totalClasses, 1);
      // b and c are still to come. a is finished, d is cancelled, e is completed.
      expect(summary.upcomingSessions, 2);
      // a and b start today.
      expect(summary.todaySessions, 2);
      expect(summary.todayList.map((s) => s.id), ['a', 'b']);
      expect(summary.nextSession?.id, 'b');
    });

    test('a session that is happening now still counts as upcoming', () {
      final inProgress = _session(
          'x', DateTime(2026, 12, 15, 11, 30), DateTime(2026, 12, 15, 12, 30));
      final summary =
      DashboardSummary.build(classes: [], sessions: [inProgress], now: now);
      expect(summary.upcomingSessions, 1);
      expect(summary.nextSession?.id, 'x');
    });

    test('recent classes are the newest three', () {
      final summary = DashboardSummary.build(
        classes: [
          _class('old', DateTime(2026, 11, 1)),
          _class('new', DateTime(2026, 12, 10)),
          _class('mid', DateTime(2026, 12, 1)),
          _class('older', DateTime(2026, 10, 1)),
        ],
        sessions: [],
        now: now,
      );
      expect(summary.totalClasses, 4);
      expect(summary.recentClasses.map((c) => c.id), ['new', 'mid', 'old']);
    });
  });

  group('TeacherDashboardService', () {
    test('loads only the data of the given teacher', () async {
      final service = TeacherDashboardService(
        classes: InMemoryTeacherClassLookup([
          _class('1', DateTime(2026, 12, 1)),
          _class('2', DateTime(2026, 12, 2), teacherId: 't2'),
        ]),
        schedules: InMemoryScheduleRepository([
          _session('a', DateTime(2026, 12, 16, 10), DateTime(2026, 12, 16, 11)),
          _session('b', DateTime(2026, 12, 16, 12), DateTime(2026, 12, 16, 13),
              teacherId: 't2'),
        ]),
        clock: () => now,
      );

      final summary = await service.load('t1');
      expect(summary.totalClasses, 1);
      expect(summary.upcomingSessions, 1);
      expect(summary.nextSession?.id, 'a');
    });
  });
}