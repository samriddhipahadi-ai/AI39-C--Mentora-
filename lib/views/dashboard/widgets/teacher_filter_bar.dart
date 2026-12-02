import 'package:flutter/material.dart';

import '../../../models/academic_levels.dart';
import '../../../models/teacher_options.dart';
import '../../../theme/app_text_styles.dart';

/// Subject dropdown and academic level chips (story 3.3).
///
/// It does not filter anything itself. It tells the page what the student
/// picked through [onChanged], and the page passes those two values to
/// TeacherSearch.apply. null means "all".
class TeacherFilterBar extends StatelessWidget {
  const TeacherFilterBar({
    super.key,
    required this.subject,
    required this.level,
    required this.onChanged,
  });

  final String? subject;
  final String? level;
  final void Function(String? subject, String? level) onChanged;

  bool get _active => subject != null || level != null;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        DropdownButtonFormField<String?>(
          // A new key rebuilds the dropdown when "Clear filters" resets it.
          key: ValueKey(subject),
          initialValue: subject,
          isExpanded: true,
          items: [
            const DropdownMenuItem<String?>(
              value: null,
              child: Text('All subjects'),
            ),
            for (final s in TeacherOptions.subjects)
              DropdownMenuItem<String?>(value: s, child: Text(s)),
          ],
          onChanged: (value) => onChanged(value, level),
        ),
        const SizedBox(height: 12),
        Text('ACADEMIC LEVEL', style: AppText.eyebrow),
        const SizedBox(height: 8),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            ChoiceChip(
              label: const Text('All levels'),
              selected: level == null,
              onSelected: (_) => onChanged(subject, null),
            ),
            for (final l in AcademicLevels.all)
              ChoiceChip(
                label: Text(l),
                selected: level == l,
                onSelected: (_) => onChanged(subject, l),
              ),
          ],
        ),
        if (_active)
          Align(
            alignment: Alignment.centerLeft,
            child: TextButton(
              onPressed: () => onChanged(null, null),
              child: Text('Clear filters', style: AppText.link),
            ),
          ),
      ],
    );
  }
}