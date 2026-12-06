import 'package:flutter_test/flutter_test.dart';
import 'package:mentora/models/account_role.dart';
import 'package:mentora/models/teacher.dart';
import 'package:mentora/models/user_profile.dart';
import 'package:mentora/utils/teacher_publisher.dart';
import 'package:mentora/utils/user_profile_mapper.dart';

void main() {
  const profile = UserProfile(
    role: AccountRole.teacher,
    name: 'Diya Shah',
    email: 'diya@mentora.com',
    qualification: 'MSc Mathematics',
    experienceYears: '5',
    availability: 'Weekends',
    about: 'Clear step-by-step lessons.',
    subjects: ['Mathematics', 'Physics'],
    levels: ['Grade 11', 'Grade 12'],
  );

  test('the published map has the fields Discover needs', () {
    final map = TeacherPublisher.toMap(profile);
    expect(map['name'], 'Diya Shah');
    expect(map['experienceYears'], 5);
    expect(map['levels'], ['Grade 11', 'Grade 12']);
  });

  test('it can be read back as a Teacher', () {
    final teacher = Teacher.fromMap('uid1', TeacherPublisher.toMap(profile));
    expect(teacher.name, 'Diya Shah');
    expect(teacher.subjects, ['Mathematics', 'Physics']);
    expect(teacher.levels, contains('Grade 12'));
    expect(teacher.experienceYears, 5);
  });

  test('experience that is not a number becomes 0', () {
    final odd = profile.copyWith(experienceYears: 'five');
    expect(TeacherPublisher.toMap(odd)['experienceYears'], 0);
  });

  test('the published map never sets a rating', () {
    final map = TeacherPublisher.toMap(profile);
    expect(map.containsKey('rating'), isFalse);
    expect(map.containsKey('reviews'), isFalse);
  });

  test('a teacher keeps the levels they teach when saved and loaded', () {
    final copy = UserProfileMapper.fromMap(UserProfileMapper.toMap(profile));
    expect(copy.levels, ['Grade 11', 'Grade 12']);
  });
}