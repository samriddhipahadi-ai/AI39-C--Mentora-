import 'package:flutter/material.dart';

import '../../services/profile_store.dart';
import '../../theme/app_colors.dart';
import '../../theme/app_text_styles.dart';
import '../widgets/logout_confirm_dialog.dart';
import 'admin_classes_tab.dart';
import 'admin_enrolments_tab.dart';
import 'admin_home_tab.dart';
import 'admin_payments_tab.dart';
import 'admin_settings_tab.dart';

/// The admin dashboard: top bar, five tabs and the bottom navigation.
class AdminShell extends StatefulWidget {
  const AdminShell({super.key});

  @override
  State<AdminShell> createState() => _AdminShellState();
}

class _AdminShellState extends State<AdminShell> {
  int _index = 0;

  static const _titles = [
    'Overview',
    'Enrolments',
    'Classes',
    'Payments & Reports',
    'Settings',
  ];

  Future<void> _signOut() async {
    if (!await showLogoutConfirmDialog(context) || !mounted) return;
    ProfileStore.instance.signOut();
    Navigator.pushNamedAndRemoveUntil(context, '/sign-in', (route) => false);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.pale,
      body: SafeArea(
        bottom: false,
        child: Column(
          children: [
            Container(
              color: Colors.white,
              padding: const EdgeInsets.fromLTRB(20, 10, 20, 10),
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'MENTORA ADMIN',
                          style: AppText.eyebrow.copyWith(
                            color: AppColors.accent,
                          ),
                        ),
                        Text(_titles[_index], style: AppText.cardTitle),
                      ],
                    ),
                  ),
                  OutlinedButton(
                    onPressed: _signOut,
                    child: Text('Sign out', style: AppText.button),
                  ),
                ],
              ),
            ),
            Expanded(
              child: IndexedStack(
                index: _index,
                children: const [
                  AdminHomeTab(),
                  EnrolmentOverviewScreen(),
                  AdminClassesTab(),
                  AdminPaymentsTab(),
                  AdminSettingsTab(),
                ],
              ),
            ),
          ],
        ),
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _index,
        onDestinationSelected: (i) => setState(() => _index = i),
        backgroundColor: Colors.white,
        indicatorColor: AppColors.tint,
        destinations: const [
          NavigationDestination(icon: Icon(Icons.home_outlined), label: 'Home'),
          NavigationDestination(
            icon: Icon(Icons.how_to_reg_outlined),
            label: 'Enrolments',
          ),
          NavigationDestination(
            icon: Icon(Icons.school_outlined),
            label: 'Classes',
          ),
          NavigationDestination(
            icon: Icon(Icons.credit_card_outlined),
            label: 'Payments',
          ),
          NavigationDestination(
            icon: Icon(Icons.chat_outlined),
            label: 'Settings',
          ),
        ],
      ),
    );
  }
}