import 'package:flutter/material.dart';

import '../../models/teacher.dart';
import '../../services/profile_store.dart';
import '../../services/recommendation_service.dart';
import '../../services/teacher_repository.dart';
import '../../theme/app_colors.dart';
import '../../theme/app_text_styles.dart';
import '../../utils/date_helpers.dart';
import '../../utils/home_summary.dart';
import '../widgets/empty_state.dart';
import '../widgets/section_card.dart';
import 'demo_data.dart';
import 'widgets/calendar_card.dart';
import 'widgets/learning_profile_card.dart';
import 'widgets/list_tiles.dart';
import 'widgets/mentora_banner.dart';
import 'widgets/section_header.dart';
import 'widgets/stat_card.dart';

/// Student "Home" tab (Figma: "Good evening, ...").
/// [onGoTo] switches the bottom navigation tab:
/// 1 = Discover, 2 = My Classes, 4 = Profile.
class StudentHomePage extends StatefulWidget {
  const StudentHomePage({super.key, required this.onGoTo});

  final ValueChanged<int> onGoTo;

  @override
  State<StudentHomePage> createState() => _StudentHomePageState();
}

class _StudentHomePageState extends State<StudentHomePage> {
  List<Teacher> _teachers = [];
  bool _loading = true;
  bool _failed = false;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() {
      _loading = true;
      _failed = false;
    });
    try {
      final list = await TeacherRepository.instance.fetchTeachers();
      if (!mounted) return;
      setState(() {
        _teachers = list;
        _loading = false;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _loading = false;
        _failed = true;
      });
    }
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

  /// The "Recommended teachers" list: teachers that match the student's
  /// subjects and level, or the best rated ones when nothing matches.
  List<Widget> _teacherSection() {
    if (_loading) {
      return [
        const Padding(
          padding: EdgeInsets.symmetric(vertical: 24),
          child: Center(
            child: CircularProgressIndicator(color: AppColors.navy),
          ),
        ),
      ];
    }
    if (_failed) {
      return [
        const EmptyState(
          title: 'Could not load teachers',
          message: 'Check your internet connection and try again.',
        ),
        const SizedBox(height: 12),
        OutlinedButton(onPressed: _load, child: const Text('Try again')),
      ];
    }
    final profile = ProfileStore.instance.current;
    var top = profile == null
        ? <Teacher>[]
        : RecommendationService.recommend(profile, _teachers);
    // Nothing matches yet, so show the best rated teachers instead.
    if (top.isEmpty) top = HomeSummary.topRated(_teachers);
    if (top.isEmpty) {
      return [
        const EmptyState(
          title: 'No teachers yet',
          message: 'Approved teachers will appear here.',
        ),
      ];
    }
    return [
      for (final t in top)
        TeacherTile(teacher: t, onTap: () => widget.onGoTo(1)),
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
        final summary = HomeSummary.from(profile, _teachers);

        // Pull down to load the teachers again.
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
              const SizedBox(height: 8),
              Text(
                  'Your classes, notes and teachers are all ready in one place.',
                  style: AppText.body),
              const SizedBox(height: 16),
              SizedBox(
                height: 50,
                child: FilledButton.icon(
                  style: FilledButton.styleFrom(
                    backgroundColor: AppColors.navy,
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(13)),
                  ),
                  onPressed: () => widget.onGoTo(2),
                  icon: const Icon(Icons.school_outlined, size: 18),
                  label: Text('Continue learning', style: AppText.button),
                ),
              ),
              const SizedBox(height: 16),
              _statRow(
                StatCard(
                  icon: Icons.menu_book_outlined,
                  label: 'Your subjects',
                  value: '${summary.subjectCount}',
                  caption: 'In your profile',
                ),
                StatCard(
                  icon: Icons.person_outline,
                  label: 'Teachers',
                  value: (_loading || _failed) ? '-' : '${summary.teacherCount}',
                  caption: 'Available on Mentora',
                ),
              ),
              _statRow(
                StatCard(
                  icon: Icons.school_outlined,
                  label: 'Your level',
                  value: summary.level,
                  caption: profile.educationSystem,
                ),
                const StatCard(
                  icon: Icons.calendar_today_outlined,
                  label: 'Enrolled classes',
                  value: '0',
                  caption: 'Managed by Mentora Admin',
                ),
              ),
              LearningProfileCard(
                profile: profile,
                onEdit: () => widget.onGoTo(4),
              ),
              const SizedBox(height: 4),
              MentoraBanner(
                chip: 'Student space',
                title: 'Learn better, together.',
                message:
                'Mentora connects students and teachers directly for focused, personal learning.',
                buttonLabel: 'View approved pricing',
                onPressed: () => ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                      content:
                      Text('Pricing will be added in a later sprint.')),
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
                          child: Text('No classes assigned yet',
                              style: AppText.sectionTitle),
                        ),
                        TextButton(
                          onPressed: () => widget.onGoTo(2),
                          child: Text('Open learning ›', style: AppText.link),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    const EmptyState(
                      title: 'Your class list is ready for enrolment',
                      message:
                      'Mentora Admin assigns teachers and students to approved classes.',
                    ),
                  ],
                ),
              ),
              CalendarCard(today: now),
              SectionCard(
                title: 'Latest notes',
                child: Text('Teacher notes will appear here.',
                    style: AppText.body),
              ),
              SectionHeader(
                eyebrow: 'Personalised for you',
                title: 'Recommended teachers',
                actionLabel: 'Explore all',
                onAction: () => widget.onGoTo(1),
              ),
              const SizedBox(height: 10),
              ..._teacherSection(),
              const SizedBox(height: 14),
              SectionHeader(
                eyebrow: 'Based on your subjects',
                title: 'Classes you may like',
                actionLabel: 'View catalogue',
                onAction: () => widget.onGoTo(1),
              ),
              const SizedBox(height: 10),
              for (final item in demoClasses) ClassTile(item: item),
            ],
          ),
        );
      },
    );
  }
}