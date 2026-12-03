import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mentora/theme/app_text_styles.dart';
import 'package:mentora/views/dashboard/widgets/teacher_filter_bar.dart';

Future<List<List<String?>>> _show(
    WidgetTester tester, {
      String? subject,
      String? level,
    }) async {
  final calls = <List<String?>>[];
  await tester.pumpWidget(MaterialApp(
    home: Scaffold(
      body: SingleChildScrollView(
        child: TeacherFilterBar(
          subject: subject,
          level: level,
          onChanged: (s, l) => calls.add([s, l]),
        ),
      ),
    ),
  ));
  return calls;
}

void main() {
  setUp(() => AppText.useGoogleFonts = false);

  testWidgets('shows all four levels plus All levels', (tester) async {
    await _show(tester);
    for (final label in [
      'All levels',
      'Grade 10',
      'Grade 11',
      'Grade 12',
      'Bachelor',
    ]) {
      expect(find.text(label), findsOneWidget);
    }
  });

  testWidgets('picking a level reports it', (tester) async {
    final calls = await _show(tester);
    await tester.tap(find.text('Grade 12'));
    expect(calls.single, [null, 'Grade 12']);
  });

  testWidgets('picking a level keeps the chosen subject', (tester) async {
    final calls = await _show(tester, subject: 'Physics');
    await tester.tap(find.text('Grade 11'));
    expect(calls.single, ['Physics', 'Grade 11']);
  });

  testWidgets('All levels removes the level', (tester) async {
    final calls = await _show(tester, level: 'Grade 10');
    await tester.tap(find.text('All levels'));
    expect(calls.single, [null, null]);
  });

  testWidgets('picking a subject reports it', (tester) async {
    final calls = await _show(tester);
    await tester.tap(find.byType(DropdownButtonFormField<String?>));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Physics').last);
    await tester.pumpAndSettle();
    expect(calls.single, ['Physics', null]);
  });

  testWidgets('Clear filters only shows when a filter is on', (tester) async {
    await _show(tester);
    expect(find.text('Clear filters'), findsNothing);
  });

  testWidgets('Clear filters resets both filters', (tester) async {
    final calls = await _show(tester, subject: 'Physics', level: 'Grade 12');
    await tester.tap(find.text('Clear filters'));
    expect(calls.single, [null, null]);
  });
}