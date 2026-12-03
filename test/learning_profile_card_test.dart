import 'package:flutter_test/flutter_test.dart';
import 'package:flutter/material.dart';

import 'package:mentora/models/user_profile.dart';
import 'package:mentora/models/account_role.dart';
import 'package:mentora/views/dashboard/widgets/learning_profile_card.dart';
import 'package:mentora/theme/app_text_styles.dart';

void main() {
  setUp(() {
    AppText.useGoogleFonts = false;
  });

  testWidgets('shows learning profile details and subjects',
      (WidgetTester tester) async {
    const profile = UserProfile(
      role: AccountRole.student,
      name: 'Asha Rai',
      email: 'asha@mentora.com',
      educationSystem: 'A Levels',
      classLevel: 'Grade 12',
      stream: 'Science',
      subjects: ['Physics', 'Mathematics'],
    );

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: LearningProfileCard(profile: profile, onEdit: () {}),
        ),
      ),
    );

    expect(find.text('My Learning Profile'), findsOneWidget);
    expect(find.text('A Levels'), findsOneWidget);
    expect(find.text('Grade 12'), findsOneWidget);
    expect(find.text('Science'), findsOneWidget);
    expect(find.text('Physics'), findsOneWidget);
    expect(find.text('Mathematics'), findsOneWidget);
  });

  testWidgets('shows message when subjects are empty',
      (WidgetTester tester) async {
    const profile = UserProfile(
      role: AccountRole.student,
      name: 'Asha Rai',
      email: 'asha@mentora.com',
      subjects: [],
    );

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: LearningProfileCard(profile: profile, onEdit: () {}),
        ),
      ),
    );

    expect(find.text('No subjects added yet'), findsOneWidget);
  });
}




