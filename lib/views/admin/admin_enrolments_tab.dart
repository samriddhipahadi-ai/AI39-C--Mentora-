import 'package:flutter/material.dart';

import '../../services/admin_repository.dart';
import '../../theme/app_text_styles.dart';
import '../../utils/admin_logic.dart';
import '../widgets/empty_state.dart';
import '../widgets/section_card.dart';
import 'admin_user_list.dart';
import 'admin_widgets.dart';

/// Enrolments tab: student requests and the user list.
class AdminEnrolmentsTab extends StatelessWidget {
  const AdminEnrolmentsTab({super.key});

  @override
  Widget build(BuildContext context) {
    return const AdminSubTabs(
      labels: ['Requests', 'User List'],
      pages: [_Requests(), AdminUserList()],
    );
  }
}

class _Requests extends StatelessWidget {
  const _Requests();

  Future<void> _change(
      BuildContext context,
      AdminDoc e,
      Map<String, dynamic> data,
      ) => adminAction(
    context,
        () => AdminRepository.instance.update('enrolments', e.id, data),
  );

  @override
  Widget build(BuildContext context) {
    return AdminData(
      collections: const ['enrolments'],
      builder: (context, data) {
        final requests = AdminLogic.pendingEnrolments(data['enrolments']!);
        return AdminPage(
          children: [
            const AdminHeading(
              'Enrolment requests',
              'Verify payment for paid classes before forwarding a request '
                  'to the teacher for a final decision.',
            ),
            Align(
              alignment: Alignment.centerLeft,
              child: StatusChip('${requests.length} awaiting review'),
            ),
            const SizedBox(height: 16),
            if (requests.isEmpty)
              const EmptyState(
                title: 'No enrolment requests',
                message: 'New student requests will appear here before they reach teachers.',
              ),
            for (final e in requests) _card(context, e),
          ],
        );
      },
    );
  }

  Widget _card(BuildContext context, AdminDoc e) {
    final price = e.number('price');
    final needsPayment = price > 0 && !e.flag('paymentVerified');
    return SectionCard(
      title: e.text('studentName'),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(e.text('classTitle'), style: AppText.bodyDark),
          Text(
            '${price == 0 ? 'Free class' : AdminLogic.rupees(price)}'
                '${price > 0 && !needsPayment ? ' · payment verified' : ''}',
            style: AppText.body,
          ),
          const SizedBox(height: 12),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              if (needsPayment)
                AdminButton(
                  'Verify payment',
                  onPressed: () =>
                      _change(context, e, {'paymentVerified': true}),
                )
              else
                AdminButton(
                  'Forward to teacher',
                  onPressed: () => _change(context, e, {'status': 'forwarded'}),
                ),
              AdminButton.light(
                'Reject',
                onPressed: () => _change(context, e, {'status': 'rejected'}),
              ),
            ],
          ),
        ],
      ),
    );
  }
}