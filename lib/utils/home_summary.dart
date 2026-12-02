import '../models/academic_levels.dart';
import '../models/teacher.dart';
import '../models/user_profile.dart';

/// The numbers and lists shown on the student home page.
class HomeSummary {
  const HomeSummary({
    required this.subjectCount,
    required this.level,
    required this.teacherCount,
  });

  final int subjectCount;

  /// One of Grade 10, Grade 11, Grade 12 or Bachelor.
  final String level;

  final int teacherCount;

  factory HomeSummary.from(
      UserProfile profile,
      List<Teacher> teachers,
      ) {
    return HomeSummary(
      subjectCount: profile.subjects.length,
      level: AcademicLevels.fromClassLevel(profile.classLevel),
      teacherCount: teachers.length,
    );
  }

  /// Highest rated teachers first. Story 3.4 replaces this.
  static List<Teacher> topRated(
      List<Teacher> teachers, {
        int limit = 3,
      }) {
    final sorted = [...teachers]
      ..sort((a, b) {
        final byRating = b.rating.compareTo(a.rating);
        return byRating != 0
            ? byRating
            : a.name.compareTo(b.name);
      });

    return sorted.take(limit).toList();
  }
}