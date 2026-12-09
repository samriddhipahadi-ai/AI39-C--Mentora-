import 'package:flutter_test/flutter_test.dart';
import 'package:mentora/models/account_role.dart';
import 'package:mentora/models/teacher.dart';
import 'package:mentora/models/user_profile.dart';
import 'package:mentora/services/recommendation_service.dart';

const _student = UserProfile(
  role: AccountRole.student,
  name: 'Asha Rai',
  email: 'asha@mentora.com',
  classLevel: 'A2 Level',
  subjects: ['Physics', 'Mathematics'],
);

const _physics12 = Teacher(
  id: 'a',
  name: 'A Physics',
  qualification: 'x',
  subjects: ['Physics'],
  levels: ['Grade 12'],
  rating: 4.5,
);
const _maths12 = Teacher(
  id: 'c',
  name: 'C Maths',
  qualification: 'x',
  subjects: ['Mathematics'],
  levels: ['Grade 12'],
  rating: 4.0,
);
const _both10 = Teacher(
  id: 'b',
  name: 'B Both',
  qualification: 'x',
  subjects: ['Physics', 'Mathematics'],
  levels: ['Grade 10'],
  rating: 5.0,
);
const _chemistry10 = Teacher(
  id: 'd',
  name: 'D Chemistry',
  qualification: 'x',
  subjects: ['Chemistry'],
  levels: ['Grade 10'],
);

void main() {
  test('a subject gives 2 points and the right level gives 3', () {
    expect(RecommendationService.score(_student, _physics12), 5);
    expect(RecommendationService.score(_student, _both10), 4);
    expect(RecommendationService.score(_student, _chemistry10), 0);
  });

  test('teachers are ordered by points, then rating', () {
    final result = RecommendationService.recommend(
        _student, [_chemistry10, _both10, _maths12, _physics12]);
    expect(result.map((t) => t.name), ['A Physics', 'C Maths', 'B Both']);
  });

  test('a teacher with no match is not returned', () {
    final result =
    RecommendationService.recommend(_student, [_chemistry10, _physics12]);
    expect(result.map((t) => t.name), ['A Physics']);
  });

  test('a level match alone is enough', () {
    const levelOnly = Teacher(
      id: 'e',
      name: 'E Level',
      qualification: 'x',
      subjects: ['Chemistry'],
      levels: ['Grade 12'],
    );
    expect(RecommendationService.recommend(_student, [levelOnly]), [levelOnly]);
  });

  test('at most 5 teachers are returned', () {
    final many = [
      for (var i = 0; i < 8; i++)
        Teacher(
          id: '$i',
          name: 'T$i',
          qualification: 'x',
          subjects: const ['Physics'],
        ),
    ];
    expect(RecommendationService.recommend(_student, many).length, 5);
  });

  test('an empty list gives an empty result', () {
    expect(RecommendationService.recommend(_student, []), isEmpty);
  });
}