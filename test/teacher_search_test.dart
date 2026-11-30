import 'package:flutter_test/flutter_test.dart';
import 'package:mentora/models/academic_levels.dart';
import 'package:mentora/models/teacher.dart';
import 'package:mentora/utils/teacher_search.dart';

void main() {
  const chem = Teacher(
    id: '1',
    name: 'Tanka Prasad',
    qualification: 'M.Sc.Ed. in Chemistry',
    subjects: ['Chemistry'],
    levels: ['Grade 11', 'Grade 12'],
  );
  const maths = Teacher(
    id: '2',
    name: 'Sita Sharma',
    qualification: 'M.Sc. Mathematics',
    subjects: ['Mathematics'],
    levels: ['Grade 10', 'Bachelor'],
  );
  const all = [chem, maths];

  test('no filters returns everyone', () {
    expect(TeacherSearch.apply(all).length, 2);
  });

  test('search by name ignores capital letters', () {
    expect(TeacherSearch.apply(all, query: 'tanka'), [chem]);
  });

  test('filter by subject', () {
    expect(TeacherSearch.apply(all, subject: 'Mathematics'), [maths]);
  });

  test('filter by level', () {
    expect(TeacherSearch.apply(all, level: 'Grade 12'), [chem]);
    expect(TeacherSearch.apply(all, level: 'Bachelor'), [maths]);
  });

  test('subject and level together', () {
    expect(TeacherSearch.apply(all, subject: 'Chemistry', level: 'Grade 10'),
        isEmpty);
  });

  test('A2 Level counts as Grade 12', () {
    expect(AcademicLevels.fromClassLevel('A2 Level'), 'Grade 12');
    expect(AcademicLevels.fromClassLevel('Grade 11'), 'Grade 11');
  });
}