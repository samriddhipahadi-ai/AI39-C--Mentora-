import 'package:flutter_test/flutter_test.dart';
import 'package:mentora/services/admin_repository.dart';
import 'package:mentora/utils/payment_report.dart';

void main() {
  const payments = [
    AdminDoc('1', {'studentName': 'Sam', 'amount': 1500, 'received': true}),
    AdminDoc('2', {'studentName': '=HACK()', 'amount': 900, 'received': false}),
  ];

  test('only received payments are counted', () {
    expect(PaymentReport.receivedCount(payments), 1);
    expect(PaymentReport.totalReceived(payments), 1500);
  });

  test('CSV has a header, one row each and no live formulas', () {
    final lines = PaymentReport.csv(payments).split('\n');
    expect(lines.length, 3);
    expect(lines[0], startsWith('"Student","Class"'));
    expect(lines[2], startsWith('"\'=HACK()"'));
  });
}