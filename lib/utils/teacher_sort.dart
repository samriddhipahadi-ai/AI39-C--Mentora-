import '../models/teacher.dart';

/// The ways a student can sort the teacher list.
enum TeacherSort {
  topRated('Top rated'),
  nameAZ('Name A-Z');

  const TeacherSort(this.label);

  final String label;
}

class TeacherSorter {
  /// Returns a sorted copy and leaves the original list as it is.
  static List<Teacher> apply(List<Teacher> teachers, TeacherSort sort) {
    final copy = [...teachers];
    switch (sort) {
      case TeacherSort.topRated:
        copy.sort((a, b) {
          final byRating = b.rating.compareTo(a.rating);
          return byRating != 0 ? byRating : a.name.compareTo(b.name);
        });
      case TeacherSort.nameAZ:
        copy.sort(
              (a, b) => a.name.toLowerCase().compareTo(b.name.toLowerCase()),
        );
    }
    return copy;
  }
}