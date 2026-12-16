import '../models/class_session.dart';

/// All the rules for a class session (story 4.4).
/// Every check returns an error message, or null when everything is fine.
class ScheduleRules {
  static const minMinutes = 15;
  static const maxMinutes = 480; // 8 hours
  static const notesMaxLength = 300;
  static const linkMaxLength = 300;

  static String? checkClass(String? classId) {
    if (classId == null || classId.trim().isEmpty) {
      return 'Please choose a class';
    }
    return null;
  }

  static String? checkTimes({
    required DateTime start,
    required DateTime end,
    required DateTime now,
    bool requireFuture = true,
  }) {
    if (!end.isAfter(start)) return 'End time must be after start time';

    final minutes = end.difference(start).inMinutes;
    if (minutes < minMinutes) {
      return 'A session must be at least $minMinutes minutes long';
    }
    if (minutes > maxMinutes) {
      return 'A session cannot be longer than ${maxMinutes ~/ 60} hours';
    }
    if (requireFuture && start.isBefore(now)) {
      return 'Start time cannot be in the past';
    }
    return null;
  }

  /// The meeting link is optional. If it is filled in, it must be http(s).
  static String? checkLink(String? value) {
    final link = (value ?? '').trim();
    if (link.isEmpty) return null;
    if (link.length > linkMaxLength) {
      return 'The link must be at most $linkMaxLength characters';
    }
    final uri = Uri.tryParse(link);
    final ok = uri != null &&
        (uri.scheme == 'http' || uri.scheme == 'https') &&
        uri.host.isNotEmpty;
    return ok ? null : 'Enter a link that starts with http:// or https://';
  }

  static String? checkNotes(String? value) {
    if ((value ?? '').trim().length > notesMaxLength) {
      return 'Notes must be at most $notesMaxLength characters';
    }
    return null;
  }

  /// The first session that overlaps the time from [start] to [end], or null.
  /// Cancelled sessions never block a time. Back-to-back sessions are fine
  /// (one ends exactly when the next one starts).
  static ClassSession? findOverlap(
      List<ClassSession> existing,
      DateTime start,
      DateTime end, {
        String? ignoreId,
      }) {
    for (final s in existing) {
      if (s.id == ignoreId) continue;
      if (s.isCancelled) continue;
      if (s.startAt.isBefore(end) && s.endAt.isAfter(start)) return s;
    }
    return null;
  }
}

