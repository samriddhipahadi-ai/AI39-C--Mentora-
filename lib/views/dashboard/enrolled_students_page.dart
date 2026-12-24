import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

import '../../models/enrollment.dart';
import '../../services/enrollment_service.dart';
import '../../theme/app_colors.dart';
import '../../theme/app_text_styles.dart';
import '../widgets/empty_state.dart';

/// Story 6.4: a teacher sees the enrolled students of each class
/// and can remove a student.
class EnrolledStudentsPage extends StatefulWidget {
  const EnrolledStudentsPage({super.key, this.service});

  final EnrollmentService? service;

  @override
  State<EnrolledStudentsPage> createState() => _EnrolledStudentsPageState();
}

class _EnrolledStudentsPageState extends State<EnrolledStudentsPage> {
  late final EnrollmentService _service =
      widget.service ?? EnrollmentService();

  String _search = '';

  String? _teacherId() {
    try {
      return FirebaseAuth.instance.currentUser?.uid;
    } catch (_) {
      return null;
    }
  }

  void _toast(String message) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message)));
  }

  String _nameOf(Enrollment e) =>
      e.studentName.isEmpty ? 'A student' : e.studentName;

  Future<void> _remove(Enrollment e) async {
    final controller = TextEditingController();
    final formKey = GlobalKey<FormState>();

    final ok = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text('Remove ${_nameOf(e)}?'),
        content: Form(
          key: formKey,
          child: TextFormField(
            controller: controller,
            maxLines: 3,
            decoration: const InputDecoration(
              hintText: 'Write the reason',
              border: OutlineInputBorder(),
            ),
            validator: (value) {
              if (value == null || value.trim().isEmpty) {
                return 'Reason is required';
              }
              if (value.trim().length < 5) {
                return 'Write at least 5 letters';
              }
              return null;
            },
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () {
              if (formKey.currentState!.validate()) {
                Navigator.pop(dialogContext, true);
              }
            },
            child: const Text('Remove', style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );
    if (ok != true) return;

    try {
      await _service.setStatus(e.id, Enrollment.removed,
          reason: controller.text.trim());
      if (!mounted) return;
      _toast('${_nameOf(e)} removed from the class');
    } on EnrollmentException catch (ex) {
      if (!mounted) return;
      _toast(ex.message);
    } catch (_) {
      if (!mounted) return;
      _toast('Something went wrong. Please try again.');
    }
  }

  Widget _studentCard(Enrollment e) {
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.fromLTRB(14, 10, 6, 10),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.border),
      ),
      child: Row(
        children: [
          CircleAvatar(
            backgroundColor: AppColors.tint,
            child: Text(
              _nameOf(e)[0].toUpperCase(),
              style: const TextStyle(color: AppColors.navy),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(_nameOf(e),
                    style: AppText.cardTitle.copyWith(fontSize: 15)),
                if (e.studentEmail.isNotEmpty)
                  Text(e.studentEmail, style: AppText.small),
              ],
            ),
          ),
          IconButton(
            tooltip: 'Remove student',
            onPressed: () => _remove(e),
            icon: const Icon(Icons.person_remove_outlined, color: Colors.red),
          ),
        ],
      ),
    );
  }

  Widget _body(List<Enrollment> all) {
    final text = _search.toLowerCase();
    final enrolled = all
        .where((e) =>
    e.isApproved && _nameOf(e).toLowerCase().contains(text))
        .toList();

    if (enrolled.isEmpty) {
      return const Padding(
        padding: EdgeInsets.all(20),
        child: EmptyState(
          title: 'No enrolled students',
          message: 'Students appear here after you approve their request.',
        ),
      );
    }

    // One group per class, in the order the classes first appear.
    final byClass = <String, List<Enrollment>>{};
    for (final e in enrolled) {
      byClass.putIfAbsent(e.classId, () => []).add(e);
    }

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        for (final group in byClass.values) ...[
          Padding(
            padding: const EdgeInsets.only(top: 6, bottom: 8),
            child: Text(
              '${group.first.classTitle} · ${group.length} '
                  '${group.length == 1 ? 'student' : 'students'}',
              style: AppText.cardTitle.copyWith(fontSize: 15),
            ),
          ),
          for (final e in group) _studentCard(e),
          const SizedBox(height: 8),
        ],
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final uid = _teacherId();

    return Scaffold(
      backgroundColor: AppColors.pale,
      appBar: AppBar(title: const Text('Enrolled students')),
      body: uid == null
          ? const Center(child: Text('Please sign in again.'))
          : Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
            child: TextField(
              onChanged: (value) => setState(() => _search = value),
              decoration: InputDecoration(
                hintText: 'Search by student name',
                prefixIcon: const Icon(Icons.search),
                filled: true,
                fillColor: Colors.white,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(10),
                  borderSide: BorderSide.none,
                ),
              ),
            ),
          ),
          Expanded(
            child: StreamBuilder<List<Enrollment>>(
              stream: _service.watchForTeacher(uid),
              builder: (context, snapshot) {
                if (snapshot.hasError) {
                  return const Center(
                      child: Text('Could not load students.'));
                }
                if (!snapshot.hasData) {
                  return const Center(
                      child: CircularProgressIndicator(
                          color: AppColors.navy));
                }
                return _body(snapshot.data!);
              },
            ),
          ),
        ],
      ),
    );
  }
}