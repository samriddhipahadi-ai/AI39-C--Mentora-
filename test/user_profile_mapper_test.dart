import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:mentora/models/account_role.dart';
import 'package:mentora/models/user_profile.dart';
import 'package:mentora/utils/user_profile_mapper.dart';

void main() {
  test('a student profile survives toMap and fromMap', () {
    const original = UserProfile(
      role: AccountRole.student,
      name: 'Asha Rai',
      email: 'asha@mentora.com',
      phone: '9812345678',
      classLevel: 'A2 Level',
      educationSystem: 'A Levels',
      subjects: ['Physics', 'Mathematics'],
    );

    final copy = UserProfileMapper.fromMap(UserProfileMapper.toMap(original));

    expect(copy.role, AccountRole.student);
    expect(copy.name, 'Asha Rai');
    expect(copy.classLevel, 'A2 Level');
    expect(copy.subjects, ['Physics', 'Mathematics']);
  });

  test('a teacher profile keeps its teacher fields', () {
    const original = UserProfile(
      role: AccountRole.teacher,
      name: 'Diya',
      email: 'diya@mentora.com',
      qualification: 'MSc Mathematics',
      experienceYears: '5',
    );

    final copy = UserProfileMapper.fromMap(UserProfileMapper.toMap(original));

    expect(copy.isTeacher, isTrue);
    expect(copy.qualification, 'MSc Mathematics');
    expect(copy.experienceYears, '5');
  });

  test('a small photo is saved and restored', () {
    final profile = UserProfile(
      role: AccountRole.student,
      name: 'A',
      email: 'a@b.com',
      photoBytes: Uint8List.fromList([1, 2, 3]),
    );

    final copy = UserProfileMapper.fromMap(UserProfileMapper.toMap(profile));

    expect(copy.photoBytes, [1, 2, 3]);
  });

  test('a photo that is too big is left out', () {
    final profile = UserProfile(
      role: AccountRole.student,
      name: 'A',
      email: 'a@b.com',
      photoBytes: Uint8List(UserProfileMapper.maxPhotoBytes + 1),
    );

    expect(UserProfileMapper.toMap(profile).containsKey('photoBase64'), isFalse);
  });
}