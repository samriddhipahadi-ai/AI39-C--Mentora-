import 'package:flutter/material.dart';
import 'admin_login_screen.dart';

class AdminDashboardScreen extends StatelessWidget {
  const AdminDashboardScreen({super.key});

  Widget buildCard({
    required String title,
    required String count,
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
              count,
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

  void showMessage(BuildContext context, String text) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(text)));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Admin Dashboard"),
        actions: [
          IconButton(
            icon: const Icon(Icons.logout),
            onPressed: () {
              Navigator.pushReplacement(
                context,
                MaterialPageRoute(
                  builder: (context) => const AdminLoginScreen(),
                ),
              );
            },
          ),
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: GridView.count(
          crossAxisCount: 2,
          crossAxisSpacing: 14,
          mainAxisSpacing: 14,
          children: [
            // Counts are dummy for Day 1. Day 2 we load real numbers.
            // Day 3: replace showMessage with Navigator.push to each screen.
            buildCard(
              title: "Total Students",
              count: "120",
              icon: Icons.school,
              color: Colors.blue,
              onTap: () => showMessage(context, "Student Management (Day 3)"),
            ),
            buildCard(
              title: "Pending Teachers",
              count: "8",
              icon: Icons.person_search,
              color: Colors.orange,
              onTap: () => showMessage(context, "Teacher Verification (Day 3)"),
            ),
            buildCard(
              title: "Pending Classes",
              count: "5",
              icon: Icons.class_,
              color: Colors.purple,
              onTap: () => showMessage(context, "Class Approval (Day 3)"),
            ),
            buildCard(
              title: "Approved Teachers",
              count: "32",
              icon: Icons.verified,
              color: Colors.green,
              onTap: () => showMessage(context, "Approved Teachers"),
            ),
          ],
        ),
      ),
    );
  }
}