import 'package:cloud_firestore/cloud_firestore.dart';

import '../models/payment_record.dart';

/// Reads the payments of ONE teacher (collection `payments`).
/// The app cannot write payments yet, they are added in a later sprint.
abstract class PaymentRepository {
  /// Tests replace this with [InMemoryPaymentRepository].
  static PaymentRepository instance = FirestorePaymentRepository();

  /// Newest payment first.
  Future<List<PaymentRecord>> fetchFor(String teacherId);
}

class FirestorePaymentRepository implements PaymentRepository {
  @override
  Future<List<PaymentRecord>> fetchFor(String teacherId) async {
    final snapshot = await FirebaseFirestore.instance
        .collection('payments')
        .where('teacherId', isEqualTo: teacherId)
        .get();

    final list = [
      for (final doc in snapshot.docs) PaymentRecord.fromMap(doc.id, doc.data()),
    ];

    // Sorted here, so Firestore does not need an extra index.
    final oldest = DateTime.fromMillisecondsSinceEpoch(0);
    list.sort((a, b) =>
        (b.createdAt ?? oldest).compareTo(a.createdAt ?? oldest));
    return list;
  }
}

/// Fake version for tests.
class InMemoryPaymentRepository implements PaymentRepository {
  InMemoryPaymentRepository(this.payments);

  final List<PaymentRecord> payments;

  @override
  Future<List<PaymentRecord>> fetchFor(String teacherId) async =>
      payments.where((p) => p.teacherId == teacherId).toList();
}