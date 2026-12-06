
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mentora/views/dashboard/widgets/teacher_filter_bar.dart';

void main() {
  testWidgets('shows all subjects and academic levels', (tester) async {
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

    expect(find.text('All subjects'), findsOneWidget);
    expect(find.text('ACADEMIC LEVEL'), findsOneWidget);
    expect(find.text('All levels'), findsOneWidget);

    await tester.tap(find.text('All levels'));
    await tester.pump();

    expect(selectedSubject, isNull);
    expect(selectedLevel, isNull);
  });

  testWidgets('shows Clear filters when a filter is active',
          (tester) async {
        String? selectedSubject;
        String? selectedLevel;

        await tester.pumpWidget(
          MaterialApp(
            home: Scaffold(
              body: TeacherFilterBar(
                subject: 'Mathematics',
                level: null,
                onChanged: (subject, level) {
                  selectedSubject = subject;
                  selectedLevel = level;
                },
              ),
            ),
          ),
        );

        expect(find.text('Clear filters'), findsOneWidget);

        await tester.tap(find.text('Clear filters'));
        await tester.pump();

        expect(selectedSubject, isNull);
        expect(selectedLevel, isNull);
      });
}
