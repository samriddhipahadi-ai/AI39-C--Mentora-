import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mentora/models/teacher.dart';
import 'package:mentora/theme/app_text_styles.dart';
import 'package:mentora/views/dashboard/widgets/list_tiles.dart';

Future<void> _show(WidgetTester tester, Teacher teacher,
    {VoidCallback? onTap}) {
  return tester.pumpWidget(MaterialApp(
    home: Scaffold(body: TeacherTile(teacher: teacher, onTap: onTap)),
  ));
}

void main() {
  setUp(() => AppText.useGoogleFonts = false);

  testWidgets('shows rating, reviews, years and availability', (tester) async {
    await _show(
      tester,
      const Teacher(
        id: '1',
        name: 'Tanka Prasad',
        qualification: 'M.Sc.Ed.',
        rating: 4.8,
        reviews: 12,
        experienceYears: 9,
        availability: 'Weekdays after 4pm',
      ),
    );
    expect(find.text('★ 4.8 · 12 reviews · 9 yrs'), findsOneWidget);
    expect(find.text('Weekdays after 4pm'), findsOneWidget);
  });

  testWidgets('leaves out reviews and years when there are none',
          (tester) async {
        await _show(
          tester,
          const Teacher(id: '1', name: 'Amy', qualification: 'x', rating: 4.1),
        );
        expect(find.text('★ 4.1'), findsOneWidget);
      });

  testWidgets('shows at most three subject chips', (tester) async {
    await _show(
      tester,
      const Teacher(
        id: '1',
        name: 'Amy',
        qualification: 'x',
        subjects: ['Physics', 'Chemistry', 'Biology', 'Computer'],
      ),
    );
    expect(find.text('Physics'), findsOneWidget);
    expect(find.text('Chemistry'), findsOneWidget);
    expect(find.text('Biology'), findsOneWidget);
    expect(find.text('Computer'), findsNothing);
  });

  testWidgets('tapping the tile calls onTap', (tester) async {
    var tapped = false;
    await _show(
      tester,
      const Teacher(id: '1', name: 'Amy', qualification: 'x'),
      onTap: () => tapped = true,
    );
    await tester.tap(find.text('Amy'));
    expect(tapped, isTrue);
  });
  testWidgets('an unrated teacher is shown as new', (tester) async {
    await _show(
      tester,
      const Teacher(
        id: '1',
        name: 'Amy',
        qualification: 'x',
        experienceYears: 3,
      ),
    );
    expect(find.text('New on Mentora · 3 yrs'), findsOneWidget);
    expect(find.textContaining('★'), findsNothing);
  });
}