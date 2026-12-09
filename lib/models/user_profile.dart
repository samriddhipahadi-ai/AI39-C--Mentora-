import 'dart:typed_data';

import 'account_role.dart';

/// Everything the app knows about one user (a student or a teacher).
class UserProfile {
  const UserProfile({
    required this.role,
    required this.name,
    required this.email,
    this.phone = '',
    this.location = '',
    this.about = '',
    this.photoBytes,

    // Student fields
    this.school = '',
    this.educationSystem = '+2 (NEB)',
    this.classLevel = 'Grade 11',
    this.stream = 'Science',

    // Subjects and academic levels
    this.subjects = const [],
    this.levels = const [],

    // Teacher fields
    this.qualification = '',
    this.experienceYears = '',
    this.availability = '',
    // Levels a teacher teaches.
    this.levels = const [],
  });

  final AccountRole role;
  final String name;
  final String email;
  final String phone;
  final String location;
  final String about;
  final Uint8List? photoBytes;

  // Student fields
  final String school;
  final String educationSystem;
  final String classLevel;
  final String stream;

  // Academic fields
  final List<String> subjects;
  final List<String> levels;

  // Teacher fields
  final String qualification;
  final String experienceYears;
  final String availability;

  /// Levels a teacher teaches: Grade 10, Grade 11, Grade 12 or Bachelor.
  final List<String> levels;

  bool get isTeacher => role == AccountRole.teacher;

  /// First letter of the name, shown when there is no photo.
  String get initial =>
      name.trim().isEmpty ? '?' : name.trim()[0].toUpperCase();

  /// Summary shown under a student's name.
  String get studentSummary => '$educationSystem · $classLevel · $stream';

  UserProfile copyWith({
    String? name,
    String? email,
    String? phone,
    String? location,
    String? about,
    Uint8List? photoBytes,
    String? school,
    String? educationSystem,
    String? classLevel,
    String? stream,
    List<String>? subjects,
    List<String>? levels,
    String? qualification,
    String? experienceYears,
    String? availability,
    List<String>? levels,
  }) {
    return UserProfile(
      role: role,
      name: name ?? this.name,
      email: email ?? this.email,
      phone: phone ?? this.phone,
      location: location ?? this.location,
      about: about ?? this.about,
      photoBytes: photoBytes ?? this.photoBytes,
      school: school ?? this.school,
      educationSystem: educationSystem ?? this.educationSystem,
      classLevel: classLevel ?? this.classLevel,
      stream: stream ?? this.stream,
      subjects: subjects ?? this.subjects,
      levels: levels ?? this.levels,
      qualification: qualification ?? this.qualification,
      experienceYears: experienceYears ?? this.experienceYears,
      availability: availability ?? this.availability,
      levels: levels ?? this.levels,
    );
  }
}