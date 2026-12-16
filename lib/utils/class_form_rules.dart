import '../models/teacher_class.dart';

/// All the rules for the Create class form (story 4.2).
/// Story 4.3 (edit) uses the same rules.
/// Every check returns an error message, or null when everything is fine.
class ClassFormRules {
  static const titleMin = 3;
  static const titleMax = 80;
  static const subjectMin = 2;
  static const subjectMax = 40;
  static const descriptionMax = 500;
  static const priceMax = 1000000;
  static const durationMin = 15;
  static const durationMax = 480; // 8 hours
  static const maxStudentsLimit = 500;

  /// Turns text from a form field into a number. Returns null if it is not one.
  static int? parseNumber(String? text) => int.tryParse((text ?? '').trim());

  static String? checkTitle(String? value) {
    final text = (value ?? '').trim();
    if (text.isEmpty) return 'Class title is required';
    if (text.length < titleMin) {
      return 'Title must be at least $titleMin letters';
    }
    if (text.length > titleMax) {
      return 'Title must be at most $titleMax letters';
    }
    return null;
  }

  static String? checkSubject(String? value) {
    final text = (value ?? '').trim();
    if (text.isEmpty) return 'Subject is required';
    if (text.length < subjectMin) {
      return 'Subject must be at least $subjectMin letters';
    }
    if (text.length > subjectMax) {
      return 'Subject must be at most $subjectMax letters';
    }
    return null;
  }

  static String? checkDescription(String? value) {
    if ((value ?? '').trim().length > descriptionMax) {
      return 'Description must be at most $descriptionMax characters';
    }
    return null;
  }

  static String? checkPrice(int? price) {
    if (price == null || price <= 0) return 'Enter a valid price';
    if (price > priceMax) return 'Price cannot be more than Rs. $priceMax';
    return null;
  }

  static String? checkDuration(int? minutes) {
    if (minutes == null || minutes <= 0) return 'Enter a valid duration';
    if (minutes < durationMin) {
      return 'Duration must be at least $durationMin minutes';
    }
    if (minutes > durationMax) {
      return 'Duration cannot be more than ${durationMax ~/ 60} hours';
    }
    return null;
  }

  static String? checkMaxStudents(int? count) {
    if (count == null || count <= 0) return 'Enter a valid number of students';
    if (count > maxStudentsLimit) {
      return 'Maximum students cannot be more than $maxStudentsLimit';
    }
    return null;
  }

  static String? checkStartsAt(
      DateTime? start,
      DateTime now, {
        bool requireFuture = true,
      }) {
    if (start == null) return 'Choose a date and time';
    if (requireFuture && start.isBefore(now)) {
      return 'The class cannot start in the past';
    }
    return null;
  }

  /// Checks everything and returns the first error, or null if all is fine.
  static String? checkAll({
    required String? title,
    required String? subject,
    required String? description,
    required String classType,
    required String mode,
    required int? price,
    required int? durationMinutes,
    required int? maxStudents,
    required DateTime? startsAt,
    required DateTime now,
    bool requireFutureStart = true,
  }) {
    if (!TeacherClass.classTypes.contains(classType)) {
      return 'Choose a class type';
    }
    if (!TeacherClass.modes.contains(mode)) return 'Choose a mode';

    return checkTitle(title) ??
        checkSubject(subject) ??
        checkDescription(description) ??
        checkPrice(price) ??
        checkDuration(durationMinutes) ??
        checkMaxStudents(maxStudents) ??
        checkStartsAt(startsAt, now, requireFuture: requireFutureStart);
  }
}