import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

import '../../models/enrollment.dart';
import '../../services/enrollment_service.dart';
import '../../theme/app_colors.dart';
import '../../theme/app_text_styles.dart';
import '../../utils/date_helpers.dart';
import '../widgets/empty_state.dart';
import '../widgets/section_card.dart';
import 'widgets/page_header.dart';

/// Student "My Classes" tab (Figma: "Enrolment status.").
/// [onExplore] opens the Discover tab.
class MyClassesPage extends StatefulWidget {
  const MyClassesPage({super.key, required this.onExplore, this.service});

  final VoidCallback onExplore;
  final EnrollmentService? service;

  @override
  State<MyClassesPage> createState() => _MyClassesPageState();
}

class _MyClassesPageState extends State<MyClassesPage> {
  late final EnrollmentService _service =
      widget.service ?? EnrollmentService();

  String? _uid() {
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

  Future<void> _cancel(Enrollment e) async {
    final yes = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Cancel this request?'),
        content: Text('Your request for "${e.classTitle}" will be removed.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: const Text('Keep'),
          ),
          FilledButton(
            style: FilledButton.styleFrom(backgroundColor: AppColors.navy),
            onPressed: () => Navigator.of(ctx).pop(true),
            child: const Text('Cancel request'),
          ),
        ],
      ),
    );
    if (yes != true) return;

    try {
      await _service.cancel(e.id);
      if (!mounted) return;
      _toast('Request cancelled');
    } on EnrollmentException catch (ex) {
      if (!mounted) return;
      _toast(ex.message);
    } catch (_) {
      if (!mounted) return;
      _toast('Could not cancel the request. Please try again.');
    }
  }

  String _statusLabel(Enrollment e) {
    if (e.isApproved) return 'Enrolled';
    if (e.isRejected) return 'Rejected';
    if (e.status == Enrollment.removed) return 'Removed';
    return 'Waiting for the teacher';
  }

  Widget _card(Enrollment e) {
    final good = e.isApproved;
    final bad = e.isRejected || e.status == Enrollment.removed;
    final background = good
        ? AppColors.successTint
        : bad
        ? Colors.red.shade50
        : AppColors.tint;
    final color = good
        ? AppColors.success
        : bad
        ? Colors.red.shade700
        : AppColors.accent;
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
          Text(e.classTitle, style: AppText.cardTitle.copyWith(fontSize: 15)),
          if (e.teacherName.isNotEmpty)
            Text('Teacher: ${e.teacherName}', style: AppText.small),
          if (at != null)
            Text('Requested ${DateHelpers.longDate(at)}',
                style: AppText.small),
          const SizedBox(height: 8),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
            decoration: BoxDecoration(
              color: background,
              borderRadius: BorderRadius.circular(20),
            ),
            child: Text(_statusLabel(e),
                style: AppText.chip.copyWith(color: color)),
          ),
          if (bad && e.reason.isNotEmpty) ...[
            const SizedBox(height: 6),
            Text('Reason: ${e.reason}', style: AppText.small),
          ],
          if (e.isPending)
            Align(
              alignment: Alignment.centerRight,
              child: TextButton(
                onPressed: () => _cancel(e),
                child: const Text('Cancel request'),
              ),
            ),
        ],
      ),
    );
  }

  Widget _emptyState() {
    return const EmptyState(
      title: 'No enrolment requests yet',
      message:
      'Explore published classes and request to join the right one for you.',
    );
  }

  @override
  Widget build(BuildContext context) {
    final uid = _uid();

    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
      children: [
        const PageHeader(
          eyebrow: 'My classes',
          title: 'Enrolment status.',
          subtitle:
          'Track the required Admin review and teacher decision before classroom access unlocks.',
          centered: true,
        ),
        SectionCard(
          child: Column(
            children: [
              if (uid == null)
                _emptyState()
              else
                StreamBuilder<List<Enrollment>>(
                  stream: _service.watchForStudent(uid),
                  builder: (context, snapshot) {
                    final list = snapshot.data ?? <Enrollment>[];
                    if (snapshot.hasError || list.isEmpty) {
                      return _emptyState();
                    }
                    return Column(
                      children: [for (final e in list) _card(e)],
                    );
                  },
                ),
              const SizedBox(height: 14),
              SizedBox(
                width: double.infinity,
                height: 48,
                child: FilledButton(
                  style: FilledButton.styleFrom(
                    backgroundColor: AppColors.navy,
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(13)),
                  ),
                  onPressed: widget.onExplore,
                  child: Text('Explore classes', style: AppText.button),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}