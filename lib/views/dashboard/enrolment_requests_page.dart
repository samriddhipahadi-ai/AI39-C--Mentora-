import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

import '../../models/enrollment.dart';
import '../../services/enrollment_service.dart';
import '../../theme/app_colors.dart';
import '../../theme/app_text_styles.dart';
import '../../utils/date_helpers.dart';
import '../widgets/empty_state.dart';

/// Story 6.2: a teacher approves or rejects students who asked to join a class.
class EnrolmentRequestsPage extends StatefulWidget {
  const EnrolmentRequestsPage({super.key, this.service});

  final EnrollmentService? service;

  @override
  State<EnrolmentRequestsPage> createState() => _EnrolmentRequestsPageState();
}

class _EnrolmentRequestsPageState extends State<EnrolmentRequestsPage> {
  late final EnrollmentService _service =
      widget.service ?? EnrollmentService();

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

  Future<void> _approve(Enrollment e) async {
    try {
      await _service.setStatus(e.id, Enrollment.approved);
      if (!mounted) return;
      _toast('${_nameOf(e)} is now enrolled');
    } catch (_) {
      if (!mounted) return;
      _toast('Something went wrong. Please try again.');
    }
  }

  Future<void> _reject(Enrollment e) async {
    final reasonController = TextEditingController();
    final formKey = GlobalKey<FormState>();

    final ok = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Reject request?'),
        content: Form(
          key: formKey,
          child: TextFormField(
            controller: reasonController,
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
            child: const Text('Reject', style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );
    if (ok != true) return;

    try {
      await _service.setStatus(e.id, Enrollment.rejected,
          reason: reasonController.text.trim());
      if (!mounted) return;
      _toast('Request rejected');
    } catch (_) {
      if (!mounted) return;
      _toast('Something went wrong. Please try again.');
    }
  }

  Widget _card(Enrollment e) {
    final at = e.requestedAt;
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(_nameOf(e), style: AppText.cardTitle.copyWith(fontSize: 15)),
          if (e.studentEmail.isNotEmpty)
            Text(e.studentEmail, style: AppText.small),
          const SizedBox(height: 4),
          Text('Class: ${e.classTitle}', style: AppText.small),
          if (at != null)
            Text('Requested ${DateHelpers.longDate(at)}',
                style: AppText.small),
          if (e.isRejected && e.reason.isNotEmpty)
            Text('Reason: ${e.reason}', style: AppText.small),
          if (e.isPending) ...[
            const SizedBox(height: 10),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton(
                    style: OutlinedButton.styleFrom(
                        foregroundColor: Colors.red),
                    onPressed: () => _reject(e),
                    child: const Text('Reject'),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: FilledButton(
                    style: FilledButton.styleFrom(
                        backgroundColor: AppColors.navy),
                    onPressed: () => _approve(e),
                    child: const Text('Approve'),
                  ),
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }

  Widget _list(List<Enrollment> all, String status, String emptyText) {
    final list = all.where((e) => e.status == status).toList();
    if (list.isEmpty) {
      return Padding(
        padding: const EdgeInsets.all(20),
        child: EmptyState(title: emptyText, message: ''),
      );
    }
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [for (final e in list) _card(e)],
    );
  }

  @override
  Widget build(BuildContext context) {
    final uid = _teacherId();

    return DefaultTabController(
      length: 3,
      child: Scaffold(
        backgroundColor: AppColors.pale,
        appBar: AppBar(
          title: const Text('Enrolment requests'),
          bottom: const TabBar(
            tabs: [
              Tab(text: 'Pending'),
              Tab(text: 'Approved'),
              Tab(text: 'Rejected'),
            ],
          ),
        ),
        body: uid == null
            ? const Center(child: Text('Please sign in again.'))
            : StreamBuilder<List<Enrollment>>(
          stream: _service.watchForTeacher(uid),
          builder: (context, snapshot) {
            if (snapshot.hasError) {
              return const Center(
                  child: Text('Could not load requests.'));
            }
            if (!snapshot.hasData) {
              return const Center(
                  child: CircularProgressIndicator(
                      color: AppColors.navy));
            }
            final all = snapshot.data!;
            return TabBarView(
              children: [
                _list(all, Enrollment.pending, 'No pending requests'),
                _list(all, Enrollment.approved, 'No enrolled students'),
                _list(all, Enrollment.rejected, 'No rejected requests'),
              ],
            );
          },
        ),
      ),
    );
  }
}