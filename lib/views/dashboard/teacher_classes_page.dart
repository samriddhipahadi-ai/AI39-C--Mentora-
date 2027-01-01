import 'package:flutter/material.dart';

import '../../models/classwork.dart';
import '../../services/classwork_repository.dart';
import '../../theme/app_colors.dart';
import '../../theme/app_text_styles.dart';
import '../widgets/empty_state.dart';
import '../widgets/section_card.dart';
import '../dashboard/create_quiz_page.dart';
import 'widgets/assignment_form.dart';
import 'widgets/class_picker.dart';
import 'widgets/material_form.dart';
import 'widgets/page_header.dart';
import 'widgets/teacher_progress.dart';

enum _Panel { none, material, assignment }

/// Teacher "Classes" tab. [onNewClass] opens the Create tab.
class TeacherClassesPage extends StatefulWidget {
  const TeacherClassesPage({super.key, required this.onNewClass});

  final VoidCallback onNewClass;

  @override
  State<TeacherClassesPage> createState() => _TeacherClassesPageState();
}

class _TeacherClassesPageState extends State<TeacherClassesPage> {
  final _repo = ClassworkRepository.instance;
  _Panel _panel = _Panel.none;
  List<ClassRoom> _classes = [];
  List<MaterialItem> _materials = [];
  List<Assignment> _assignments = [];
  List<Quiz> _quizzes = [];
  List<QuizAttempt> _attempts = [];

  @override
  void initState() {
    super.initState();
    _repo.changes.addListener(_load);
    _load();
  }

  @override
  void dispose() {
    _repo.changes.removeListener(_load);
    super.dispose();
  }

  Future<void> _load() async {
    try {
      final classes = await _repo.myClasses();
      final materials = await _repo.myMaterials();
      final assignments = await _repo.myAssignments();
      final quizzes = await _repo.myQuizzes();
      final attempts = await _repo.classAttempts();
      if (!mounted) return;
      setState(() {
        _classes = classes;
        _materials = materials;
        _assignments = assignments;
        _quizzes = quizzes;
        _attempts = attempts;
      });
    } catch (e) {
      debugPrint('Could not load classwork: $e');
      if (!mounted) return;
      ScaffoldMessenger.of(context)
          .showSnackBar(const SnackBar(content: Text('Could not load your classes.')));
    }
  }

  Widget _toggle(String label, _Panel panel) {
    final open = _panel == panel;
    return SizedBox(
      width: double.infinity,
      height: 48,
      child: OutlinedButton.icon(
        style: OutlinedButton.styleFrom(
          foregroundColor: AppColors.navy,
          side: BorderSide(
              color: open ? AppColors.navy : AppColors.border, width: open ? 2 : 1),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        ),
        onPressed: () => setState(() => _panel = open ? _Panel.none : panel),
        icon: const Icon(Icons.add, size: 18),
        label: Text(label, style: AppText.button),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        // Not a ListView, so forms keep their text while scrolling.
        SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 90),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const PageHeader(
                eyebrow: 'Teaching',
                title: 'Classes & notes.',
                subtitle:
                'Create and schedule classes, see every enrolled student and share notes.',
              ),
              _toggle('Material', _Panel.material),
              const SizedBox(height: 10),
              _toggle('Create Assignment', _Panel.assignment),
              const SizedBox(height: 10),
              navyButton('+  New class', widget.onNewClass),
              const SizedBox(height: 16),
              if (_panel == _Panel.material) MaterialForm(classes: _classes),
              if (_panel == _Panel.assignment) AssignmentForm(classes: _classes),
              if (_classes.isEmpty)
                const SectionCard(
                  child: EmptyState(
                      title: 'No classes yet', message: 'Tap New class to create one.'),
                ),
              for (final c in _classes) SectionCard(title: c.title, child: const SizedBox()),
              SectionCard(
                eyebrow: 'Shared resources',
                title: 'Materials and assignments',
                child: Column(
                  children: [
                    if (_materials.isEmpty && _assignments.isEmpty)
                      Text('Nothing shared yet.', style: AppText.body),
                    for (final m in _materials)
                      ListTile(
                        contentPadding: EdgeInsets.zero,
                        leading: const Icon(Icons.description_outlined),
                        title: Text(m.title),
                        subtitle: Text('${m.classTitle} · ${m.fileName}'),
                      ),
                    for (final a in _assignments)
                      ListTile(
                        contentPadding: EdgeInsets.zero,
                        leading: const Icon(Icons.assignment_outlined),
                        title: Text(a.title),
                        subtitle: Text('${a.classTitle}\n${a.note}'),
                      ),
                  ],
                ),
              ),
              TeacherProgress(
                classes: _classes,
                quizzes: _quizzes,
                attempts: _attempts,
                onRefresh: _load,
              ),
            ],
          ),
        ),
        Positioned(
          right: 20,
          bottom: 16,
          child: FloatingActionButton.extended(
            heroTag: 'createQuiz',
            backgroundColor: AppColors.navy,
            foregroundColor: Colors.white,
            onPressed: () => showDialog(
              context: context,
              builder: (_) => CreateQuizDialog(classes: _classes),
            ),
            icon: const Icon(Icons.add),
            label: const Text('Create quiz'),
          ),
        ),
      ],
    );
  }
}