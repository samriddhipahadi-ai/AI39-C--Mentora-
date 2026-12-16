import '../models/payment_record.dart';
import '../utils/payment_summary.dart';
import 'payment_repository.dart';

/// The payments of one teacher together with their totals.
class PaymentOverview {
  const PaymentOverview({required this.payments, required this.summary});

  final List<PaymentRecord> payments;
  final PaymentSummary summary;
}
class PaymentService {
  PaymentService({PaymentRepository? repository})
      : _repository = repository ?? PaymentRepository.instance;

  final PaymentRepository _repository;

  Future<PaymentOverview> load(String teacherId) async {
    final payments = await _repository.fetchFor(teacherId);
    return PaymentOverview(
      payments: payments,
      summary: PaymentSummary.from(payments),
    );
  }
}