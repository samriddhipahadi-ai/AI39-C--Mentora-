import 'package:cloud_firestore/cloud_firestore.dart';

import '../models/class_session.dart';

/// The only place that reads and writes schedules (collection `schedules`).
abstract class ScheduleRepository {
  /// Tests replace this with [InMemoryScheduleRepository].
  static ScheduleRepository instance = FirestoreScheduleRepository();

  /// All sessions of one teacher, earliest first.
  Future<List<ClassSession>> fetchFor(String teacherId);

  /// Saves a new session and returns it with its new id.
  Future<ClassSession> add(ClassSession session);

  Future<void> update(ClassSession session);

  Future<void> delete(String id);
}

class FirestoreScheduleRepository implements ScheduleRepository {
  CollectionReference<Map<String, dynamic>> get _col =>
      FirebaseFirestore.instance.collection('schedules');

  @override
  Future<List<ClassSession>> fetchFor(String teacherId) async {
    final snapshot =
    await _col.where('teacherId', isEqualTo: teacherId).get();

    final list = <ClassSession>[];
    for (final doc in snapshot.docs) {
      final session = ClassSession.fromMap(doc.id, doc.data());
      if (session != null) list.add(session);
    }

    // Sorted here, so Firestore does not need an extra index.
    list.sort((a, b) => a.startAt.compareTo(b.startAt));
    return list;
  }

  @override
  Future<ClassSession> add(ClassSession session) async {
    final ref = await _col.add({
      ...session.toMap(),
      'createdAt': FieldValue.serverTimestamp(),
    });
    return session.copyWith(id: ref.id);
  }

  @override
  Future<void> update(ClassSession session) =>
      _col.doc(session.id).update(session.toMap());

  @override
  Future<void> delete(String id) => _col.doc(id).delete();
}

/// Fake version for tests and for building screens before Firebase works.
class InMemoryScheduleRepository implements ScheduleRepository {
  InMemoryScheduleRepository([List<ClassSession>? start])
      : sessions = [...?start];

  final List<ClassSession> sessions;
  int _next = 1;

  @override
  Future<List<ClassSession>> fetchFor(String teacherId) async {
    final list = sessions.where((s) => s.teacherId == teacherId).toList()
      ..sort((a, b) => a.startAt.compareTo(b.startAt));
    return list;
  }

  @override
  Future<ClassSession> add(ClassSession session) async {
    final saved = session.copyWith(id: 'session-${_next++}');
    sessions.add(saved);
    return saved;
  }

  @override
  Future<void> update(ClassSession session) async {
    final index = sessions.indexWhere((s) => s.id == session.id);
    if (index != -1) sessions[index] = session;
  }

  @override
  Future<void> delete(String id) async {
    sessions.removeWhere((s) => s.id == id);
  }
}
