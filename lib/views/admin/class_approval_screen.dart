import 'package:flutter/material.dart';
import '../../models/class_model.dart';
import '../../services/class_service.dart';

class ClassApprovalScreen extends StatefulWidget {
  const ClassApprovalScreen({super.key});

  @override
  State<ClassApprovalScreen> createState() => _ClassApprovalScreenState();
}

class _ClassApprovalScreenState extends State<ClassApprovalScreen> {
  final service = ClassService();

  void showMessage(String text) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(text)));
  }

  Future<void> changeStatus(String id, String newStatus) async {
    try {
      await service.updateStatus(id, newStatus);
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
                          onPressed: () => changeStatus(item.id, "approved"),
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
                          onPressed: () => changeStatus(item.id, "rejected"),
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
        // Day 2 testing button. We remove it on Day 3.
        floatingActionButton: FloatingActionButton(
          onPressed: () async {
            await service.addDummyClasses();
            if (!mounted) return;
            showMessage("Sample classes added");
          },
          child: const Icon(Icons.add),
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