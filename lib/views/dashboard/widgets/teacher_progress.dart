import 'package:flutter/material.dart';

import '../../../models/classwork.dart';
import '../../../theme/app_text_styles.dart';
import '../../widgets/section_card.dart';
import 'class_picker.dart';

class TeacherProgress extends StatefulWidget {
  const TeacherProgress({
    super.key,
    required this.classes,
    required this.quizzes,
    required this.attempts,
    required this.onRefresh,
  });

  final List<ClassRoom> classes;
  final List<Quiz> quizzes;
  final List<QuizAttempt> attempts;
  final VoidCallback onRefresh;

  @override
  State<TeacherProgress> createState() => _TeacherProgressState();
}

class _TeacherProgressState extends State<TeacherProgress> {
  String? _classId;

  Widget _stat(String label, String value) => SectionCard(
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: AppText.body),
        Text(value, style: AppText.sectionTitle),
      ],
    ),
  );

  String _average(List<QuizAttempt> list) => list.isEmpty
      ? '—'
      : '${(list.fold<double>(0, (s, a) => s + a.percent) / list.length).round()}%';

  @override
  Widget build(BuildContext context) {
    final classId =
        _classId ?? (widget.classes.isEmpty ? null : widget.classes.first.id);
    final quizCount = widget.quizzes.where((q) => q.classId == classId).length;
    final attempts = widget.attempts.where((a) => a.classId == classId).toList();
    final students = <String, List<QuizAttempt>>{};
    for (final a in attempts) {
      students.putIfAbsent(a.studentId, () => []).add(a);
    }
    final possible = quizCount * students.length;
    final completion =
    possible == 0 ? '—' : '${(attempts.length * 100 / possible).round()}%';

    return Column(
      children: [
        SectionCard(
          eyebrow: 'Teacher workspace',
          title: 'Quizzes & student progress',
          subtitle: 'Track class completion and individual quiz scores.',
          child: OutlinedButton(
              onPressed: widget.onRefresh, child: const Text('Refresh results')),
        ),
        SectionCard(
          child: ClassPicker(
            classes: widget.classes,
            value: classId,
            onChanged: (v) => setState(() => _classId = v),
          ),
        ),
        _stat('Published quizzes', '$quizCount'),
        _stat('Completion (students who started)', completion),
        _stat('Average score', _average(attempts)),
        SectionCard(
          title: 'Student progress',
          child: Column(
            children: [
              if (students.isEmpty)
                Text('No submissions in this class yet.', style: AppText.body),
              for (final list in students.values)
                ListTile(
                  contentPadding: EdgeInsets.zero,
                  title: Text(list.first.studentName),
                  subtitle: Text('${list.length}/$quizCount quizzes'),
                  trailing: Text(_average(list), style: AppText.cardTitle),
                ),
            ],
          ),
        ),
      ],
    );
  }
}