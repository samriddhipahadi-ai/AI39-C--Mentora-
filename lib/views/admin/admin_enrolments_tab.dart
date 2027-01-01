import 'package:flutter/material.dart';

import '../../models/enrollment.dart';
import '../../services/enrollment_service.dart';
import '../../theme/app_colors.dart';
import '../../theme/app_text_styles.dart';
import '../../utils/date_helpers.dart';
import '../widgets/empty_state.dart';

/// Story 6.2: the admin sees every enrolment and can step in.
class EnrolmentOverviewScreen extends StatefulWidget {
  const EnrolmentOverviewScreen({super.key, this.service});

  final EnrollmentService? service;

  @override
  State<EnrolmentOverviewScreen> createState() =>
      _EnrolmentOverviewScreenState();
}

class _EnrolmentOverviewScreenState extends State<EnrolmentOverviewScreen> {
  late final EnrollmentService _service =
      widget.service ?? EnrollmentService();

  String _search = '';

  void _toast(String message) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message)));
  }

  String _nameOf(Enrollment e) =>
      e.studentName.isEmpty ? 'A student' : e.studentName;

  /// Asks for a reason (at least 5 letters). Returns null when cancelled.
  Future<String?> _askReason(String title, String confirm) async {
    final controller = TextEditingController();
    final formKey = GlobalKey<FormState>();

    final ok = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(title),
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
            child: Text(confirm, style: const TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );
    if (ok != true) return null;
    return controller.text.trim();
  }

  Future<void> _decide(Enrollment e, String status, String done,
      {String? reason}) async {
    try {
      await _service.setStatus(e.id, status, reason: reason);
      if (!mounted) return;
      _toast(done);
    } catch (_) {
      if (!mounted) return;
      _toast('Something went wrong. Please try again.');
    }
  }

  Future<void> _reject(Enrollment e) async {
    final reason = await _askReason('Reject request?', 'Reject');
    if (reason == null) return;
    await _decide(e, Enrollment.rejected, 'Request rejected', reason: reason);
  }

  Future<void> _remove(Enrollment e) async {
    final reason = await _askReason('Remove student?', 'Remove');
    if (reason == null) return;
    await _decide(e, Enrollment.removed, '${_nameOf(e)} removed',
        reason: reason);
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
          if (e.teacherName.isNotEmpty)
            Text('Teacher: ${e.teacherName}', style: AppText.small),
          if (at != null)
            Text('Requested ${DateHelpers.longDate(at)}',
                style: AppText.small),
          if (e.reason.isNotEmpty)
            Text('Reason: ${e.reason}', style: AppText.small),
          if (e.isPending) ...[
            const SizedBox(height: 10),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton(
                    style:
                    OutlinedButton.styleFrom(foregroundColor: Colors.red),
                    onPressed: () => _reject(e),
                    child: const Text('Reject'),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: FilledButton(
                    style: FilledButton.styleFrom(
                        backgroundColor: AppColors.navy),
                    onPressed: () => _decide(
                        e, Enrollment.approved, '${_nameOf(e)} enrolled'),
                    child: const Text('Approve'),
                  ),
                ),
              ],
            ),
          ],
          if (e.isApproved)
            Align(
              alignment: Alignment.centerRight,
              child: TextButton(
                style: TextButton.styleFrom(foregroundColor: Colors.red),
                onPressed: () => _remove(e),
                child: const Text('Remove student'),
              ),
            ),
        ],
      ),
    );
  }

  Widget _list(List<Enrollment> all, String status, String emptyText) {
    final text = _search.toLowerCase();
    final list = all
        .where((e) =>
    e.status == status &&
        ('${e.studentName} ${e.classTitle}'.toLowerCase().contains(text)))
        .toList();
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
    return DefaultTabController(
      length: 4,
      child: Scaffold(
        backgroundColor: AppColors.pale,
        appBar: AppBar(
          title: const Text('Enrolments'),
          bottom: const TabBar(
            isScrollable: true,
            tabs: [
              Tab(text: 'Pending'),
              Tab(text: 'Approved'),
              Tab(text: 'Rejected'),
              Tab(text: 'Removed'),
            ],
          ),
        ),
        body: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
              child: TextField(
                onChanged: (value) => setState(() => _search = value),
                decoration: InputDecoration(
                  hintText: 'Search by student or class',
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
                stream: _service.watchAll(),
                builder: (context, snapshot) {
                  if (snapshot.hasError) {
                    return const Center(
                        child: Text('Could not load enrolments.'));
                  }
                  if (!snapshot.hasData) {
                    return const Center(
                        child:
                        CircularProgressIndicator(color: AppColors.navy));
                  }
                  final all = snapshot.data!;
                  return TabBarView(
                    children: [
                      _list(all, Enrollment.pending, 'No pending requests'),
                      _list(all, Enrollment.approved, 'No enrolled students'),
                      _list(all, Enrollment.rejected, 'No rejected requests'),
                      _list(all, Enrollment.removed, 'No removed students'),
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