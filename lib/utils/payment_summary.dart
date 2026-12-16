import '../models/payment_record.dart';

/// The totals shown above the payment list (story 4.5).
class PaymentSummary {
  const PaymentSummary({
    required this.paidTotal,
    required this.pendingTotal,
    required this.paidCount,
    required this.pendingCount,
    required this.failedCount,
  });

  /// Total Rs. already paid.
  final int paidTotal;

  /// Total Rs. still waiting to be paid.
  final int pendingTotal;
  final int paidCount;
  final int pendingCount;
  final int failedCount;

  /// Failed payments are counted but their money is not added to any total.
  factory PaymentSummary.from(List<PaymentRecord> payments) {
    var paidTotal = 0;
    var pendingTotal = 0;
    var paidCount = 0;
    var pendingCount = 0;
    var failedCount = 0;

    for (final p in payments) {
      if (p.isPaid) {
        paidTotal += p.amount;
        paidCount++;
      } else if (p.isPending) {
        pendingTotal += p.amount;
        pendingCount++;
      } else {
        failedCount++;
      }
    }

    return PaymentSummary(
      paidTotal: paidTotal,
      pendingTotal: pendingTotal,
      paidCount: paidCount,
      pendingCount: pendingCount,
      failedCount: failedCount,
    );
  }

  /// For the filter chips. Pass null to keep every payment.
  static List<PaymentRecord> filter(
      List<PaymentRecord> payments,
      String? status,
      ) {
    if (status == null) return payments;
    return payments.where((p) => p.status == status).toList();
  }
}