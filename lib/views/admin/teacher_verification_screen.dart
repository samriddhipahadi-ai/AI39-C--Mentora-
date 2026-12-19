import 'package:flutter/material.dart';
import '../../models/teacher_model.dart';
import '../../services/teacher_service.dart';

class TeacherVerificationScreen extends StatefulWidget {
  const TeacherVerificationScreen({super.key});

  @override
  State<TeacherVerificationScreen> createState() =>
      _TeacherVerificationScreenState();
}

class _TeacherVerificationScreenState extends State<TeacherVerificationScreen> {
  final service = TeacherService();
  String searchText = "";

  void showMessage(String text) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(text)));
  }

  Future<void> approve(TeacherModel teacher) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: const Text("Approve teacher?"),
          content: Text("Approve ${teacher.name} as a teacher?"),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext, false),
              child: const Text("Cancel"),
            ),
            TextButton(
              onPressed: () => Navigator.pop(dialogContext, true),
              child: const Text("Approve"),
            ),
          ],
        );
      },
    );

    if (ok != true) return;

    try {
      await service.updateStatus(teacher.id, "approved");
      if (!mounted) return;
      showMessage("${teacher.name} approved");
    } catch (e) {
      if (!mounted) return;
      showMessage("Something went wrong: $e");
    }
  }

  Future<void> reject(TeacherModel teacher) async {
    final reasonController = TextEditingController();
    final formKey = GlobalKey<FormState>();

    final ok = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: const Text("Reject teacher?"),
          content: Form(
            key: formKey,
            child: TextFormField(
              controller: reasonController,
              maxLines: 3,
              decoration: const InputDecoration(
                hintText: "Write the reason",
                border: OutlineInputBorder(),
              ),
              validator: (value) {
                if (value == null || value.trim().isEmpty) {
                  return "Reason is required";
                }
                if (value.trim().length < 5) {
                  return "Write at least 5 letters";
                }
                return null;
              },
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext, false),
              child: const Text("Cancel"),
            ),
            TextButton(
              onPressed: () {
                if (formKey.currentState!.validate()) {
                  Navigator.pop(dialogContext, true);
                }
              },
              child: const Text("Reject", style: TextStyle(color: Colors.red)),
            ),
          ],
        );
      },
    );

    final reason = reasonController.text.trim();
    reasonController.dispose();

    if (ok != true) return;

    try {
      await service.updateStatus(teacher.id, "rejected", reason: reason);
      if (!mounted) return;
      showMessage("${teacher.name} rejected");
    } catch (e) {
      if (!mounted) return;
      showMessage("Something went wrong: $e");
    }
  }

  void showDetails(TeacherModel teacher) {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (sheetContext) {
        return Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                teacher.name,
                style: const TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 12),
              Text("Email: ${teacher.email}"),
              Text("Subject: ${teacher.subject}"),
              Text("Qualification: ${teacher.qualification}"),
              Text("Experience: ${teacher.experience}"),
              Text("Status: ${teacher.status}"),
              const SizedBox(height: 20),
              if (teacher.status == "pending")
                Row(
                  children: [
                    Expanded(
                      child: ElevatedButton(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.green,
                          foregroundColor: Colors.white,
                        ),
                        onPressed: () {
                          Navigator.pop(sheetContext);
                          approve(teacher);
                        },
                        child: const Text("Approve"),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: ElevatedButton(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.red,
                          foregroundColor: Colors.white,
                        ),
                        onPressed: () {
                          Navigator.pop(sheetContext);
                          reject(teacher);
                        },
                        child: const Text("Reject"),
                      ),
                    ),
                  ],
                ),
            ],
          ),
        );
      },
    );
  }

  Widget buildList(List<TeacherModel> all, String status) {
    final list = all
        .where((t) =>
    t.status == status &&
        t.name.toLowerCase().contains(searchText.toLowerCase()))
        .toList();

    if (list.isEmpty) {
      return Center(child: Text("No $status teachers"));
    }

    return ListView.builder(
      padding: const EdgeInsets.all(12),
      itemCount: list.length,
      itemBuilder: (context, index) {
        final teacher = list[index];
        return Card(
          child: ListTile(
            leading: CircleAvatar(
              child: Text(teacher.name.isEmpty ? "?" : teacher.name[0]),
            ),
            title: Text(teacher.name),
            subtitle: Text("${teacher.subject} • ${teacher.experience}"),
            trailing: const Icon(Icons.chevron_right),
            onTap: () => showDetails(teacher),
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: 3,
      child: Scaffold(
        appBar: AppBar(
          title: const Text("Teacher Verification"),
          bottom: const TabBar(
            tabs: [
              Tab(text: "Pending"),
              Tab(text: "Approved"),
              Tab(text: "Rejected"),
            ],
          ),
        ),
        body: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(12, 12, 12, 0),
              child: TextField(
                onChanged: (value) {
                  setState(() {
                    searchText = value;
                  });
                },
                decoration: InputDecoration(
                  hintText: "Search teacher by name",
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
              child: StreamBuilder<List<TeacherModel>>(
                stream: service.getTeachers(),
                builder: (context, snapshot) {
                  if (snapshot.hasError) {
                    return Center(child: Text("Error: ${snapshot.error}"));
                  }
                  if (!snapshot.hasData) {
                    return const Center(child: CircularProgressIndicator());
                  }
                  final all = snapshot.data!;
                  return TabBarView(
                    children: [
                      buildList(all, "pending"),
                      buildList(all, "approved"),
                      buildList(all, "rejected"),
                    ],
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}