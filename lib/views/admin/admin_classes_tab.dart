import 'package:flutter/material.dart';

import '../../services/admin_repository.dart';
import '../../theme/app_text_styles.dart';
import '../../utils/admin_logic.dart';
import '../widgets/empty_state.dart';
import '../widgets/section_card.dart';
import 'admin_categories.dart';
import 'admin_widgets.dart';

/// Classes tab: teacher-created classes and subject categories.
class AdminClassesTab extends StatelessWidget {
  const AdminClassesTab({super.key});

  @override
  Widget build(BuildContext context) {
    return const AdminSubTabs(
      labels: ['Class List', 'Subjects'],
      pages: [_ClassList(), AdminCategories()],
    );
  }
}

class _ClassList extends StatelessWidget {
  const _ClassList();

  @override
  Widget build(BuildContext context) {
    return AdminData(
      collections: const ['classes'],
      builder: (context, data) {
        final classes = data['classes']!;
        return AdminPage(
          children: [
            const AdminHeading(
              'Teacher-created classes',
              'Review class listings, publication status and available seats.',
            ),
            if (classes.isEmpty)
              const EmptyState(
                title: 'No classes yet',
                message: 'Classes created by teachers will appear here.',
              ),
            for (final c in classes) _card(context, c),
          ],
        );
      },
    );
  }

  void _review(BuildContext context, AdminDoc c, String approval) {
    adminAction(
      context,
          () => AdminRepository.instance.update('classes', c.id, {
        'approvalStatus': approval,
        'publishStatus': approval == 'approved' ? 'published' : 'draft',
      }),
    );
  }

  Future<void> _remove(BuildContext context, AdminDoc c) async {
    final yes = await showDialog<bool>(
      context: context,
      builder: (dialog) => AlertDialog(
        title: const Text('Remove class?'),
        content: Text('"${c.text('title')}" will be deleted for good.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialog, false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(dialog, true),
            child: const Text('Remove'),
          ),
        ],
      ),
    );
    if (yes != true || !context.mounted) return;
    await adminAction(
      context,
          () => AdminRepository.instance.delete('classes', c.id),
    );
  }

  Widget _card(BuildContext context, AdminDoc c) {
    final approval = AdminLogic.approval(c);
    Widget fact(String label, String value) => Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: AppText.body),
        Text(value, style: AppText.bodyDark),
      ],
    );

    return SectionCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Wrap(
            spacing: 6,
            children: [
              StatusChip(c.text('publishStatus', 'draft')),
              StatusChip(approval),
            ],
          ),
          const SizedBox(height: 10),
          Text(c.text('title'), style: AppText.cardTitle),
          const SizedBox(height: 6),
          Text('Lecturer: ${c.text('teacherName')}', style: AppText.body),
          Text('Subject: ${c.text('subject')}', style: AppText.body),
          const SizedBox(height: 12),
          Wrap(
            spacing: 20,
            runSpacing: 8,
            children: [
              fact('Price', AdminLogic.rupees(c.number('price'))),
              fact('Seats', '${c.number('seatsLeft')}/${c.number('seats')}'),
              fact('Mode', c.text('mode', 'Online')),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: AdminButton.light(
                  'Reject',
                  onPressed: approval == 'rejected'
                      ? null
                      : () => _review(context, c, 'rejected'),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: AdminButton(
                  'Approve',
                  onPressed: approval == 'approved'
                      ? null
                      : () => _review(context, c, 'approved'),
                ),
              ),
            ],
          ),
          Center(
            child: TextButton(
              onPressed: () => _remove(context, c),
              child: Text(
                'Remove',
                style: AppText.button.copyWith(color: Colors.red.shade900),
              ),
            ),
          ),
        ],
      ),
    );
  }
}