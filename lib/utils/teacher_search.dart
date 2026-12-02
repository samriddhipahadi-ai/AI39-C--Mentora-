import '../models/teacher.dart';

/// Search text + subject + level in one place. Story 3.2 (search) and
/// story 3.3 (filters) both call this, so they always agree.
class TeacherSearch {
  static List<Teacher> apply(
      List<Teacher> teachers, {
        String query = '',
        String? subject,
        String? level,
      }) {
    final q = query.trim().toLowerCase();
    return [
      for (final t in teachers)
        if ((subject == null || t.subjects.contains(subject)) &&
            (level == null || t.levels.contains(level)) &&
            (q.isEmpty || t.searchText.contains(q)))
          t,
    ];
  }
}