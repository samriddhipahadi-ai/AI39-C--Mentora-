import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';

/// One Firestore document: its id plus its fields.
class AdminDoc {
  const AdminDoc(this.id, this.data);

  final String id;
  final Map<String, dynamic> data;

  /// The field as text, or [or] when it is missing or empty.
  String text(String key, [String or = '']) {
    final value = data[key]?.toString().trim() ?? '';
    return value.isEmpty ? or : value;
  }

  int number(String key) => (data[key] as num?)?.toInt() ?? 0;

  bool flag(String key) => data[key] == true;
}

/// The only place the admin screens talk to the database.
abstract class AdminRepository {
  /// Tests replace this with [InMemoryAdminRepository].
  static AdminRepository instance = FirestoreAdminRepository();

  /// Live list of a collection. It updates by itself after every change.
  Stream<List<AdminDoc>> watch(String collection);

  Future<void> add(String collection, Map<String, dynamic> data);

  /// Changes only the given fields.
  Future<void> update(String collection, String id, Map<String, dynamic> data);

  Future<void> delete(String collection, String id);
}

class FirestoreAdminRepository implements AdminRepository {
  CollectionReference<Map<String, dynamic>> _col(String name) =>
      FirebaseFirestore.instance.collection(name);

  @override
  Stream<List<AdminDoc>> watch(String collection) =>
      _col(collection)
          .snapshots()
          .map((s) => [for (final d in s.docs) AdminDoc(d.id, d.data())]);

  @override
  Future<void> add(String collection, Map<String, dynamic> data) =>
      _col(collection).add(data);

  @override
  Future<void> update(
      String collection,
      String id,
      Map<String, dynamic> data,
      ) => _col(collection).doc(id).update(data);

  @override
  Future<void> delete(String collection, String id) =>
      _col(collection).doc(id).delete();
}

/// Fake database for tests and for trying the screens without Firebase.
class InMemoryAdminRepository implements AdminRepository {
  InMemoryAdminRepository([
    Map<String, Map<String, Map<String, dynamic>>>? start,
  ]) : _data = start ?? {};

  /// collection name -> document id -> fields
  final Map<String, Map<String, Map<String, dynamic>>> _data;
  final _changes = StreamController<String>.broadcast();
  int _nextId = 0;

  List<AdminDoc> docs(String collection) => [
    for (final e in (_data[collection] ?? {}).entries)
      AdminDoc(e.key, Map.of(e.value)),
  ];

  @override
  Stream<List<AdminDoc>> watch(String collection) => Stream.multi((listener) {
    listener.add(docs(collection));
    final sub = _changes.stream
        .where((changed) => changed == collection)
        .listen((_) => listener.add(docs(collection)));
    listener.onCancel = sub.cancel;
  });

  @override
  Future<void> add(String collection, Map<String, dynamic> data) async {
    (_data[collection] ??= {})['new${_nextId++}'] = Map.of(data);
    _changes.add(collection);
  }

  @override
  Future<void> update(
      String collection,
      String id,
      Map<String, dynamic> data,
      ) async {
    _data[collection]?[id]?.addAll(data);
    _changes.add(collection);
  }

  @override
  Future<void> delete(String collection, String id) async {
    _data[collection]?.remove(id);
    _changes.add(collection);
  }
}