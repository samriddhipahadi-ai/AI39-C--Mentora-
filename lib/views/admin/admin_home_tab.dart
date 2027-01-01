import 'package:flutter/material.dart';

import '../../services/admin_repository.dart';
import '../../services/profile_store.dart';
import '../../theme/app_text_styles.dart';
import '../../utils/admin_logic.dart';
import 'admin_widgets.dart';
import '../widgets/empty_state.dart';
import '../widgets/section_card.dart';

/// Home tab: overview numbers and notifications.
class AdminHomeTab extends StatelessWidget {
  const AdminHomeTab({super.key, required this.showNotifications});

  final bool showNotifications;

  @override
  Widget build(BuildContext context) {
    return AdminData(
      collections: const ['users', 'classes', 'enrolments', 'payments'],
      builder: (context, data) => IndexedStack(
        index: showNotifications ? 1 : 0,
        children: [_overview(context, data), _notifications(data)],
      ),
    );
  }

  Widget _overview(BuildContext context, Map<String, List<AdminDoc>> data) {
    final students = AdminLogic.withRole(data['users']!, 'student');
    final teachers = AdminLogic.withRole(data['users']!, 'teacher');
    final pendingTeachers = AdminLogic.pendingApproval(teachers);
    final classes = data['classes']!;
    final received = data['payments']!
        .where((p) => p.flag('received'))
        .take(5)
        .toList();
    final name = ProfileStore.instance.current?.name ?? 'Admin';

    final cards = [
      (
      Icons.person_outline,
      'Total students',
      students.length,
      'Registered learners',
      ),
      (
      Icons.school_outlined,
      'Total teachers',
      teachers.length,
      'Teacher accounts',
      ),
      (
      Icons.event_note_outlined,
      'Total classes',
      classes.length,
      'All class records',
      ),
      (
      Icons.how_to_reg_outlined,
      'Pending teachers',
      pendingTeachers.length,
      'Need verification',
      ),
      (
      Icons.calendar_today_outlined,
      'Pending classes',
      AdminLogic.pendingApproval(classes).length,
      'Need moderation',
      ),
      (
      Icons.notifications_none,
      'Pending enrolments',
      AdminLogic.pendingEnrolments(data['enrolments']!).length,
      'Need Admin review',
      ),
    ];

    return AdminPage(
      children: [
        Text('MENTORA ADMIN OVERVIEW', style: AppText.eyebrow),
        const SizedBox(height: 8),
        Text('Welcome, $name.', style: AppText.greeting),
        const SizedBox(height: 8),
        Text(
          'Review approvals, class listings, enrolments and payment activity.',
          style: AppText.body,
        ),
        const SizedBox(height: 16),
        // Two cards per row. Their height grows with the text size.
        for (var i = 0; i < cards.length; i += 2)
          Padding(
            padding: const EdgeInsets.only(bottom: 12),
            child: Row(
              children: [
                for (final c in [cards[i], cards[i + 1]]) ...[
                  if (c != cards[i]) const SizedBox(width: 12),
                  Expanded(
                    child: StatCard(
                      icon: c.$1,
                      label: c.$2,
                      value: '${c.$3}',
                      caption: c.$4,
                    ),
                  ),
                ],
              ],
            ),
          ),
        const SizedBox(height: 4),
        SectionCard(
          title: 'Pending teacher approvals',
          child: pendingTeachers.isEmpty
              ? const EmptyState(
            title: 'All caught up',
            message: 'No teachers are waiting for approval.',
          )
              : Column(
            children: [
              for (final t in pendingTeachers)
                Padding(
                  padding: const EdgeInsets.only(bottom: 12),
                  child: Row(
                    children: [
                      InitialsBox(t.text('name')),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              t.text('name', 'Teacher'),
                              style: AppText.bodyDark,
                            ),
                            Text(
                              '${t.text('qualification', 'Profile incomplete')} · ${t.text('email')}',
                              style: AppText.body,
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 8),
                      AdminButton(
                        'Approve',
                        onPressed: () => adminAction(
                          context,
                              () => AdminRepository.instance.update(
                            'users',
                            t.id,
                            {'approvalStatus': 'approved'},
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
            ],
          ),
        ),
        SectionCard(
          title: 'Recently received payments',
          child: received.isEmpty
              ? const EmptyState(
            title: 'No receipts recorded',
            message: 'Verified student payments will appear here.',
          )
              : Column(
            children: [
              for (final p in received)
                Padding(
                  padding: const EdgeInsets.only(bottom: 10),
                  child: Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              p.text('studentName'),
                              style: AppText.bodyDark,
                            ),
                            Text(
                              p.text('classTitle'),
                              style: AppText.small,
                            ),
                          ],
                        ),
                      ),
                      Text(
                        AdminLogic.rupees(p.number('amount')),
                        style: AppText.bodyDark,
                      ),
                    ],
                  ),
                ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _notifications(Map<String, List<AdminDoc>> data) {
    final items = [
      for (final t in AdminLogic.pendingApproval(
        AdminLogic.withRole(data['users']!, 'teacher'),
      ))
        ('Teacher waiting for approval', t.text('name')),
      for (final c in AdminLogic.pendingApproval(data['classes']!))
        ('Class waiting for moderation', c.text('title')),
      for (final e in AdminLogic.pendingEnrolments(data['enrolments']!))
        (
        'Enrolment request',
        '${e.text('studentName')} · ${e.text('classTitle')}',
        ),
    ];
    return AdminPage(
      children: [
        const AdminHeading('Notifications', 'Things that need your attention.'),
        if (items.isEmpty)
          const EmptyState(
            title: 'No notifications',
            message: 'Nothing needs review.',
          ),
        for (final item in items)
          SectionCard(
            title: item.$1,
            child: Text(item.$2, style: AppText.body),
          ),
      ],
    );
  }
}