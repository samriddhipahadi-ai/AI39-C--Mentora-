import '../utils/dashboard_summary.dart';
import 'schedule_repository.dart';
import 'teacher_class_lookup.dart';

/// Loads everything the teacher home page needs (story 4.1).
class TeacherDashboardService {
  TeacherDashboardService({
    TeacherClassLookup? classes,
    ScheduleRepository? schedules,
    DateTime Function()? clock,
  })  : _classes = classes ?? TeacherClassLookup.instance,
        _schedules = schedules ?? ScheduleRepository.instance,
        _clock = clock ?? DateTime.now;

  final TeacherClassLookup _classes;
  final ScheduleRepository _schedules;
  final DateTime Function() _clock;

  Future<DashboardSummary> load(String teacherId) async {
    // Start both reads together, then wait for both.
    final classesFuture = _classes.fetchFor(teacherId);
    final sessionsFuture = _schedules.fetchFor(teacherId);
    final classes = await classesFuture;
    final sessions = await sessionsFuture;

    return DashboardSummary.build(
      classes: classes,
      sessions: sessions,
      now: _clock(),
    );
  }
}