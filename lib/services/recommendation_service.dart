import '../models/academic_levels.dart';
import '../models/teacher.dart';
import '../models/user_profile.dart';

/// Picks the teachers that fit a student best.
///
/// A teacher gets 2 points for every subject the student has that the teacher
/// teaches, and 3 points if the teacher teaches the student's level.
/// Teachers with 0 points are left out. At most 5 teachers are returned.
class RecommendationService {
  static const maxResults = 5;
  static const subjectPoints = 2;
  static const levelPoints = 3;

  static int score(UserProfile student, Teacher teacher) {
    var points = 0;
    for (final subject in student.subjects) {
      if (teacher.subjects.contains(subject)) points += subjectPoints;
    }
    final level = AcademicLevels.fromClassLevel(student.classLevel);
    if (teacher.levels.contains(level)) points += levelPoints;
    return points;
  }

  /// Best match first. Same points: higher rating first, then name A to Z.
  static List<Teacher> recommend(UserProfile student, List<Teacher> all) {
    final scored = [
      for (final t in all) (teacher: t, points: score(student, t)),
    ].where((s) => s.points > 0).toList();

    scored.sort((a, b) {
      final byPoints = b.points.compareTo(a.points);
      if (byPoints != 0) return byPoints;
      final byRating = b.teacher.rating.compareTo(a.teacher.rating);
      if (byRating != 0) return byRating;
      return a.teacher.name.compareTo(b.teacher.name);
    });

    return scored.take(maxResults).map((s) => s.teacher).toList();
  }
}