import 'package:flutter/material.dart';

import '../../models/user_profile.dart';
import '../../services/profile_store.dart';
import '../../theme/app_colors.dart';
import '../admin/admin_home_page.dart';
import '../profile/student_profile_page.dart';
import '../profile/teacher_profile_page.dart';
import '../sign_in_page.dart';
import 'browse_classes_page.dart';
import 'discover_page.dart';
import 'enrolment_requests_page.dart';
import 'live_classes_page.dart';
import 'messages_page.dart';
import 'my_classes_page.dart';
import 'my_live_classes_page.dart';
import 'student_home_page.dart';
import 'teacher_classes_page.dart';
import 'teacher_create_class_page.dart';
import 'teacher_home_page.dart';

/// One tab of the bottom navigation bar.
class _Tab {
  const _Tab(this.label, this.icon, this.activeIcon);

  final String label;
  final IconData icon;
  final IconData activeIcon;
}

// Student tabs follow the Figma bottom bar.
const _studentTabs = [
  _Tab('Home', Icons.home_outlined, Icons.home),
  _Tab('Discover', Icons.person_search_outlined, Icons.person_search),
  _Tab('My Classes', Icons.school_outlined, Icons.school),
  _Tab('Messages', Icons.chat_bubble_outline, Icons.chat_bubble),
  _Tab('Profile', Icons.person_outline, Icons.person),
];

// Teacher tabs follow the Figma bottom bar.
const _teacherTabs = [
  _Tab('Home', Icons.grid_view_outlined, Icons.grid_view),
  _Tab('Classes', Icons.school_outlined, Icons.school),
  _Tab('Create', Icons.add_box_outlined, Icons.add_box),
  _Tab('Messages', Icons.chat_bubble_outline, Icons.chat_bubble),
  _Tab('Profile', Icons.person_outline, Icons.person),
];

/// The screen shown after login. It reads the signed-in user's role and shows
/// the student or the teacher bottom navigation (story 2.4).
/// An admin goes to the admin home instead (story 5.1).
class DashboardShell extends StatefulWidget {
  const DashboardShell({super.key});

  @override
  State<DashboardShell> createState() => _DashboardShellState();
}

class _DashboardShellState extends State<DashboardShell> {
  int _index = 0;

  void _goTo(int index) => setState(() => _index = index);

  /// One page per tab, in the same order as the tabs above.
  List<Widget> _pages(UserProfile profile) {
    if (profile.isTeacher) {
      return [
        TeacherHomePage(onGoTo: _goTo),
        TeacherClassesPage(onNewClass: () => _goTo(2)),
        const TeacherCreateClassPage(),
        const MessagesPage(isTeacher: true),
        const TeacherProfilePage(),
      ];
    }
    return [
      StudentHomePage(onGoTo: _goTo),
      const DiscoverPage(),
      MyClassesPage(onExplore: () => _goTo(1)),
      const MessagesPage(isTeacher: false),
      const StudentProfilePage(),
    ];
  }

  @override
  Widget build(BuildContext context) {
    final profile = ProfileStore.instance.current;
    // Nobody is signed in, so send them to the sign-in page.
    if (profile == null) return const SignInPage();

    // Admins have their own home page.
    if (profile.isAdmin) return const AdminHomePage();

    final tabs = profile.isTeacher ? _teacherTabs : _studentTabs;

    return Scaffold(
      backgroundColor: AppColors.pale,
      body: SafeArea(
        bottom: false,
        child: Column(
          children: [
            _TopBar(profile: profile),
            // IndexedStack keeps every tab alive, so a half-filled form is not lost.
            Expanded(
              child: IndexedStack(index: _index, children: _pages(profile)),
            ),
          ],
        ),
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _index,
        onDestinationSelected: _goTo,
        backgroundColor: Colors.white,
        indicatorColor: AppColors.tint,
        destinations: [
          for (final tab in tabs)
            NavigationDestination(
              icon: Icon(tab.icon, color: AppColors.label),
              selectedIcon: Icon(tab.activeIcon, color: AppColors.navy),
              label: tab.label,
            ),
        ],
      ),
    );
  }
}

class _TopBar extends StatelessWidget {
  const _TopBar({required this.profile});

  final UserProfile profile;

  void _open(BuildContext context, Widget page) {
    Navigator.of(context).push(MaterialPageRoute(builder: (_) => page));
  }

  Widget _button({
    required String tooltip,
    required IconData icon,
    required VoidCallback onPressed,
  }) {
    return Container(
      margin: const EdgeInsets.only(left: 8),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.border),
      ),
      child: IconButton(
        tooltip: tooltip,
        onPressed: onPressed,
        icon: Icon(icon, color: AppColors.navy, size: 20),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 8, 20, 8),
      child: Row(
        children: [
          const Icon(Icons.school, color: AppColors.navy, size: 28),
          const Spacer(),
          if (profile.isTeacher) ...[
            _button(
              tooltip: 'Enrolment requests',
              icon: Icons.how_to_reg_outlined,
              onPressed: () => _open(context, const EnrolmentRequestsPage()),
            ),
            _button(
              tooltip: 'Live classes',
              icon: Icons.videocam_outlined,
              onPressed: () => _open(context, const LiveClassesPage()),
            ),
          ] else ...[
            _button(
              tooltip: 'Browse classes',
              icon: Icons.menu_book_outlined,
              onPressed: () => _open(context, const BrowseClassesPage()),
            ),
            _button(
              tooltip: 'My live classes',
              icon: Icons.live_tv_outlined,
              onPressed: () => _open(context, const MyLiveClassesPage()),
            ),
          ],
          _button(
            tooltip: 'Dark mode (later sprint)',
            icon: Icons.dark_mode_outlined,
            onPressed: () {},
          ),
        ],
      ),
    );
  }
}