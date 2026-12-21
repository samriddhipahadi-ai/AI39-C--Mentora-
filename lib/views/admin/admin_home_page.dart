import 'package:flutter/material.dart';

import '../../services/profile_store.dart';
import '../../theme/app_colors.dart';
import '../../theme/app_text_styles.dart';
import '../widgets/logout_confirm_dialog.dart';
import 'class_approval_screen.dart';
import 'student_management_screen.dart';
import 'teacher_verification_screen.dart';

/// What an admin sees after signing in (story 5.1).
class AdminHomePage extends StatelessWidget {
  const AdminHomePage({super.key});

  Future<void> _logout(BuildContext context) async {
    final yes = await showLogoutConfirmDialog(context);
    if (!yes || !context.mounted) return;
    ProfileStore.instance.signOut();
    Navigator.pushNamedAndRemoveUntil(context, '/', (route) => false);
  }

  void _open(BuildContext context, Widget screen) {
    Navigator.push(context, MaterialPageRoute<void>(builder: (_) => screen));
  }

  Widget _card({
    required BuildContext context,
    required IconData icon,
    required String title,
    required String subtitle,
    required Widget screen,
  }) {
    return Card(
      color: Colors.white,
      margin: const EdgeInsets.only(bottom: 12),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(14),
        side: const BorderSide(color: AppColors.border),
      ),
      child: ListTile(
        contentPadding:
        const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
        leading: CircleAvatar(
          backgroundColor: AppColors.tint,
          child: Icon(icon, color: AppColors.navy),
        ),
        title: Text(title, style: AppText.sectionTitle),
        subtitle: Text(subtitle, style: AppText.body),
        trailing: const Icon(Icons.chevron_right),
        onTap: () => _open(context, screen),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final name = ProfileStore.instance.current?.name ?? 'Admin';

    return Scaffold(
      backgroundColor: AppColors.pale,
      appBar: AppBar(
        title: const Text('Mentora Admin'),
        actions: [
          IconButton(
            tooltip: 'Log out',
            icon: const Icon(Icons.logout),
            onPressed: () => _logout(context),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          Text('Welcome, $name.', style: AppText.pageTitle),
          const SizedBox(height: 6),
          Text('Manage teachers, students and classes.', style: AppText.body),
          const SizedBox(height: 20),
          _card(
            context: context,
            icon: Icons.verified_user_outlined,
            title: 'Teacher verification',
            subtitle: 'Approve or reject new teachers',
            screen: const TeacherVerificationScreen(),
          ),
          _card(
            context: context,
            icon: Icons.groups_outlined,
            title: 'Student management',
            subtitle: 'Search, block or remove students',
            screen: const StudentManagementScreen(),
          ),
          _card(
            context: context,
            icon: Icons.fact_check_outlined,
            title: 'Class approval',
            subtitle: 'Approve or reject submitted classes',
            screen: const ClassApprovalScreen(),
          ),
        ],
      ),
    );
  }
}