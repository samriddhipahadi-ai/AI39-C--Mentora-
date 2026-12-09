import 'package:cloud_firestore/cloud_firestore.dart';

import '../models/teacher_class.dart';

/// The only place that reads and writes classes
/// (collection `classes`).
/// Screens call `ClassRepository.instance...`
/// and never touch Firebase.
abstract class ClassRepository {
  /// Tests replace this with [InMemoryClassRepository].
  static ClassRepository instance =
  FirestoreClassRepository();

  /// Saves a new class and returns it with its new id.
  Future<TeacherClass> create(TeacherClass item);

  /// All classes of one teacher, newest first.
  Future<List<TeacherClass>> fetchFor(String teacherId);

  /// Story 4.3: save changes to a class.
  Future<void> update(TeacherClass item);

  /// Story 4.3: delete a class.
  Future<void> delete(String id);
}

class FirestoreClassRepository implements ClassRepository {
  CollectionReference<Map<String, dynamic>> get _col =>
      FirebaseFirestore.instance.collection('classes');

  @override
  Future<TeacherClass> create(TeacherClass item) async {
    final ref = await _col.add({
      ...item.toMap(),
      'createdAt': FieldValue.serverTimestamp(),
    });

    return item.copyWith(id: ref.id);
  }

  @override
  Future<List<TeacherClass>> fetchFor(
      String teacherId,
      ) async {
    final snapshot = await _col
        .where('teacherId', isEqualTo: teacherId)
        .get();

    final list = [
      for (final doc in snapshot.docs)
        TeacherClass.fromMap(doc.id, doc.data()),
    ];

    // Sorted here, so Firestore does not need an extra index.
    final oldest =
    DateTime.fromMillisecondsSinceEpoch(0);

    list.sort(
          (a, b) => (b.createdAt ?? oldest)
          .compareTo(a.createdAt ?? oldest),
    );

    return list;
  }

  @override
  Future<void> update(TeacherClass item) =>
      _col.doc(item.id).update(item.toMap());

  @override
  Future<void> delete(String id) =>
      _col.doc(id).delete();
}

/// Fake version for tests and for building screens
/// before Firebase works.
class InMemoryClassRepository
    implements ClassRepository {
  InMemoryClassRepository([
    List<TeacherClass>? start,
  ]) : classes = [...?start];

  final List<TeacherClass> classes;

  int _next = 1;

  @override
  Future<TeacherClass> create(
      TeacherClass item,
      ) async {
    final saved = item.copyWith(
      id: 'class-${_next++}',
    );

    classes.add(saved);

    return saved;
  }

  @override
  Future<List<TeacherClass>> fetchFor(
      String teacherId,
      ) async {
    return classes
        .where((c) => c.teacherId == teacherId)
        .toList();
  }

  @override
  Future<void> update(
      TeacherClass item,
      ) async {
    final index =
    classes.indexWhere((c) => c.id == item.id);

    if (index != -1) {
      classes[index] = item;
    }
  }

  @override
  Future<void> delete(String id) async {
    classes.removeWhere((c) => c.id == id);
  }
}