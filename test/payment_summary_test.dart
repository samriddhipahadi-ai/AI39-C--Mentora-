import 'package:flutter_test/flutter_test.dart';
import 'package:mentora/models/payment_record.dart';
import 'package:mentora/services/payment_repository.dart';
import 'package:mentora/services/payment_service.dart';
import 'package:mentora/utils/payment_summary.dart';

PaymentRecord _payment(
    String id,
    int amount,
    String status, {
      String teacherId = 't1',
    }) {
  return PaymentRecord(
    id: id,
    teacherId: teacherId,
    classId: 'c1',
    classTitle: 'Physics',
    studentName: 'Student $id',
    amount: amount,
    status: status,
  );
}

void main() {
  final payments = [
    _payment('1', 1200, PaymentRecord.paid),
    _payment('2', 300, PaymentRecord.paid),
    _payment('3', 800, PaymentRecord.pending),
    _payment('4', 500, PaymentRecord.failed),
  ];

  group('PaymentRecord', () {
    test('has a readable status label', () {
      expect(_payment('a', 1, PaymentRecord.paid).statusLabel, 'Paid');
      expect(_payment('b', 1, PaymentRecord.pending).statusLabel, 'Pending');
      expect(_payment('c', 1, PaymentRecord.failed).statusLabel, 'Failed');
    });
  });

  group('PaymentSummary.from', () {
    test('adds up paid and pending money', () {
      final summary = PaymentSummary.from(payments);
      expect(summary.paidTotal, 1500);
      expect(summary.paidCount, 2);
      expect(summary.pendingTotal, 800);
      expect(summary.pendingCount, 1);
    });

    test('counts failed payments but does not add their money', () {
      final summary = PaymentSummary.from(payments);
      expect(summary.failedCount, 1);
      expect(summary.paidTotal + summary.pendingTotal, 2300);
    });

    test('everything is zero when there are no payments', () {
      final summary = PaymentSummary.from([]);
      expect(summary.paidTotal, 0);
      expect(summary.pendingTotal, 0);
      expect(summary.paidCount, 0);
      expect(summary.pendingCount, 0);
      expect(summary.failedCount, 0);
    });
  });

  group('PaymentSummary.filter', () {
    test('null keeps every payment', () {
      expect(PaymentSummary.filter(payments, null), hasLength(4));
    });

    test('keeps only the chosen status', () {
      expect(PaymentSummary.filter(payments, PaymentRecord.paid), hasLength(2));
      expect(PaymentSummary.filter(payments, PaymentRecord.pending),
          hasLength(1));
      expect(PaymentSummary.filter(payments, PaymentRecord.failed),
          hasLength(1));
    });
  });

  group('PaymentService', () {
    test('loads only the payments of the given teacher', () async {
      final service = PaymentService(
        repository: InMemoryPaymentRepository([
          _payment('1', 1000, PaymentRecord.paid),
          _payment('2', 700, PaymentRecord.paid, teacherId: 't2'),
        ]),
      );

      final overview = await service.load('t1');
      expect(overview.payments, hasLength(1));
      expect(overview.summary.paidTotal, 1000);
    });
  });
}