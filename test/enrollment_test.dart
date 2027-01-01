import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mentora/models/enrollment.dart';

void main() {
  test('the id joins the class and the student', () {
    expect(Enrollment.idFor('class1', 'student1'), 'class1_student1');
  });

  test('an unknown status becomes pending', () {
    final e = Enrollment.fromMap('id', {'status': 'something'});
    expect(e.status, Enrollment.pending);
    expect(e.isPending, isTrue);
  });

  test('a missing status becomes pending', () {
    expect(Enrollment.fromMap('id', {}).status, Enrollment.pending);
  });

  test('the status is read in lower case', () {
    final e = Enrollment.fromMap('id', {'status': 'APPROVED'});
    expect(e.isApproved, isTrue);
  });

  test('rejected and removed are kept', () {
    expect(Enrollment.fromMap('id', {'status': 'rejected'}).isRejected, isTrue);
    expect(Enrollment.fromMap('id', {'status': 'removed'}).status,
        Enrollment.removed);
  });

  test('missing fields become empty text', () {
    final e = Enrollment.fromMap('id', {});
    expect(e.studentName, '');
    expect(e.classTitle, '');
    expect(e.reason, '');
    expect(e.requestedAt, isNull);
  });

  test('the request time is read from a Timestamp', () {
    final e = Enrollment.fromMap('id', {
      'requestedAt': Timestamp.fromDate(DateTime(2026, 12, 1)),
    });
    expect(e.requestedAt, DateTime(2026, 12, 1));
  });
}