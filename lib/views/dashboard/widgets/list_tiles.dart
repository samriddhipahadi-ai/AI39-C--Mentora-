import 'package:flutter/material.dart';

import '../../../models/teacher.dart';
import '../../../theme/app_colors.dart';
import '../../../theme/app_text_styles.dart';
import '../demo_data.dart';

/// One row in a teacher list: initial box, name, qualification, rating,
/// subject chips and availability. Pass [onTap] to make the row tappable.
class TeacherTile extends StatelessWidget {
  const TeacherTile({super.key, required this.teacher, this.onTap});

  final Teacher teacher;
  final VoidCallback? onTap;

  /// "★ 4.8 · 12 reviews · 9 yrs". Parts with no value are left out.
  String get _stats {
    // A teacher nobody has rated yet.
    if (teacher.rating == 0 && teacher.reviews == 0) {
      final years = teacher.experienceYears > 0
          ? ' · ${teacher.experienceYears} yrs'
          : '';
      return 'New on Mentora$years';
    }
    final parts = ['★ ${teacher.rating.toStringAsFixed(1)}'];
    if (teacher.reviews > 0) parts.add('${teacher.reviews} reviews');
    if (teacher.experienceYears > 0) parts.add('${teacher.experienceYears} yrs');
    return parts.join(' · ');
  }

  Widget _subjectChip(String subject) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: AppColors.tint,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        subject,
        style: AppText.small.copyWith(fontSize: 10, color: AppColors.navy),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final name = teacher.name.trim();
    final initial = name.isEmpty ? '?' : name[0].toUpperCase();
    final subjects = teacher.subjects.take(3).toList();

    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Material(
        color: Colors.white,
        clipBehavior: Clip.antiAlias,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(14),
          side: const BorderSide(color: AppColors.border),
        ),
        child: InkWell(
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.all(12),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  width: 52,
                  height: 52,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: AppColors.tint,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Text(initial, style: AppText.sectionTitle),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(teacher.name,
                          style: AppText.cardTitle.copyWith(fontSize: 14)),
                      const SizedBox(height: 2),
                      Text(teacher.qualification, style: AppText.small),
                      const SizedBox(height: 2),
                      Text(_stats,
                          style: AppText.small
                              .copyWith(color: AppColors.accent)),
                      if (teacher.availability.isNotEmpty) ...[
                        const SizedBox(height: 2),
                        Text(teacher.availability, style: AppText.small),
                      ],
                      if (subjects.isNotEmpty) ...[
                        const SizedBox(height: 8),
                        Wrap(
                          spacing: 6,
                          runSpacing: 6,
                          children: [for (final s in subjects) _subjectChip(s)],
                        ),
                      ],
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// One row in "Classes you may like". Classes are still demo data.
class ClassTile extends StatelessWidget {
  const ClassTile({super.key, required this.item});

  final DemoClass item;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(item.subject.toUpperCase(), style: AppText.eyebrow),
          const SizedBox(height: 4),
          Text(item.title, style: AppText.cardTitle.copyWith(fontSize: 15)),
          const SizedBox(height: 2),
          Text(item.detail, style: AppText.small),
        ],
      ),
    );
  }
}