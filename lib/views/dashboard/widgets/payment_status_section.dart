import 'package:flutter/material.dart';

import '../../../models/payment_record.dart';
import '../../../services/payment_service.dart';
import '../../../theme/app_colors.dart';
import '../../../theme/app_text_styles.dart';
import '../../../utils/date_helpers.dart';
import '../../../utils/payment_summary.dart';
import '../../widgets/empty_state.dart';
import '../../widgets/section_card.dart';

const _filters = <(String, String?)>[
  ('All', null),
  ('Paid', PaymentRecord.paid),
  ('Pending', PaymentRecord.pending),
  ('Failed', PaymentRecord.failed),
];

class PaymentStatusSection extends StatelessWidget {
  const PaymentStatusSection({
    super.key,
    required this.overview,
    required this.failed,
    required this.filter,
    required this.onFilter,
  });

  final PaymentOverview? overview;
  final bool failed;
  final String? filter;
  final ValueChanged<String?> onFilter;

  @override
  Widget build(BuildContext context) {
    final data = overview;
    final Widget body;

    if (failed) {
      body = const EmptyState(
        title: 'Could not load payments',
        message: 'Check your internet connection and pull down to try again.',
      );
    } else if (data == null || data.payments.isEmpty) {
      body = const EmptyState(
        title: 'No payments yet',
        message: 'Payments from your students will appear here.',
      );
    } else {
      final summary = data.summary;
      final shown = PaymentSummary.filter(data.payments, filter);

      body = Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: _TotalBox(
                  label: 'Paid',
                  amount: summary.paidTotal,
                  count: summary.paidCount,
                  color: AppColors.success,
                  background: AppColors.successTint,
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: _TotalBox(
                  label: 'Pending',
                  amount: summary.pendingTotal,
                  count: summary.pendingCount,
                  color: AppColors.accent,
                  background: AppColors.tint,
                ),
              ),
            ],
          ),
          if (summary.failedCount > 0)
            Padding(
              padding: const EdgeInsets.only(top: 8),
              child: Text('Failed payments: ${summary.failedCount}',
                  style: AppText.small),
            ),
          const SizedBox(height: 12),
          Wrap(
            spacing: 8,
            children: [
              for (final (label, value) in _filters)
                ChoiceChip(
                  label: Text(label),
                  selected: filter == value,
                  onSelected: (_) => onFilter(value),
                ),
            ],
          ),
          const SizedBox(height: 12),
          if (shown.isEmpty)
            const EmptyState(
              title: 'Nothing here',
              message: 'No payments with this status.',
            )
          else
            for (final p in shown) _PaymentRow(payment: p),
        ],
      );
    }

    return SectionCard(
      eyebrow: 'Payments',
      title: 'Payment status',
      child: body,
    );
  }
}

class _TotalBox extends StatelessWidget {
  const _TotalBox({
    required this.label,
    required this.amount,
    required this.count,
    required this.color,
    required this.background,
  });

  final String label;
  final int amount;
  final int count;
  final Color color;
  final Color background;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: background,
        borderRadius: BorderRadius.circular(14),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label, style: AppText.small),
          const SizedBox(height: 4),
          Text('Rs. $amount',
              style: AppText.cardTitle.copyWith(color: color)),
          Text('$count ${count == 1 ? 'payment' : 'payments'}',
              style: AppText.small),
        ],
      ),
    );
  }
}

class _PaymentRow extends StatelessWidget {
  const _PaymentRow({required this.payment});

  final PaymentRecord payment;

  Color get _color {
    if (payment.isPaid) return AppColors.success;
    if (payment.isFailed) return const Color(0xFFC0392B);
    return AppColors.accent;
  }

  Color get _background {
    if (payment.isPaid) return AppColors.successTint;
    if (payment.isFailed) return const Color(0xFFFDECEA);
    return AppColors.tint;
  }

  @override
  Widget build(BuildContext context) {
    final details = [
      payment.classTitle,
      if (payment.method.isNotEmpty) payment.method,
      if (payment.createdAt != null) DateHelpers.longDate(payment.createdAt!),
    ].join(' · ');

    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.border),
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(payment.studentName,
                    style: AppText.cardTitle.copyWith(fontSize: 14)),
                const SizedBox(height: 2),
                Text(details, style: AppText.small),
              ],
            ),
          ),
          const SizedBox(width: 8),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text('Rs. ${payment.amount}',
                  style: AppText.cardTitle.copyWith(fontSize: 14)),
              const SizedBox(height: 4),
              Container(
                padding:
                const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
                decoration: BoxDecoration(
                  color: _background,
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(
                  payment.statusLabel,
                  style: AppText.chip.copyWith(color: _color),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}