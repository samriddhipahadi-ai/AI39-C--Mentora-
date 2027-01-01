import '../services/admin_repository.dart';

/// Totals and CSV export for the Payments screen.
class PaymentReport {
  static int receivedCount(List<AdminDoc> payments) =>
      payments.where((p) => p.flag('received')).length;

  static int totalReceived(List<AdminDoc> payments) => payments
      .where((p) => p.flag('received'))
      .fold(0, (sum, p) => sum + p.number('amount'));

  static String csv(List<AdminDoc> payments) {
    // Quote every cell. A leading = + - @ would run as a formula in Excel.
    String cell(String value) {
      final safe = value.startsWith(RegExp(r'[=+\-@]')) ? "'$value" : value;
      return '"${safe.replaceAll('"', '""')}"';
    }

    final rows = [
      [
        'Student',
        'Class',
        'Teacher',
        'Amount',
        'Received',
        'Method',
        'Reference',
      ],
      for (final p in payments)
        [
          p.text('studentName'),
          p.text('classTitle'),
          p.text('teacherName'),
          '${p.number('amount')}',
          p.flag('received') ? 'Yes' : 'No',
          p.text('method'),
          p.text('reference'),
        ],
    ];
    return rows.map((row) => row.map(cell).join(',')).join('\n');
  }
}