import '../models/user_profile.dart';

/// Turns a teacher's profile into the document stored in the `teachers`
/// collection, which is what Discover, search and the filters read.
///
/// rating, reviews and pricePerClass are left out on purpose, so saving a
/// profile never wipes a rating that was added later.
class TeacherPublisher {
  static Map<String, dynamic> toMap(UserProfile p) {
    return {
      'name': p.name,
      'qualification': p.qualification,
      'about': p.about,
      'subjects': p.subjects,
      'levels': p.levels,
      'experienceYears': int.tryParse(p.experienceYears.trim()) ?? 0,
      'availability': p.availability,
    };
  }
}