import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mentora/theme/app_text_styles.dart';
import 'package:mentora/views/dashboard/widgets/teacher_filter_bar.dart';

void main() {
  setUp(() {
    AppText.useGoogleFonts = false;
  });

  testWidgets('shows subject dropdown and academic levels',
          (tester) async {
        await tester.pumpWidget(
          MaterialApp(
            home: Scaffold(
              body: TeacherFilterBar(
                subject: null,
                level: null,
                onChanged: (_, _) {},
              ),
            ),
          ),
        );

        expect(find.text('All subjects'), findsOneWidget);
        expect(find.text('ACADEMIC LEVEL'), findsOneWidget);
        expect(find.text('All levels'), findsOneWidget);
        expect(find.text('Grade 10'), findsOneWidget);
        expect(find.text('Grade 11'), findsOneWidget);
        expect(find.text('Grade 12'), findsOneWidget);
        expect(find.text('Bachelor'), findsOneWidget);
      });

  testWidgets('selecting a subject calls onChanged', (tester) async {
    String? selectedSubject;
    String? selectedLevel;

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: TeacherFilterBar(
            subject: null,
            level: null,
            onChanged: (subject, level) {
              selectedSubject = subject;
              selectedLevel = level;
            },
          ),
        ),
      ),
    );

    await tester.tap(find.byType(DropdownButtonFormField<String?>));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Physics').last);
    await tester.pumpAndSettle();

    expect(selectedSubject, 'Physics');
    expect(selectedLevel, isNull);
  });

  testWidgets('selecting an academic level calls onChanged',
          (tester) async {
        String? selectedSubject;
        String? selectedLevel;

        await tester.pumpWidget(
          MaterialApp(
            home: Scaffold(
              body: TeacherFilterBar(
                subject: null,
                level: null,
                onChanged: (subject, level) {
                  selectedSubject = subject;
                  selectedLevel = level;
                },
              ),
            ),
          ),
        );

        await tester.tap(find.text('Grade 11'));
        await tester.pumpAndSettle();

        expect(selectedSubject, isNull);
        expect(selectedLevel, 'Grade 11');
      });

  testWidgets('clear filters resets subject and level', (tester) async {
    String? selectedSubject;
    String? selectedLevel;

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: TeacherFilterBar(
            subject: 'Physics',
            level: 'Grade 11',
            onChanged: (subject, level) {
              selectedSubject = subject;
              selectedLevel = level;
            },
          ),
        ),
      ),
    );

    await tester.tap(find.text('Clear filters'));
    await tester.pumpAndSettle();

    expect(selectedSubject, isNull);
    expect(selectedLevel, isNull);
  });
}
