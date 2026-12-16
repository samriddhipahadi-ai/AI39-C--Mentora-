import 'package:cloud_firestore/cloud_firestore.dart';

/// Firestore saves dates as `Timestamp`. This turns one into a normal DateTime.
class FirestoreDates {
  /// Returns null when the value is missing or is not a date.
  static DateTime? read(Object? value) {
    if (value is Timestamp) return value.toDate();
    if (value is DateTime) return value;
    return null;
  }
}


