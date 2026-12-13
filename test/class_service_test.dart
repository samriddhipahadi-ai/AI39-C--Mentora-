import 'package:flutter_test/flutter_test.dart';
import 'package:mentora/models/teacher_class.dart';
import 'package:mentora/services/class_repository.dart';
import 'package:mentora/services/class_service.dart';

Matcher _failsWith(String message) => throwsA(
  isA<ClassException>().having((e) => e.message, 'message', message),
);

void main() {
  late InMemoryClassRepository repo;
  late ClassService service;

  final now = DateTime(2026, 12, 15, 9);

  Future<TeacherClass> make({
    String teacherId = 't1',
    String title = 'Grade 12 Physics',
    String classType = 'Group',
    int? maxStudents = 20,
    DateTime? startsAt,
  }) {
    return service.create(
      teacherId: teacherId,
      title: title,
      subject: 'Physics',
      classType: classType,
      price: 1200,
      durationMinutes: 60,
      maxStudents: maxStudents,
      startsAt: startsAt ?? DateTime(2026, 12, 20, 10),
    );
  }

  setUp(() {
    repo = InMemoryClassRepository();
    service = ClassService(repository: repo, clock: () => now);
  });

  test('saves a valid class as a draft and cleans the text', () async {
    final saved = await make(title: '  Grade 12 Physics  ');

    expect(saved.id, 'class-1');
    expect(saved.title, 'Grade 12 Physics');
    expect(saved.teacherId, 't1');
    expect(saved.status, TeacherClass.draft);
    expect(saved.maxStudents, 20);
    expect(repo.classes, hasLength(1));
  });

  test('a one-to-one class always has one student', () async {
    final saved = await make(classType: 'One-to-one', maxStudents: 20);
    expect(saved.maxStudents, 1);
  });

  test('needs a signed-in teacher', () async {
    await expectLater(make(teacherId: ''), _failsWith('Please sign in again.'));
    expect(repo.classes, isEmpty);
  });

  test('rejects a title that is too short', () async {
    await expectLater(
      make(title: 'ab'),
      _failsWith('Title must be at least 3 letters'),
    );
    expect(repo.classes, isEmpty);
  });

  test('rejects a start time in the past', () async {
    await expectLater(
      make(startsAt: DateTime(2026, 12, 10, 10)),
      _failsWith('The class cannot start in the past'),
    );
  });

  test('rejects the same title at the same time', () async {
    await make();
    await expectLater(
      make(title: 'grade 12 physics'),
      _failsWith('You already have a class with this title at this time.'),
    );
    expect(repo.classes, hasLength(1));
  });

  test('allows the same title at another time', () async {
    await make();
    await make(startsAt: DateTime(2026, 12, 21, 10));
    expect(repo.classes, hasLength(2));
  });

  test('another teacher can use the same title and time', () async {
    await make(teacherId: 't2');
    await make(teacherId: 't1');
    expect(repo.classes, hasLength(2));
  });
}