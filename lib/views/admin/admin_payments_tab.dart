import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../services/admin_repository.dart';
import '../../theme/app_text_styles.dart';
import '../../utils/admin_logic.dart';
import '../../utils/payment_report.dart';
import '../widgets/empty_state.dart';
import '../widgets/section_card.dart';
import 'admin_widgets.dart';

/// Payments & reports: record money already received outside Mentora.
class AdminPaymentsTab extends StatelessWidget {
  const AdminPaymentsTab({super.key});

  /// Handled in MainActivity.kt.
  static const _downloads = MethodChannel('mentora/downloads');

  Future<void> _download(BuildContext context, List<AdminDoc> payments) async {
    final messenger = ScaffoldMessenger.of(context);
    final csv = PaymentReport.csv(payments);
    final name =
        'mentora_payments_${DateTime.now().millisecondsSinceEpoch}.csv';
    String message;
    try {
      await _downloads.invokeMethod<void>('saveCsv', {
        'name': name,
        'text': csv,
      });
      message = 'Saved $name to Downloads.';
    } catch (_) {
      // Web and very old phones: copy the text instead.
      await Clipboard.setData(ClipboardData(text: csv));
      message = 'Could not save a file here. CSV copied instead.';
    }
    messenger.showSnackBar(SnackBar(content: Text(message)));
  }

  @override
  Widget build(BuildContext context) {
    return AdminData(
      collections: const ['payments'],
      builder: (context, data) {
        final payments = data['payments']!;
        return AdminPage(
          children: [
            const AdminHeading(
              'Payments & reports',
              'Record payments already received outside Mentora. Select a '
                  'student\'s name to see their transaction report.',
            ),
            Align(
              alignment: Alignment.centerLeft,
              child: AdminButton.light(
                'Download CSV',
                onPressed: () => _download(context, payments),
              ),
            ),
            const SizedBox(height: 16),
            _total(
              'Total received',
              AdminLogic.rupees(PaymentReport.totalReceived(payments)),
            ),
            _total(
              'Received payments',
              '${PaymentReport.receivedCount(payments)}',
            ),
            _total('Booking records', '${payments.length}'),
            if (payments.isEmpty)
              const EmptyState(
                title: 'No booking records',
                message: 'Bookings will appear here.',
              ),
            for (final p in payments)
              _PaymentCard(key: ValueKey(p.id), payment: p, all: payments),
          ],
        );
      },
    );
  }

  Widget _total(String label, String value) => SectionCard(
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: AppText.body),
        Text(value, style: AppText.sectionTitle),
      ],
    ),
  );
}

class _PaymentCard extends StatefulWidget {
  const _PaymentCard({super.key, required this.payment, required this.all});

  final AdminDoc payment;
  final List<AdminDoc> all;

  @override
  State<_PaymentCard> createState() => _PaymentCardState();
}

class _PaymentCardState extends State<_PaymentCard> {
  final _reference = TextEditingController();
  String _method = 'Cash';

  @override
  void dispose() {
    _reference.dispose();
    super.dispose();
  }

  void _showReport() {
    final name = widget.payment.text('studentName');
    final mine = widget.all
        .where((p) => p.text('studentName') == name)
        .toList();
    showDialog<void>(
      context: context,
      builder: (dialog) => AlertDialog(
        title: Text(name),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              for (final p in mine)
                Text(
                  '${p.text('classTitle')}: '
                      '${AdminLogic.rupees(p.number('amount'))} '
                      '(${p.flag('received') ? 'received' : 'not received'})',
                ),
              const SizedBox(height: 12),
              Text(
                'Total received: '
                    '${AdminLogic.rupees(PaymentReport.totalReceived(mine))}',
                style: AppText.bodyDark,
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialog),
            child: const Text('Close'),
          ),
        ],
      ),
    );
  }

  void _record() {
    final reference = _reference.text.trim();
    if (reference.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Enter the receipt reference.')),
      );
      return;
    }
    adminAction(
      context,
          () => AdminRepository.instance.update('payments', widget.payment.id, {
        'received': true,
        'method': _method,
        'reference': reference,
      }),
    );
  }

  @override
  Widget build(BuildContext context) {
    final p = widget.payment;
    final received = p.flag('received');
    return SectionCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          InkWell(
            onTap: _showReport,
            child: Text(
              p.text('studentName'),
              style: AppText.bodyDark.copyWith(
                fontWeight: FontWeight.w700,
                decoration: TextDecoration.underline,
              ),
            ),
          ),
          const SizedBox(height: 8),
          Text(p.text('classTitle'), style: AppText.bodyDark),
          Text(p.text('teacherName'), style: AppText.body),
          const SizedBox(height: 8),
          Text(AdminLogic.rupees(p.number('amount')), style: AppText.cardTitle),
          Text(
            received
                ? 'Received · ${p.text('method')}'
                : p.text('note', 'Not received yet'),
            style: AppText.body,
          ),
          Text(
            'Booking: ${p.text('bookingStatus', 'Pending')}',
            style: AppText.body,
          ),
          if (p.text('reference').isNotEmpty)
            Text(
              '${received ? 'Reference' : 'Test reference'}: '
                  '${p.text('reference')}',
              style: AppText.body,
            ),
          if (!received)
          // Material lets the tile draw its tap effect on the white card.
            Material(
              type: MaterialType.transparency,
              child: ExpansionTile(
                tilePadding: EdgeInsets.zero,
                shape: const Border(),
                controlAffinity: ListTileControlAffinity.leading,
                title: Text('Record receipt', style: AppText.bodyDark),
                children: [
                  DropdownButtonFormField<String>(
                    initialValue: _method,
                    items: [
                      for (final m in [
                        'Cash',
                        'Bank transfer',
                        'Digital wallet',
                      ])
                        DropdownMenuItem(value: m, child: Text(m)),
                    ],
                    onChanged: (v) => _method = v ?? _method,
                  ),
                  const SizedBox(height: 8),
                  TextField(
                    controller: _reference,
                    decoration: const InputDecoration(
                      hintText: 'Receipt reference',
                    ),
                  ),
                  const SizedBox(height: 8),
                  AdminButton('Save receipt', onPressed: _record),
                ],
              ),
            ),
        ],
      ),
    );
  }
}