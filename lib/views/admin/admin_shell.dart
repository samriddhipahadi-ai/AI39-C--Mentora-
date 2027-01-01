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
import 'admin_widgets.dart';

/// The admin dashboard: top bar, five tabs and the bottom navigation.
class AdminShell extends StatefulWidget {
  const AdminShell({super.key});

  @override
  State<AdminShell> createState() => _AdminShellState();
}

class _AdminShellState extends State<AdminShell> {
  int _tab = 0;
  bool _notifications = false; // Home: overview or notifications
  int _classesSubTab = 0; // Classes: 0 = class list, 1 = subjects

  static const _titles = [
    'Overview',
    'Enrolments',
    'Classes',
    'Payments & Reports',
    'Settings',
  ];

  static const _navItems = [
    (Icons.home_outlined, 'Home'),
    (Icons.how_to_reg_outlined, 'Enrolments'),
    (Icons.school_outlined, 'Classes'),
    (Icons.credit_card_outlined, 'Payments\n& Reports'),
    (Icons.chat_outlined, 'Settings'),
  ];

  Future<void> _signOut() async {
    if (!await showLogoutConfirmDialog(context) || !mounted) return;
    ProfileStore.instance.signOut();
    Navigator.pushNamedAndRemoveUntil(context, '/sign-in', (route) => false);
  }

  /// Used by "Manage categories" in Settings.
  void _openSubjects() => setState(() {
    _tab = 2;
    _classesSubTab = 1;
  });

  @override
  Widget build(BuildContext context) {
    final title = _tab == 0 && _notifications
        ? 'Notifications'
        : _titles[_tab];

    return Scaffold(
      backgroundColor: AppColors.pale,
      body: SafeArea(
        bottom: false,
        child: Column(
          children: [
            Container(
              color: Colors.white,
              padding: const EdgeInsets.fromLTRB(16, 10, 16, 10),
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
                        Text(
                          title,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: AppText.cardTitle,
                        ),
                      ],
                    ),
                  ),
                  // Home only: overview and notification icons.
                  if (_tab == 0) ...[
                    _HeaderIcon(
                      icon: Icons.dashboard_outlined,
                      tooltip: 'Overview',
                      selected: !_notifications,
                      onTap: () => setState(() => _notifications = false),
                    ),
                    const SizedBox(width: 6),
                    _HeaderIcon(
                      icon: Icons.notifications_none,
                      tooltip: 'Notifications',
                      selected: _notifications,
                      onTap: () => setState(() => _notifications = true),
                    ),
                    const SizedBox(width: 8),
                  ],
                  AdminButton.light('Sign out', onPressed: _signOut),
                ],
              ),
            ),
            const Divider(height: 1, color: AppColors.border),
            Expanded(
              child: IndexedStack(
                index: _tab,
                children: [
                  AdminHomeTab(showNotifications: _notifications),
                  const AdminEnrolmentsTab(),
                  AdminClassesTab(
                    subTab: _classesSubTab,
                    onSubTab: (i) => setState(() => _classesSubTab = i),
                  ),
                  const AdminPaymentsTab(),
                  AdminSettingsTab(onManageCategories: _openSubjects),
                ],
              ),
            ),
          ],
        ),
      ),
      bottomNavigationBar: Material(
        color: Colors.white,
        child: SafeArea(
          top: false,
          child: Container(
            decoration: const BoxDecoration(
              border: Border(top: BorderSide(color: AppColors.border)),
            ),
            padding: const EdgeInsets.fromLTRB(4, 4, 4, 4),
            child: Row(
              children: [
                for (var i = 0; i < _navItems.length; i++)
                  Expanded(child: _navItem(i)),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _navItem(int i) {
    final selected = i == _tab;
    final color = selected ? AppColors.navy : AppColors.label;
    return InkWell(
      borderRadius: BorderRadius.circular(12),
      onTap: () => setState(() => _tab = i),
      child: Container(
        height: 56,
        decoration: BoxDecoration(
          color: selected ? AppColors.tint : Colors.transparent,
          borderRadius: BorderRadius.circular(12),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(_navItems[i].$1, size: 19, color: color),
            const SizedBox(height: 2),
            Text(
              _navItems[i].$2,
              textAlign: TextAlign.center,
              maxLines: 2,
              textScaler: TextScaler.noScaling,
              style: AppText.chip.copyWith(color: color, height: 1.1),
            ),
          ],
        ),
      ),
    );
  }
}

/// Square icon button in the top bar. Navy when selected.
class _HeaderIcon extends StatelessWidget {
  const _HeaderIcon({
    required this.icon,
    required this.tooltip,
    required this.selected,
    required this.onTap,
  });

  final IconData icon;
  final String tooltip;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Tooltip(
    message: tooltip,
    child: Material(
      color: selected ? AppColors.navy : Colors.white,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: BorderSide(color: selected ? AppColors.navy : AppColors.border),
      ),
      child: InkWell(
        borderRadius: BorderRadius.circular(12),
        onTap: onTap,
        child: SizedBox(
          width: 40,
          height: 40,
          child: Icon(
            icon,
            size: 20,
            color: selected ? Colors.white : AppColors.navy,
          ),
        ),
      ),
    ),
  );
}