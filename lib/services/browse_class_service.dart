import 'package:cloud_firestore/cloud_firestore.dart';

import 'class_fields.dart';

/// A class a student can ask to join.
class BrowseClass {
  const BrowseClass({
    required this.id,
    required this.title,
    required this.subject,
    required this.teacherId,
    required this.teacherName,
    required this.price,
    required this.mode,
    this.startsAt,
  });

  final String id;
  final String title;
  final String subject;
  final String teacherId;
  final String teacherName;
  final String price;
  final String mode;
  final DateTime? startsAt;
}

String _first(Map<String, dynamic> map, List<String> keys) {
  for (final key in keys) {
    final value = map[key];
    if (value != null && value.toString().trim().isNotEmpty) {
      return value.toString().trim();
    }
  }
  return '';
}

/// Students only see classes the admin has approved (story 5.4).
class BrowseClassService {
  BrowseClassService({FirebaseFirestore? firestore}) : _firestore = firestore;

  final FirebaseFirestore? _firestore;

  Stream<List<BrowseClass>> watchApproved() {
    final ref = (_firestore ?? FirebaseFirestore.instance).collection('classes');
    return ref
        .where(ClassFields.status, isEqualTo: 'approved')
        .snapshots()
        .map((snapshot) => [
      for (final doc in snapshot.docs) _fromDoc(doc.id, doc.data()),
    ]);
  }

  BrowseClass _fromDoc(String id, Map<String, dynamic> map) {
    final at = map['startsAt'];
    return BrowseClass(
      id: id,
      title: _first(map, ['title', 'name']),
      subject: _first(map, ['subject']),
      teacherId: _first(map, [ClassFields.teacherId, 'teacherUid', 'uid']),
      teacherName: _first(map, ['teacherName']),
      price: _first(map, ['price']),
      mode: _first(map, ['mode']),
      startsAt: at is Timestamp ? at.toDate() : null,
    );
  }
}