import '../models/class_session.dart';
import '../models/class_summary.dart';

/// The numbers and lists on the teacher home dashboard (story 4.1).
class DashboardSummary {
  const DashboardSummary({
    required this.totalClasses,
    required this.upcomingSessions,
    required this.todaySessions,
    required this.nextSession,
    required this.todayList,
    required this.recentClasses,
  });

  final int totalClasses;

  /// Scheduled sessions that have not finished yet.
  final int upcomingSessions;

  /// Scheduled sessions that start today.
  final int todaySessions;

  final ClassSession? nextSession;
  final List<ClassSession> todayList;
  final List<ClassSummary> recentClasses;

  factory DashboardSummary.build({
    required List<ClassSummary> classes,
    required List<ClassSession> sessions,
    required DateTime now,
    int recentLimit = 3,
  }) {
    final scheduled = sessions.where((s) => s.isScheduled).toList()
      ..sort((a, b) => a.startAt.compareTo(b.startAt));

    final upcoming = scheduled.where((s) => s.endAt.isAfter(now)).toList();
    final today = scheduled.where((s) => _sameDay(s.startAt, now)).toList();

    final oldest = DateTime.fromMillisecondsSinceEpoch(0);
    final recent = [...classes]
      ..sort((a, b) =>
          (b.createdAt ?? oldest).compareTo(a.createdAt ?? oldest));

    return DashboardSummary(
      totalClasses: classes.length,
      upcomingSessions: upcoming.length,
      todaySessions: today.length,
      nextSession: upcoming.isEmpty ? null : upcoming.first,
      todayList: today,
      recentClasses: recent.take(recentLimit).toList(),
    );
  }

  static bool _sameDay(DateTime a, DateTime b) =>
      a.year == b.year && a.month == b.month && a.day == b.day;
}