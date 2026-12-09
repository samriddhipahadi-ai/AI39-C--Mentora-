import 'dart:convert';

import '../models/account_role.dart';
import '../models/user_profile.dart';

/// Turns a [UserProfile] into a Firestore map and back.
/// The photo is stored as text (base64) inside the same document.
class UserProfileMapper {
  /// A Firestore document must stay under 1 MB, so bigger photos are skipped.
  static const maxPhotoBytes = 700 * 1000;

  static Map<String, dynamic> toMap(UserProfile p) {
    final photo = p.photoBytes;
    return {
      'role': p.role.name,
      'name': p.name,
      'email': p.email,
      'phone': p.phone,
      'location': p.location,
      'about': p.about,
      'school': p.school,
      'educationSystem': p.educationSystem,
      'classLevel': p.classLevel,
      'stream': p.stream,
      'subjects': p.subjects,
      'qualification': p.qualification,
      'experienceYears': p.experienceYears,
      'availability': p.availability,
      'levels': p.levels,
      if (photo != null && photo.length <= maxPhotoBytes)
        'photoBase64': base64Encode(photo),
    };
  }

  static UserProfile fromMap(Map<String, dynamic> map) {
    final photo = map['photoBase64'] as String?;
    return UserProfile(
      role: AccountRole.values.byName((map['role'] as String?) ?? 'student'),
      name: (map['name'] as String?) ?? '',
      email: (map['email'] as String?) ?? '',
      phone: (map['phone'] as String?) ?? '',
      location: (map['location'] as String?) ?? '',
      about: (map['about'] as String?) ?? '',
      photoBytes: photo == null ? null : base64Decode(photo),
      school: (map['school'] as String?) ?? '',
      educationSystem: (map['educationSystem'] as String?) ?? '+2 (NEB)',
      classLevel: (map['classLevel'] as String?) ?? 'Grade 11',
      stream: (map['stream'] as String?) ?? 'Science',
      subjects: List<String>.from(map['subjects'] ?? const []),
      qualification: (map['qualification'] as String?) ?? '',
      experienceYears: (map['experienceYears'] as String?) ?? '',
      availability: (map['availability'] as String?) ?? '',
      levels: List<String>.from(map['levels'] ?? const []),
    );
  }
}