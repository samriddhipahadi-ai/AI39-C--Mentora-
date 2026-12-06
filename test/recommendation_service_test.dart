
import 'package:flutter_test/flutter_test.dart';

import 'package:mentora/models/account_role.dart';
import 'package:mentora/models/teacher.dart';
import 'package:mentora/models/user_profile.dart';
import 'package:mentora/services/recommendation_service.dart';

void main() {
  const student = UserProfile(
    role: AccountRole.student,
    name: 'priya',
    email: 'priya@example.com',
    classLevel: 'Grade 12',
    subjects: ['Mathematics', 'Physics'],
  );

  Teacher makeTeacher({
    required String name,
    List<String> subjects = const [],
    List<String> levels = const [],
    double rating = 0,
  }) {
    return Teacher(
      id: name,
      name: name,
      qualification: 'Teacher',
      subjects: subjects,
      levels: levels,
      rating: rating,
    );
  }

  test('scores matching subjects and academic level', () {
    final teacher = makeTeacher(
      name: 'Sita',
      subjects: ['Mathematics', 'Physics'],
      levels: ['Grade 12'],
    );

    expect(RecommendationService.score(student, teacher), 7);
  });

  test('gives points for matching subjects only', () {
    final teacher = makeTeacher(
      name: 'Ram',
      subjects: ['Mathematics'],
    );

    expect(RecommendationService.score(student, teacher), 2);
  });

  test('does not recommend teachers with zero points', () {
    final teacher = makeTeacher(
      name: 'Hari',
      subjects: ['English'],
      levels: ['Grade 10'],
    );

    expect(RecommendationService.recommend(student, [teacher]), isEmpty);
  });

  test('sorts by score, rating, then name', () {
    final teachers = [
      makeTeacher(
        name: 'Bina',
        subjects: ['Mathematics'],
        rating: 4.5,
      ),
      makeTeacher(
        name: 'Asha',
        subjects: ['Mathematics'],
        rating: 4.5,
      ),
      makeTeacher(
        name: 'Sita',
        subjects: ['Mathematics', 'Physics'],
        levels: ['Grade 12'],
        rating: 3.0,
      ),
      makeTeacher(
        name: 'Mina',
        subjects: ['Mathematics'],
        rating: 4.9,
      ),
    ];

    final result = RecommendationService.recommend(student, teachers);

    expect(
      result.map((teacher) => teacher.name).toList(),
      ['Sita', 'Mina', 'Asha', 'Bina'],
    );
  });

  test('returns at most five teachers', () {
    final teachers = List.generate(
      7,
          (index) => makeTeacher(
        name: 'Teacher $index',
        subjects: ['Mathematics'],
      ),
    );

    final result = RecommendationService.recommend(student, teachers);

    expect(result.length, 5);
  });

  test('maps A2 Level to Grade 12 for recommendation scoring', () {
    const a2Student = UserProfile(
      role: AccountRole.student,
      name: 'Student',
      email: 'student@example.com',
      classLevel: 'A2 Level',
    );

    final teacher = makeTeacher(
      name: 'Sita',
      levels: ['Grade 12'],
    );

    expect(RecommendationService.score(a2Student, teacher), 3);
  });
}
