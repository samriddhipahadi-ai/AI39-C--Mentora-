import 'package:flutter/material.dart';

import '../../../models/user_profile.dart';
import '../../../theme/app_colors.dart';
import '../../../theme/app_text_styles.dart';

class LearningProfileCard extends StatelessWidget {
  const LearningProfileCard({
    super.key,
    required this.profile,
    required this.onEdit,
  });

  final UserProfile profile;
  final VoidCallback onEdit;

  @override
  Widget build(BuildContext context) {
    final subjects = profile.subjects;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(
                Icons.school_outlined,
                color: AppColors.navy,
                size: 22,
              ),
              const SizedBox(width: 8),
              Text(
                'My Learning Profile',
                style: AppText.sectionTitle,
              ),
            ],
          ),
          const SizedBox(height: 16),
          _detail('Education system', profile.educationSystem),
          _detail('Class level', profile.classLevel),
          _detail('Stream', profile.stream),
          const SizedBox(height: 12),
          Text('My subjects', style: AppText.cardTitle),
          const SizedBox(height: 8),
          if (subjects.isEmpty)
            Text(
              'No subjects added yet',
              style: AppText.small,
            )
          else
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: subjects.map((subject) {
                return Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 7,
                  ),
                  decoration: BoxDecoration(
                    color: AppColors.tint,
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Text(
                    subject,
                    style: AppText.small.copyWith(
                      color: AppColors.navy,
                    ),
                  ),
                );
              }).toList(),
            ),
          const SizedBox(height: 16),
          SizedBox(
            width: double.infinity,
            child: OutlinedButton.icon(
              onPressed: onEdit,
              icon: const Icon(Icons.edit_outlined),
              label: Text(
                subjects.isEmpty ? 'Add subjects' : 'Edit profile',
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _detail(String label, String value) {
    final displayValue =
    value.trim().isEmpty ? 'Not added' : value;

    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: Text(label, style: AppText.small),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              displayValue,
              textAlign: TextAlign.end,
              style: AppText.cardTitle.copyWith(fontSize: 13),
            ),
          ),
        ],
      ),
    );
  }
}