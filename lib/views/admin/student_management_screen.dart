import 'package:flutter/material.dart';
import '../../models/student_model.dart';
import '../../services/student_service.dart';

class StudentManagementScreen extends StatefulWidget {
  const StudentManagementScreen({super.key});

  @override
  State<StudentManagementScreen> createState() =>
      _StudentManagementScreenState();
}

class _StudentManagementScreenState extends State<StudentManagementScreen> {
  final service = StudentService();
  String searchText = "";

  void showMessage(String text) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(text)));
  }

  Future<void> toggleBlock(StudentModel student) async {
    try {
      await service.updateStatus(
        student.id,
        student.status == "active" ? "blocked" : "active",
      );
    } catch (e) {
      if (!mounted) return;
      showMessage("Something went wrong: $e");
    }
  }

  void confirmDelete(StudentModel student) {
    showDialog(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: const Text("Delete student?"),
          content: Text("Are you sure you want to delete ${student.name}?"),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext),
              child: const Text("Cancel"),
            ),
            TextButton(
              onPressed: () async {
                Navigator.pop(dialogContext);
                try {
                  await service.deleteStudent(student.id);
                } catch (e) {
                  if (!mounted) return;
                  showMessage("Something went wrong: $e");
                }
              },
              child: const Text("Delete", style: TextStyle(color: Colors.red)),
            ),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Student Management")),
      // Day 2 testing button. We replace it on Day 3.
      floatingActionButton: FloatingActionButton(
        onPressed: () async {
          await service.addDummyStudents();
          if (!mounted) return;
          showMessage("Sample students added");
        },
        child: const Icon(Icons.add),
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(12),
            child: TextField(
              onChanged: (value) {
                setState(() {
                  searchText = value;
                });
              },
              decoration: InputDecoration(
                hintText: "Search student by name",
                prefixIcon: const Icon(Icons.search),
                filled: true,
                fillColor: Colors.grey.shade100,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(10),
                  borderSide: BorderSide.none,
                ),
              ),
            ),
          ),
          Expanded(
            child: StreamBuilder<List<StudentModel>>(
              stream: service.getStudents(),
              builder: (context, snapshot) {
                if (snapshot.hasError) {
                  return Center(child: Text("Error: ${snapshot.error}"));
                }
                if (!snapshot.hasData) {
                  return const Center(child: CircularProgressIndicator());
                }

                final filtered = snapshot.data!
                    .where((s) => s.name
                    .toLowerCase()
                    .contains(searchText.toLowerCase()))
                    .toList();

                if (filtered.isEmpty) {
                  return const Center(child: Text("No students found"));
                }

                return ListView.builder(
                  padding: const EdgeInsets.symmetric(horizontal: 12),
                  itemCount: filtered.length,
                  itemBuilder: (context, index) {
                    final student = filtered[index];
                    final isBlocked = student.status == "blocked";
                    return Card(
                      child: ListTile(
                        leading: CircleAvatar(child: Text(student.name[0])),
                        title: Text(student.name),
                        subtitle: Text("${student.email}\n${student.phone}"),
                        isThreeLine: true,
                        trailing: PopupMenuButton<String>(
                          onSelected: (value) {
                            if (value == "block") {
                              toggleBlock(student);
                            } else if (value == "delete") {
                              confirmDelete(student);
                            }
                          },
                          itemBuilder: (context) => [
                            PopupMenuItem(
                              value: "block",
                              child: Text(isBlocked ? "Unblock" : "Block"),
                            ),
                            const PopupMenuItem(
                              value: "delete",
                              child: Text("Delete"),
                            ),
                          ],
                          child: Chip(
                            label: Text(student.status),
                            backgroundColor: isBlocked
                                ? Colors.red.shade100
                                : Colors.green.shade100,
                          ),
                        ),
                      ),
                    );
                  },
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}