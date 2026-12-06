import 'package:flutter/material.dart';

import '../../models/teacher.dart';
import '../../models/teacher_options.dart';
import '../../services/teacher_repository.dart';
import '../../theme/app_colors.dart';
import '../../theme/app_text_styles.dart';
import '../../utils/teacher_search.dart';
import '../../utils/teacher_sort.dart';
import '../widgets/empty_state.dart';
import 'demo_data.dart';
import 'widgets/list_tiles.dart';
import 'widgets/page_header.dart';
import 'widgets/teacher_detail_sheet.dart';

/// Student "Discover" tab: search, sort and open real teachers from Firebase.
class DiscoverPage extends StatefulWidget {
  const DiscoverPage({super.key});

  @override
  State<DiscoverPage> createState() => _DiscoverPageState();
}

class _DiscoverPageState extends State<DiscoverPage> {
  static const _allSubjects = 'All subjects';
  static const _subjects = [_allSubjects, ...TeacherOptions.subjects];

  final _search = TextEditingController();
  String _subject = _allSubjects;
  TeacherSort _sort = TeacherSort.topRated;
  bool _showTeachers = true;

  List<Teacher> _teachers = [];
  bool _loading = true;
  bool _failed = false;

  @override
  void initState() {
    super.initState();
    _load();
  }

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  /// Empties the search box and both filters.
  void _clearAll() {
    _search.clear();
    setState(() {
      _subject = _allSubjects;
    });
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

  String? get _subjectOrNull => _subject == _allSubjects ? null : _subject;

  /// Classes are still demo data, so they are filtered here.
  bool _classMatches(DemoClass c) {
    final query = _search.text.trim().toLowerCase();
    final subjectOk = _subjectOrNull == null || _subject == c.subject;
    final textOk =
        query.isEmpty || '${c.title} ${c.detail}'.toLowerCase().contains(query);
    return subjectOk && textOk;
  }

  Widget _tab(String label, bool selected, VoidCallback onTap) {
    return Expanded(
      child: InkWell(
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 12),
          decoration: BoxDecoration(
            border: Border(
              bottom: BorderSide(
                color: selected ? AppColors.navy : AppColors.border,
                width: 2,
              ),
            ),
          ),
          child: Text(
            label,
            textAlign: TextAlign.center,
            style: AppText.link
                .copyWith(color: selected ? AppColors.navy : AppColors.label),
          ),
        ),
      ),
    );
  }

  Widget _sortChips() {
    return Wrap(
      spacing: 8,
      children: [
        for (final option in TeacherSort.values)
          ChoiceChip(
            label: Text(option.label),
            selected: _sort == option,
            onSelected: (_) => setState(() => _sort = option),
          ),
      ],
    );
  }

  List<Widget> _teacherResults() {
    if (_loading) {
      return [
        const Padding(
          padding: EdgeInsets.symmetric(vertical: 40),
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

    final found = TeacherSearch.apply(
      _teachers,
      query: _search.text,
      subject: _subjectOrNull,
    );
    if (found.isEmpty) {
      final filtered = _subject != _allSubjects ||
          _search.text.trim().isNotEmpty;
      return [
        const EmptyState(
          title: 'No teachers found',
          message: 'Try a different name, subject or level.',
        ),
        if (filtered) ...[
          const SizedBox(height: 12),
          OutlinedButton(
            onPressed: _clearAll,
            child: const Text('Reset search and filters'),
          ),
        ],
      ];
    }

    final results = TeacherSorter.apply(found, _sort);
    return [
      _sortChips(),
      const SizedBox(height: 8),
      Text(
        '${results.length} teacher${results.length == 1 ? '' : 's'} found',
        style: AppText.small,
      ),
      const SizedBox(height: 12),
      for (final t in results)
        TeacherTile(teacher: t, onTap: () => showTeacherDetail(context, t)),
    ];
  }

  List<Widget> _classResults() {
    final classes = [
      for (final c in demoClasses)
        if (_classMatches(c)) c,
    ];
    if (classes.isEmpty) {
      return [
        const EmptyState(
          title: 'No classes found',
          message: 'Published classes will appear here.',
        ),
      ];
    }
    return [for (final c in classes) ClassTile(item: c)];
  }

  @override
  Widget build(BuildContext context) {
    // Pull down to load the teachers again.
    return RefreshIndicator(
      onRefresh: _load,
      child: ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
        children: [
          const PageHeader(
            eyebrow: 'Find the right mentor',
            title: 'Learn your way.',
            subtitle:
            'Discover approved teachers and published classes matched to your education system, stream and subjects.',
            centered: true,
          ),
          TextField(
            controller: _search,
            onChanged: (_) => setState(() {}),
            decoration: const InputDecoration(
              prefixIcon: Icon(Icons.search),
              hintText: 'Search teachers, classes or subjects',
            ),
          ),
          const SizedBox(height: 12),
          DropdownButtonFormField<String>(
            initialValue: _subject,
            isExpanded: true,
            items: [
              for (final s in _subjects)
                DropdownMenuItem(value: s, child: Text(s)),
            ],
            onChanged: (v) => setState(() => _subject = v ?? _allSubjects),
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              _tab('Teachers', _showTeachers,
                      () => setState(() => _showTeachers = true)),
              _tab('Classes', !_showTeachers,
                      () => setState(() => _showTeachers = false)),
            ],
          ),
          const SizedBox(height: 16),
          ..._showTeachers ? _teacherResults() : _classResults(),
        ],
      ),
    );
  }
}