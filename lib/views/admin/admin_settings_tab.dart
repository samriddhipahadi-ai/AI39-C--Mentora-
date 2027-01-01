import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

import '../../services/admin_repository.dart';
import '../../views/admin/admin_sample_data.dart';
import '../../theme/app_text_styles.dart';
import '../widgets/empty_state.dart';
import '../widgets/section_card.dart';
import 'admin_categories.dart';
import 'admin_widgets.dart';

/// Platform settings: announcements, categories and reports.
class AdminSettingsTab extends StatefulWidget {
  const AdminSettingsTab({super.key});

  @override
  State<AdminSettingsTab> createState() => _AdminSettingsTabState();
}

class _AdminSettingsTabState extends State<AdminSettingsTab> {
  final _announcement = TextEditingController();

  @override
  void dispose() {
    _announcement.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    final text = _announcement.text.trim();
    final messenger = ScaffoldMessenger.of(context);
    await adminAction(context, () async {
      await AdminRepository.instance.add('announcements', {
        'text': text,
        'createdAt': DateTime.now().toIso8601String(),
      });
      _announcement.clear();
      messenger.showSnackBar(
        const SnackBar(content: Text('Announcement saved.')),
      );
    });
  }

  @override
  Widget build(BuildContext context) {
    return AdminPage(
      children: [
        const AdminHeading(
          'Platform settings',
          'Manage notifications, categories, announcements and reports.',
        ),
        SectionCard(
          title: 'Announcements',
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              TextField(
                controller: _announcement,
                maxLines: 4,
                decoration: const InputDecoration(
                  hintText: 'Write a platform announcement...',
                ),
              ),
              const SizedBox(height: 10),
              // Greyed out until something is typed.
              ValueListenableBuilder(
                valueListenable: _announcement,
                builder: (context, value, _) => AdminButton(
                  'Save announcement',
                  onPressed: value.text.trim().isEmpty ? null : _save,
                ),
              ),
              const SizedBox(height: 8),
              Text('Saved privately. Not sent to users.', style: AppText.body),
            ],
          ),
        ),
        SectionCard(
          title: 'Categories',
          child: AdminButton.light(
            'Manage categories',
            onPressed: () => Navigator.push(
              context,
              MaterialPageRoute<void>(
                builder: (_) => Scaffold(
                  appBar: AppBar(title: const Text('Categories')),
                  body: const AdminCategories(),
                ),
              ),
            ),
          ),
        ),
        const SectionCard(
          title: 'Reports & complaints',
          child: EmptyState(
            title: 'No unresolved reports',
            message: 'Complaint intake isn\'t enabled yet.',
          ),
        ),
        if (kDebugMode)
          AdminButton.light(
            'Add sample data (debug only)',
            onPressed: () => adminAction(context, AdminSampleData.addIfEmpty),
          ),
      ],
    );
  }
}