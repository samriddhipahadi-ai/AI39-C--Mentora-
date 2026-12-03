import 'package:flutter_test/flutter_test.dart';
import 'package:mentora/models/teacher.dart';
import 'package:mentora/utils/teacher_sort.dart';

void main() {
  const amy = Teacher(id: '1', name: 'Amy', qualification: 'x', rating: 4.1);
  const zed = Teacher(id: '2', name: 'Zed', qualification: 'x', rating: 4.9);
  const bob = Teacher(id: '3', name: 'Bob', qualification: 'x', rating: 4.9);

  test('top rated puts the highest rating first, ties by name', () {
    final sorted = TeacherSorter.apply([amy, zed, bob], TeacherSort.topRated);
    expect(sorted.map((t) => t.name), ['Bob', 'Zed', 'Amy']);
  });

  test('name A-Z sorts alphabetically', () {
    final sorted = TeacherSorter.apply([zed, amy, bob], TeacherSort.nameAZ);
    expect(sorted.map((t) => t.name), ['Amy', 'Bob', 'Zed']);
  });

  test('the original list is not changed', () {
    final original = [zed, amy];
    TeacherSorter.apply(original, TeacherSort.nameAZ);
    expect(original.first.name, 'Zed');
  });
}