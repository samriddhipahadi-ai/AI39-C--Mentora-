import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

import '../../models/teacher_class.dart';
import '../../services/class_approval_service.dart';
import '../../services/class_changes.dart';
import '../../services/class_manage_service.dart';
import '../../services/class_repository.dart';
import '../../services/payment_service.dart';
import '../../theme/app_colors.dart';
import '../../theme/app_text_styles.dart';
import '../../utils/date_helpers.dart';
import '../widgets/empty_state.dart';
import '../widgets/section_card.dart';
import 'widgets/class_edit_dialog.dart';
import 'widgets/page_header.dart';
import 'widgets/payment_status_section.dart';

enum _ClassAction { edit, submit, delete }

class TeacherClassesPage extends StatefulWidget {
  const TeacherClassesPage({
    super.key,
    required this.onNewClass,
    this.repository,
    this.paymentService,
    this.manageService,
    this.approvalService,
  });

  final VoidCallback onNewClass;
  final ClassRepository? repository;
  final PaymentService? paymentService;
  final ClassManageService? manageService;
  final ClassApprovalService? approvalService;

  @override
  State<TeacherClassesPage> createState() => _TeacherClassesPageState();
}

class _TeacherClassesPageState extends State<TeacherClassesPage> {
  late final ClassRepository _repository =
      widget.repository ?? ClassRepository.instance;
  late final PaymentService _payments =
      widget.paymentService ?? PaymentService();
  late final ClassManageService _manage =
      widget.manageService ?? ClassManageService();
  late final ClassApprovalService _approval =
      widget.approvalService ?? ClassApprovalService();

  List<TeacherClass> _classes = [];
  PaymentOverview? _overview;
  bool _paymentsFailed = false;
  bool _loading = true;
  String? _error;
  String? _filter;

  @override
  void initState() {
    super.initState();
    // Reload when a class is created, edited or deleted anywhere in the app.
    ClassChanges.version.addListener(_load);
    _load();
  }

  @override
  void dispose() {
    ClassChanges.version.removeListener(_load);
    super.dispose();
  }

  String? _teacherId() {
    try {
      return FirebaseAuth.instance.currentUser?.uid;
    } catch (_) {
      return null;
    }
  }

  String _teacherName() {
    try {
      return FirebaseAuth.instance.currentUser?.displayName ?? '';
    } catch (_) {
      return '';
    }
  }

  Future<void> _load() async {
    final uid = _teacherId();
    if (uid == null) {
      if (!mounted) return;
      setState(() {
        _loading = false;
        _error = 'Please sign in again.';
      });
      return;
    }

    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final classes = await _repository.fetchFor(uid);

      // A problem with payments should not hide the classes.
      PaymentOverview? overview;
      var paymentsFailed = false;
      try {
        overview = await _payments.load(uid);
      } catch (_) {
        paymentsFailed = true;
      }

      if (!mounted) return;
      setState(() {
        _classes = classes;
        _overview = overview;
        _paymentsFailed = paymentsFailed;
        _loading = false;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _loading = false;
        _error =
        'Could not load your classes. Check your internet connection and try again.';
      });
    }
  }

  void _later(String what) {
    _toast('$what will be added in a later sprint.');
  }

  void _toast(String message) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message)));
  }

  Widget _outlined(String label, IconData icon) {
    return SizedBox(
      width: double.infinity,
      height: 48,
      child: OutlinedButton.icon(
        style: OutlinedButton.styleFrom(
          foregroundColor: AppColors.navy,
          side: const BorderSide(color: AppColors.border),
          shape:
          RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        ),
        onPressed: () => _later(label),
        icon: Icon(icon, size: 18),
        label: Text(label, style: AppText.button),
      ),
    );
  }

  Future<void> _edit(TeacherClass c) async {
    final saved = await showClassEditDialog(context, item: c, service: _manage);
    if (saved == true && mounted) {
      _toast('Class updated');
      ClassChanges.notify();
    }
  }

  Future<void> _submit(TeacherClass c) async {
    final yes = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Submit for approval?'),
        content: Text(
            '"${c.title}" will be sent to the admin. Students can see it once it is approved.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            style: FilledButton.styleFrom(backgroundColor: AppColors.navy),
            onPressed: () => Navigator.of(ctx).pop(true),
            child: const Text('Submit'),
          ),
        ],
      ),
    );
    if (yes != true) return;

    try {
      await _approval.submitForApproval(c.id, _teacherName());
      if (!mounted) return;
      _toast('Sent to admin for approval');
      ClassChanges.notify();
    } catch (_) {
      if (mounted) _toast('Could not submit the class. Please try again.');
    }
  }

  Future<void> _delete(TeacherClass c) async {
    final yes = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Delete this class?'),
        content: Text(
            '"${c.title}" and all of its scheduled sessions will be deleted. This cannot be undone.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: const Text('Keep'),
          ),
          FilledButton(
            style: FilledButton.styleFrom(backgroundColor: AppColors.navy),
            onPressed: () => Navigator.of(ctx).pop(true),
            child: const Text('Delete'),
          ),
        ],
      ),
    );
    if (yes != true) return;

    try {
      await _manage.delete(c);
      if (!mounted) return;
      _toast('Class deleted');
      ClassChanges.notify();
    } catch (_) {
      if (mounted) _toast('Could not delete the class. Please try again.');
    }
  }

  String _statusLabel(String status) {
    if (status == TeacherClass.draft) return 'Draft';
    if (status == 'pending') return 'Pending approval';
    if (status == 'approved') return 'Approved';
    if (status == 'rejected') return 'Rejected';
    return 'Published';
  }

  Color _statusBackground(String status) {
    if (status == TeacherClass.draft || status == 'pending') {
      return AppColors.tint;
    }
    if (status == 'rejected') return Colors.red.shade50;
    return AppColors.successTint;
  }

  Color _statusColor(String status) {
    if (status == TeacherClass.draft || status == 'pending') {
      return AppColors.accent;
    }
    if (status == 'rejected') return Colors.red.shade700;
    return AppColors.success;
  }

  Widget _classCard(TeacherClass c) {
    final start = c.startsAt;
    final when = start == null
        ? 'No date set'
        : '${DateHelpers.longDate(start)} · ${TimeOfDay.fromDateTime(start).format(context)}';
    final canSubmit = c.status == TeacherClass.draft || c.status == 'rejected';

    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.border),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (c.subject.isNotEmpty)
                  Text(c.subject.toUpperCase(), style: AppText.eyebrow),
                const SizedBox(height: 4),
                Text(c.title, style: AppText.cardTitle.copyWith(fontSize: 15)),
                const SizedBox(height: 2),
                Text(
                  '${c.classType} · ${c.mode} · Rs. ${c.price} · ${c.durationMinutes} min',
                  style: AppText.small,
                ),
                Text(when, style: AppText.small),
                const SizedBox(height: 6),
                Container(
                  padding:
                  const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
                  decoration: BoxDecoration(
                    color: _statusBackground(c.status),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Text(
                    _statusLabel(c.status),
                    style: AppText.chip.copyWith(color: _statusColor(c.status)),
                  ),
                ),
              ],
            ),
          ),
          PopupMenuButton<_ClassAction>(
            icon: const Icon(Icons.more_vert, color: AppColors.navy),
            onSelected: (action) {
              if (action == _ClassAction.edit) {
                _edit(c);
              } else if (action == _ClassAction.submit) {
                _submit(c);
              } else {
                _delete(c);
              }
            },
            itemBuilder: (_) => [
              const PopupMenuItem(value: _ClassAction.edit, child: Text('Edit')),
              if (canSubmit)
                const PopupMenuItem(
                  value: _ClassAction.submit,
                  child: Text('Submit for approval'),
                ),
              const PopupMenuItem(
                  value: _ClassAction.delete, child: Text('Delete')),
            ],
          ),
        ],
      ),
    );
  }

  List<Widget> _classList() {
    if (_loading && _classes.isEmpty && _error == null) {
      return [
        const Padding(
          padding: EdgeInsets.symmetric(vertical: 24),
          child: Center(child: CircularProgressIndicator(color: AppColors.navy)),
        ),
      ];
    }
    if (_error != null && _classes.isEmpty) {
      return [
        EmptyState(title: 'Could not load classes', message: _error!),
        const SizedBox(height: 12),
        OutlinedButton(onPressed: _load, child: const Text('Try again')),
      ];
    }
    if (_classes.isEmpty) {
      return [
        const EmptyState(
          title: 'No classes yet',
          message: 'Tap "New class" to create your first class.',
        ),
      ];
    }
    return [for (final c in _classes) _classCard(c)];
  }

  @override
  Widget build(BuildContext context) {
    return RefreshIndicator(
      onRefresh: _load,
      child: ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
        children: [
          const PageHeader(
            eyebrow: 'Teaching',
            title: 'Classes & notes.',
            subtitle:
            'Create and schedule classes, see every enrolled student and share notes.',
          ),
          _outlined('Material', Icons.add),
          const SizedBox(height: 10),
          _outlined('Note', Icons.add),
          const SizedBox(height: 10),
          SizedBox(
            width: double.infinity,
            height: 48,
            child: FilledButton.icon(
              style: FilledButton.styleFrom(
                backgroundColor: AppColors.navy,
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12)),
              ),
              onPressed: widget.onNewClass,
              icon: const Icon(Icons.add, size: 18),
              label: Text('New class', style: AppText.button),
            ),
          ),
          const SizedBox(height: 16),
          SectionCard(
            eyebrow: 'Your classes',
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: _classList(),
            ),
          ),
          PaymentStatusSection(
            overview: _overview,
            failed: _paymentsFailed,
            filter: _filter,
            onFilter: (value) => setState(() => _filter = value),
          ),
          const SectionCard(
            eyebrow: 'Shared resources',
            title: 'Class notes',
            child: EmptyState(
              title: 'No notes yet',
              message: 'Add the first note for one of your classes.',
            ),
          ),
        ],
      ),
    );
  }
}