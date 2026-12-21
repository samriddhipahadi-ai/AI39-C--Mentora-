import 'package:flutter/material.dart';
import '../../models/class_model.dart';
import '../../services/class_approval_service.dart';

class ClassApprovalScreen extends StatefulWidget {
  const ClassApprovalScreen({super.key});

  @override
  State<ClassApprovalScreen> createState() => _ClassApprovalScreenState();
}

class _ClassApprovalScreenState extends State<ClassApprovalScreen> {
  final service = ClassApprovalService();

  void showMessage(String text) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(text)));
  }

  Future<void> approve(ClassModel item) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: const Text("Approve class?"),
          content: Text("Approve \"${item.title}\"?"),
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
      await service.updateStatus(item.id, "approved");
      if (!mounted) return;
      showMessage("Class approved");
    } catch (e) {
      if (!mounted) return;
      showMessage("Something went wrong: $e");
    }
  }

  Future<void> reject(ClassModel item) async {
    final reasonController = TextEditingController();
    final formKey = GlobalKey<FormState>();

    final ok = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: const Text("Reject class?"),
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
      await service.updateStatus(item.id, "rejected", reason: reason);
      if (!mounted) return;
      showMessage("Class rejected");
    } catch (e) {
      if (!mounted) return;
      showMessage("Something went wrong: $e");
    }
  }

  Widget buildList(List<ClassModel> all, String status) {
    final list = all.where((c) => c.status == status).toList();

    if (list.isEmpty) {
      return Center(child: Text("No $status classes"));
    }

    return ListView.builder(
      padding: const EdgeInsets.all(12),
      itemCount: list.length,
      itemBuilder: (context, index) {
        final item = list[index];
        return Card(
          child: Padding(
            padding: const EdgeInsets.all(14),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  item.title,
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 6),
                Text("Teacher: ${item.teacherName}"),
                Text("Subject: ${item.subject}"),
                Text("Price: ${item.price}"),
                if (item.status == "pending") ...[
                  const SizedBox(height: 10),
                  Row(
                    children: [
                      Expanded(
                        child: ElevatedButton(
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.green,
                            foregroundColor: Colors.white,
                          ),
                          onPressed: () => approve(item),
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
                          onPressed: () => reject(item),
                          child: const Text("Reject"),
                        ),
                      ),
                    ],
                  ),
                ],
              ],
            ),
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
          title: const Text("Class Approval"),
          bottom: const TabBar(
            tabs: [
              Tab(text: "Pending"),
              Tab(text: "Approved"),
              Tab(text: "Rejected"),
            ],
          ),
        ),
        body: StreamBuilder<List<ClassModel>>(
          stream: service.getClasses(),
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
    );
  }
}

