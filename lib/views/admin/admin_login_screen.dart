import 'package:flutter/material.dart';
import '../../services/admin_auth_service.dart';
import 'admin_login_screen.dart';
import 'class_approval_screen.dart';
import 'student_management_screen.dart';
import 'teacher_verification_screen.dart';

class AdminDashboardScreen extends StatefulWidget {
  const AdminDashboardScreen({super.key});

  @override
  State<AdminDashboardScreen> createState() => _AdminDashboardScreenState();
}

class _AdminDashboardScreenState extends State<AdminDashboardScreen> {
  final authService = AdminAuthService();

  Map<String, int> counts = {};
  bool loading = true;
  String? error;

  @override
  void initState() {
    super.initState();

    // If nobody is logged in, go back to the login screen
    if (!authService.isLoggedIn) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(builder: (context) => const AdminLoginScreen()),
        );
      });
      return;
    }

    loadCounts();
  }

  Future<void> loadCounts() async {
    setState(() {
      loading = true;
      error = null;
    });
    try {
      final result = await authService.getCounts();
      if (!mounted) return;
      setState(() {
        counts = result;
        loading = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        error = e.toString();
        loading = false;
      });
    }
  }

  void confirmLogout() {
    showDialog(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: const Text("Logout?"),
          content: const Text("Do you want to logout from admin?"),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext),
              child: const Text("Cancel"),
            ),
            TextButton(
              onPressed: () async {
                Navigator.pop(dialogContext);
                await authService.logout();
                if (!mounted) return;
                Navigator.pushReplacement(
                  context,
                  MaterialPageRoute(
                    builder: (context) => const AdminLoginScreen(),
                  ),
                );
              },
              child: const Text("Logout"),
            ),

        );
      },
    );
  }

  // Opens a screen, then refreshes the numbers when we come back
  void openScreen(Widget screen) {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (context) => screen),
    ).then((_) => loadCounts());
  }

  Widget buildCard({
    required String title,
    required int count,
    required IconData icon,
    required Color color,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(14),
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: color.withOpacity(0.12),
          borderRadius: BorderRadius.circular(14),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, size: 40, color: color),
            const SizedBox(height: 10),
            Text(
              "$count",
              style: TextStyle(
                fontSize: 28,
                fontWeight: FontWeight.bold,
                color: color,
              ),
            ),
            const SizedBox(height: 4),
            Text(title, textAlign: TextAlign.center),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Admin Dashboard"),
        actions: [
          IconButton(icon: const Icon(Icons.refresh), onPressed: loadCounts),
          IconButton(icon: const Icon(Icons.logout), onPressed: confirmLogout),
        ],
      ),
      body: loading
          ? const Center(child: CircularProgressIndicator())
          : error != null
          ? Center(child: Text("Error: $error"))
          : Padding(
        padding: const EdgeInsets.all(16),
        child: GridView.count(
          crossAxisCount: 2,
          crossAxisSpacing: 14,
          mainAxisSpacing: 14,
          children: [
            buildCard(
              title: "Total Students",
              count: counts["students"] ?? 0,
              icon: Icons.school,
              color: Colors.blue,
              onTap: () => openScreen(const StudentManagementScreen()),
            ),
            buildCard(
              title: "Pending Teachers",
              count: counts["pendingTeachers"] ?? 0,
              icon: Icons.person_search,
              color: Colors.orange,
              onTap: () =>
                  openScreen(const TeacherVerificationScreen()),
            ),
            buildCard(
              title: "Pending Classes",
              count: counts["pendingClasses"] ?? 0,
              icon: Icons.class_,
              color: Colors.purple,
              onTap: () => openScreen(const ClassApprovalScreen()),
            ),
            buildCard(
              title: "Approved Teachers",
              count: counts["approvedTeachers"] ?? 0,
              icon: Icons.verified,
              color: Colors.green,
              onTap: () =>
                  openScreen(const TeacherVerificationScreen()),
            ),
          ],
        ),
      ),
    );
  }
}