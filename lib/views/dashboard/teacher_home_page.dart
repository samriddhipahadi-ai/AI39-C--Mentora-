import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

import '../../services/class_changes.dart';
import '../../services/profile_store.dart';
import '../../services/teacher_dashboard_service.dart';
import '../../theme/app_colors.dart';
import '../../theme/app_text_styles.dart';
import '../../utils/dashboard_summary.dart';
import '../../utils/date_helpers.dart';
import '../widgets/empty_state.dart';
import '../widgets/section_card.dart';
import 'manage_schedules_page.dart';
import 'widgets/calendar_card.dart';
import 'widgets/mentora_banner.dart';
import 'widgets/session_tile.dart';
import 'widgets/stat_card.dart';

/// Teacher "Home" tab (Figma: "Continue teaching."), story 4.1.
/// Now shows real numbers and sessions from Firestore.
/// [onGoTo] switches the bottom navigation tab: 1 = Classes, 2 = Create.
class TeacherHomePage extends StatefulWidget {
  const TeacherHomePage({super.key, required this.onGoTo, this.service});

  final ValueChanged<int> onGoTo;
  final TeacherDashboardService? service;

  @override
  State<TeacherHomePage> createState() => _TeacherHomePageState();
}

class _TeacherHomePageState extends State<TeacherHomePage> {
  late final TeacherDashboardService _service =
      widget.service ?? TeacherDashboardService();

  DashboardSummary? _summary;
  bool _loading = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    // Reload when a class is created, edited or deleted.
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
      final summary = await _service.load(uid);
      if (!mounted) return;
      setState(() {
        _summary = summary;
        _loading = false;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _loading = false;
        _error =
        'Check your internet connection and try again.';
      });
    }
  }

  Future<void> _openSchedules() async {
    await Navigator.of(context).push(
      MaterialPageRoute<void>(builder: (_) => const ManageSchedulesPage()),
    );
    // Sessions may have changed, so refresh the numbers.
    if (mounted) _load();
  }

  /// Two stat cards side by side, both the same height.
  Widget _statRow(Widget left, Widget right) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: IntrinsicHeight(
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Expanded(child: left),
            const SizedBox(width: 12),
            Expanded(child: right),
          ],
        ),
      ),
    );
  }

  List<Widget> _dashboard(DateTime now) {
    final summary = _summary;

    if (summary == null) {
      if (_loading) {
        return [
          const Padding(
            padding: EdgeInsets.symmetric(vertical: 32),
            child:
            Center(child: CircularProgressIndicator(color: AppColors.navy)),
          ),
        ];
      }
      return [
        EmptyState(
          title: 'Could not load your dashboard',
          message: _error ?? 'Please try again.',
        ),
        const SizedBox(height: 12),
        OutlinedButton(onPressed: _load, child: const Text('Try again')),
        const SizedBox(height: 16),
      ];
    }

    final next = summary.nextSession;

    return [
      _statRow(
        StatCard(
          icon: Icons.menu_book_outlined,
          label: 'Your classes',
          value: '${summary.totalClasses}',
          caption: 'Created by you',
        ),
        StatCard(
          icon: Icons.event_available_outlined,
          label: 'Upcoming sessions',
          value: '${summary.upcomingSessions}',
          caption: 'Still to teach',
        ),
      ),
      _statRow(
        StatCard(
          icon: Icons.today_outlined,
          label: "Today's sessions",
          value: '${summary.todaySessions}',
          caption: DateHelpers.longDate(now),
        ),
        StatCard(
          icon: Icons.schedule_outlined,
          label: 'Next session',
          value: next == null
              ? '-'
              : TimeOfDay.fromDateTime(next.startAt).format(context),
          caption: next == null
              ? 'Nothing scheduled'
              : DateHelpers.longDate(next.startAt),
        ),
      ),
      SectionCard(
        eyebrow: 'Your space',
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text("Today's sessions",
                      style: AppText.sectionTitle),
                ),
                TextButton(
                  onPressed: _openSchedules,
                  child: Text('Manage schedule ›', style: AppText.link),
                ),
              ],
            ),
            const SizedBox(height: 12),
            if (summary.todayList.isEmpty)
              const EmptyState(
                title: 'No sessions today',
                message: 'Add a session from Manage schedule.',
              )
            else
              for (final s in summary.todayList) SessionTile(session: s),
          ],
        ),
      ),
      SectionCard(
        eyebrow: 'Your classes',
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text('Latest classes', style: AppText.sectionTitle),
                ),
                TextButton(
                  onPressed: () => widget.onGoTo(1),
                  child: Text('Open classes ›', style: AppText.link),
                ),
              ],
            ),
            const SizedBox(height: 12),
            if (summary.recentClasses.isEmpty)
              const EmptyState(
                title: 'No classes yet',
                message: 'Open the Create tab to make your first class.',
              )
            else
              for (final c in summary.recentClasses)
                _ClassRow(title: c.title, subject: c.subject),
          ],
        ),
      ),
    ];
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: ProfileStore.instance,
      builder: (context, _) {
        final profile = ProfileStore.instance.current;
        if (profile == null) return const SizedBox.shrink();

        final now = DateTime.now();
        final name = profile.name.trim();
        final firstName = name.isEmpty ? 'there' : name.split(' ').first;

        // Pull down to load everything again.
        return RefreshIndicator(
          onRefresh: _load,
          child: ListView(
            physics: const AlwaysScrollableScrollPhysics(),
            padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
            children: [
              Text(DateHelpers.longDate(now).toUpperCase(),
                  style: AppText.eyebrow),
              const SizedBox(height: 8),
              Text('${DateHelpers.greeting(now)}, $firstName.',
                  style: AppText.greeting,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis),
              const SizedBox(height: 16),
              MentoraBanner(
                chip: 'Teacher space',
                title: 'Continue teaching.',
                message:
                'Schedule classes, support enrolled students and bring your next lesson live.',
                buttonLabel: 'Continue teaching',
                onPressed: () => widget.onGoTo(1),
              ),
              ..._dashboard(now),
              CalendarCard(today: now),
              SectionCard(
                title: 'Latest notes',
                child: Text('Teacher notes will appear here.',
                    style: AppText.body),
              ),
            ],
          ),
        );
      },
    );
  }
}

/// One row in "Latest classes".
class _ClassRow extends StatelessWidget {
  const _ClassRow({required this.title, required this.subject});

  final String title;
  final String subject;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.border),
      ),
      child: Row(
        children: [
          const Icon(Icons.menu_book_outlined, color: AppColors.accent),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: AppText.cardTitle.copyWith(fontSize: 14)),
                if (subject.isNotEmpty) Text(subject, style: AppText.small),
              ],
            ),
          ),
        ],
      ),
    );
  }
}