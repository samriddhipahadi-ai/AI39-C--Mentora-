import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

import '../../models/class_session.dart';
import '../../models/class_summary.dart';
import '../../services/schedule_service.dart';
import '../../services/teacher_class_lookup.dart';
import '../../theme/app_colors.dart';
import '../../theme/app_text_styles.dart';
import '../widgets/empty_state.dart';
import 'widgets/page_header.dart';
import 'widgets/schedule_form_dialog.dart';
import 'widgets/session_tile.dart';

/// Story 4.4: Manage class schedules.
/// Opened from the "Manage schedule" button on the teacher home page.
class ManageSchedulesPage extends StatefulWidget {
  const ManageSchedulesPage({super.key, this.service, this.classLookup});

  final ScheduleService? service;
  final TeacherClassLookup? classLookup;

  @override
  State<ManageSchedulesPage> createState() => _ManageSchedulesPageState();
}

class _ManageSchedulesPageState extends State<ManageSchedulesPage> {
  late final ScheduleService _service = widget.service ?? ScheduleService();
  late final TeacherClassLookup _classLookup =
      widget.classLookup ?? TeacherClassLookup.instance;

  List<ClassSession> _sessions = [];
  List<ClassSummary> _classes = [];
  bool _loading = true;
  bool _showPast = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    _load();
  }

  String? _teacherId() {
    try {
      return FirebaseAuth.instance.currentUser?.uid;
    } catch (_) {
      return null;
    }
  }

  Future<void> _load() async {
    final uid = _teacherId();
    if (uid == null) {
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
      final sessionsFuture = _service.load(uid);
      final classesFuture = _classLookup.fetchFor(uid);
      final sessions = await sessionsFuture;
      final classes = await classesFuture;
      if (!mounted) return;
      setState(() {
        _sessions = sessions;
        _classes = classes;
        _loading = false;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _loading = false;
        _error =
        'Could not load your schedule. Check your internet connection and try again.';
      });
    }
  }

  /// Upcoming = still scheduled and not finished. Everything else is "past".
  List<ClassSession> _visible() {
    final now = DateTime.now();
    final list = _sessions.where((s) {
      final upcoming = s.isScheduled && s.endAt.isAfter(now);
      return _showPast ? !upcoming : upcoming;
    }).toList();
    list.sort((a, b) => _showPast
        ? b.startAt.compareTo(a.startAt)
        : a.startAt.compareTo(b.startAt));
    return list;
  }

  void _toast(String message) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message)));
  }

  Future<void> _add() async {
    final uid = _teacherId();
    if (uid == null) {
      _toast('Please sign in again.');
      return;
    }
    if (_classes.isEmpty) {
      _toast('Create a class first, then schedule it here.');
      return;
    }
    final saved = await showScheduleForm(
      context,
      teacherId: uid,
      classes: _classes,
      service: _service,
    );
    if (saved == true && mounted) {
      _toast('Session added');
      _load();
    }
  }

  Future<void> _onAction(ClassSession s, SessionAction action) async {
    switch (action) {
      case SessionAction.edit:
        final uid = _teacherId();
        if (uid == null) return;
        final saved = await showScheduleForm(
          context,
          teacherId: uid,
          classes: _classes,
          service: _service,
          existing: s,
        );
        if (saved == true && mounted) {
          _toast('Session updated');
          _load();
        }
      case SessionAction.cancel:
        final yes = await _confirm(
          title: 'Cancel this session?',
          message: '${s.classTitle} will be marked as cancelled.',
          yes: 'Cancel session',
        );
        if (yes) await _run(() => _service.cancel(s), 'Session cancelled');
      case SessionAction.delete:
        final yes = await _confirm(
          title: 'Delete this session?',
          message: 'This cannot be undone.',
          yes: 'Delete',
        );
        if (yes) await _run(() => _service.delete(s.id), 'Session deleted');
    }
  }

  Future<void> _run(Future<void> Function() job, String success) async {
    try {
      await job();
      if (!mounted) return;
      _toast(success);
      await _load();
    } on ScheduleException catch (e) {
      if (mounted) _toast(e.message);
    } catch (_) {
      if (mounted) _toast('Something went wrong. Please try again.');
    }
  }

  Future<bool> _confirm({
    required String title,
    required String message,
    required String yes,
  }) async {
    final result = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(title),
        content: Text(message),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: const Text('Keep'),
          ),
          FilledButton(
            style: FilledButton.styleFrom(backgroundColor: AppColors.navy),
            onPressed: () => Navigator.of(ctx).pop(true),
            child: Text(yes),
          ),
        ],
      ),
    );
    return result ?? false;
  }

  List<Widget> _list() {
    if (_loading && _sessions.isEmpty && _error == null) {
      return [
        const Padding(
          padding: EdgeInsets.symmetric(vertical: 32),
          child: Center(child: CircularProgressIndicator(color: AppColors.navy)),
        ),
      ];
    }
    if (_error != null && _sessions.isEmpty) {
      return [
        EmptyState(title: 'Could not load schedule', message: _error!),
        const SizedBox(height: 12),
        OutlinedButton(onPressed: _load, child: const Text('Try again')),
      ];
    }

    final items = _visible();
    if (items.isEmpty) {
      return [
        EmptyState(
          title: _showPast ? 'Nothing here yet' : 'No upcoming sessions',
          message: _showPast
              ? 'Past and cancelled sessions will appear here.'
              : 'Tap "Add session" to schedule your next class.',
        ),
      ];
    }
    return [
      for (final s in items)
        SessionTile(session: s, onAction: (a) => _onAction(s, a)),
    ];
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.pale,
      appBar: AppBar(
        backgroundColor: AppColors.pale,
        foregroundColor: AppColors.navy,
        elevation: 0,
        scrolledUnderElevation: 0,
        title: Text('Class schedules', style: AppText.cardTitle),
      ),
      floatingActionButton: FloatingActionButton.extended(
        backgroundColor: AppColors.navy,
        foregroundColor: Colors.white,
        onPressed: _add,
        icon: const Icon(Icons.add),
        label: Text('Add session', style: AppText.button),
      ),
      body: RefreshIndicator(
        onRefresh: _load,
        child: ListView(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 96),
          children: [
            const PageHeader(
              eyebrow: 'Teaching',
              title: 'Your schedule.',
              subtitle: 'Add, change and cancel the sessions of your classes.',
            ),
            Wrap(
              spacing: 8,
              children: [
                ChoiceChip(
                  label: const Text('Upcoming'),
                  selected: !_showPast,
                  onSelected: (_) => setState(() => _showPast = false),
                ),
                ChoiceChip(
                  label: const Text('Past & cancelled'),
                  selected: _showPast,
                  onSelected: (_) => setState(() => _showPast = true),
                ),
              ],
            ),
            const SizedBox(height: 16),
            ..._list(),
          ],
        ),
      ),
    );
  }
}