import 'package:flutter/material.dart';

import '../../../models/classwork.dart';
import '../../../theme/app_colors.dart';
import '../../../theme/app_text_styles.dart';

class ClassPicker extends StatelessWidget {
  const ClassPicker({super.key, required this.classes, required this.value, required this.onChanged});

  final List<ClassRoom> classes;
  final String? value;
  final ValueChanged<String?> onChanged;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('Class', style: AppText.bodyDark),
        const SizedBox(height: 8),
        DropdownButtonFormField<String>(
          initialValue: value,
          isExpanded: true,
          hint: Text(classes.isEmpty ? 'Create a class first' : 'Choose your class'),
          items: [
            for (final c in classes) DropdownMenuItem(value: c.id, child: Text(c.title)),
          ],
          onChanged: onChanged,
          validator: (v) => v == null ? 'Choose a class' : null,
        ),
      ],
    );
  }
}

/// The wide navy button used by the Sprint 7 screens.
Widget navyButton(String label, VoidCallback? onPressed) {
  return SizedBox(
    width: double.infinity,
    height: 50,
    child: FilledButton(
      style: FilledButton.styleFrom(
        backgroundColor: AppColors.navy,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(13)),
      ),
      onPressed: onPressed,
      child: Text(label, style: AppText.button),
    ),
  );
}