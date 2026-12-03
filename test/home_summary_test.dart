import 'package:flutter_test/flutter_test.dart';
import 'package:mentora/models/account_role.dart';
import 'package:mentora/models/teacher.dart';
import 'package:mentora/models/user_profile.dart';
import 'package:mentora/utils/home_summary.dart';

Teacher _teacher(String name, double rating) {
  return Teacher(
    id: name,
    name: name,
    qualification: 'x',
    rating: rating,
  );
}

void main() {
  const student = UserProfile(
    role: AccountRole.student,
    name: 'Asha Rai',
    email: 'asha@mentora.com',
    classLevel: 'A2 Level',
    subjects: ['Physics', 'Mathematics'],
  );

  test('counts subjects and teachers', () {
    final summary = HomeSummary.from(
      student,
      [
        _teacher('A', 4),
        _teacher('B', 5),
      ],
    );

    expect(summary.subjectCount, 2);
    expect(summary.teacherCount, 2);
  });

  test('A2 Level is shown as Grade 12', () {
    expect(HomeSummary.from(student, []).level, 'Grade 12');
  });

  test('topRated returns the best three, highest first', () {
    final teachers = [
      _teacher('Low', 3.0),
      _teacher('Mid', 4.2),
      _teacher('High', 4.9),
      _teacher('Good', 4.5),
    ];

    final top = HomeSummary.topRated(teachers);

    expect(
      top.map((teacher) => teacher.name),
      ['High', 'Good', 'Mid'],
    );
  });

  test('topRated works with an empty list', () {
    expect(HomeSummary.topRated([]), isEmpty);
  });
}
