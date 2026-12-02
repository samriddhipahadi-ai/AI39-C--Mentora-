import 'package:flutter/material.dart';

import '../../../models/teacher.dart';
import '../../../theme/app_colors.dart';
import '../../../theme/app_text_styles.dart';

/// Opens a bottom sheet with everything we know about one teacher.
void showTeacherDetail(BuildContext context, Teacher teacher) {
  showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    showDragHandle: true,
    backgroundColor: Colors.white,
    builder: (_) => _TeacherDetailSheet(teacher: teacher),
  );
}

class _TeacherDetailSheet extends StatelessWidget {
  const _TeacherDetailSheet({required this.teacher});

  final Teacher teacher;

  Widget _fact(String label, String value) {
    return Expanded(
      child: Container(
        margin: const EdgeInsets.only(right: 8),
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: AppColors.pale,
          borderRadius: BorderRadius.circular(12),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(label, style: AppText.small),
            const SizedBox(height: 4),
            Text(value, style: AppText.bodyDark),
          ],
        ),
      ),
    );
  }

  Widget _chips(String title, List<String> items) {
    if (items.isEmpty) return const SizedBox.shrink();
    return Padding(
      padding: const EdgeInsets.only(top: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title.toUpperCase(), style: AppText.eyebrow),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final item in items)
                Chip(
                  label: Text(item, style: AppText.chip),
                  backgroundColor: AppColors.tint,
                  side: BorderSide.none,
                ),
            ],
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final price = teacher.pricePerClass > 0
        ? 'Rs. ${teacher.pricePerClass}'
        : 'Contact for pricing';
    final experience = teacher.experienceYears > 0
        ? '${teacher.experienceYears} years'
        : 'Not added';

    return SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(teacher.name, style: AppText.sectionTitle),
            const SizedBox(height: 4),
            Text(teacher.qualification, style: AppText.body),
            const SizedBox(height: 4),
            Text(
              '★ ${teacher.rating.toStringAsFixed(1)} · ${teacher.reviews} reviews',
              style: AppText.small.copyWith(color: AppColors.accent),
            ),
            if (teacher.about.isNotEmpty) ...[
              const SizedBox(height: 12),
              Text(teacher.about, style: AppText.body),
            ],
            const SizedBox(height: 16),
            Row(
              children: [
                _fact('Experience', experience),
                _fact('Price per class', price),
              ],
            ),
            if (teacher.availability.isNotEmpty) ...[
              const SizedBox(height: 8),
              Row(children: [_fact('Availability', teacher.availability)]),
            ],
            _chips('Subjects', teacher.subjects),
            _chips('Levels', teacher.levels),
            const SizedBox(height: 20),
            SizedBox(
              width: double.infinity,
              height: 50,
              child: FilledButton(
                style: FilledButton.styleFrom(
                  backgroundColor: AppColors.navy,
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(13)),
                ),
                onPressed: () {
                  final messenger = ScaffoldMessenger.of(context);
                  Navigator.pop(context);
                  messenger.showSnackBar(const SnackBar(
                    content: Text('Booking will be added in a later sprint.'),
                  ));
                },
                child: Text('Request a class', style: AppText.button),
              ),
            ),
          ],
        ),
      ),
    );
  }
}