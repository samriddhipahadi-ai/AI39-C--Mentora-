import 'package:flutter/material.dart';

import '../../services/admin_repository.dart';
import '../../theme/app_text_styles.dart';
import '../../utils/admin_logic.dart';
import '../widgets/empty_state.dart';
import '../widgets/section_card.dart';
import 'admin_widgets.dart';

/// Review teacher profiles and manage student account access.
class AdminUserList extends StatefulWidget {
  const AdminUserList({super.key});

  @override
  State<AdminUserList> createState() => _AdminUserListState();
}

class _AdminUserListState extends State<AdminUserList> {
  String _role = 'student';
  String _query = '';

  @override
  Widget build(BuildContext context) {
    return AdminData(
      collections: const ['users'],
      builder: (context, data) {
        final users = AdminLogic.search(
          AdminLogic.withRole(data['users']!, _role),
          _query,
        );
        return AdminPage(
          children: [
            const AdminHeading(
              'User List',
              'Review teacher profiles and manage student account access.',
            ),
            Text('Role', style: AppText.bodyDark),
            const SizedBox(height: 8),
            DropdownButtonFormField<String>(
              initialValue: _role,
              items: const [
                DropdownMenuItem(value: 'student', child: Text('Students')),
                DropdownMenuItem(value: 'teacher', child: Text('Teachers')),
              ],
              onChanged: (v) => setState(() => _role = v ?? _role),
            ),
            const SizedBox(height: 12),
            Text('Search users', style: AppText.bodyDark),
            const SizedBox(height: 8),
            TextField(
              decoration: const InputDecoration(hintText: 'Name or email'),
              onChanged: (v) => setState(() => _query = v),
            ),
            const SizedBox(height: 16),
            if (users.isEmpty)
              const EmptyState(
                title: 'No users found',
                message: 'Try another search.',
              ),
            for (final user in users) _card(context, user),
          ],
        );
      },
    );
  }

  Widget _card(BuildContext context, AdminDoc user) {
    final isTeacher = user.text('role') == 'teacher';
    final status = isTeacher
        ? AdminLogic.approval(user)
        : AdminLogic.account(user);
    final detail = isTeacher
        ? user.text('qualification', 'Profile incomplete')
        : '${user.text('classLevel', 'Level not added')} · '
        '${user.text('school', 'School not added')}';

    void set(String field, String value) => adminAction(
      context,
          () => AdminRepository.instance.update('users', user.id, {field: value}),
    );

    return SectionCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              InitialsBox(user.text('name')),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(user.text('name'), style: AppText.bodyDark),
                    Text(user.text('email'), style: AppText.body),
                    Text(detail, style: AppText.body),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              StatusChip(status),
              if (isTeacher) ...[
                AdminButton(
                  'Approve',
                  onPressed: status == 'approved'
                      ? null
                      : () => set('approvalStatus', 'approved'),
                ),
                AdminButton.light(
                  'Reject',
                  onPressed: status == 'rejected'
                      ? null
                      : () => set('approvalStatus', 'rejected'),
                ),
              ] else if (status == 'active')
                AdminButton.light(
                  'Suspend',
                  onPressed: () => set('accountStatus', 'suspended'),
                )
              else
                AdminButton(
                  'Reactivate',
                  onPressed: () => set('accountStatus', 'active'),
                ),
            ],
          ),
        ],
      ),
    );
  }
}