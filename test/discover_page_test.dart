import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mentora/models/teacher.dart';
import 'package:mentora/services/teacher_repository.dart';
import 'package:mentora/theme/app_text_styles.dart';
import 'package:mentora/views/dashboard/discover_page.dart';

const _tanka = Teacher(
  id: '1',
  name: 'Tanka Prasad',
  qualification: 'M.Sc.Ed. in Chemistry',
  subjects: ['Chemistry'],
  levels: ['Grade 11', 'Grade 12'],
  rating: 4.8,
);
const _sita = Teacher(
  id: '2',
  name: 'Sita Sharma',
  qualification: 'M.Sc. Mathematics',
  subjects: ['Mathematics'],
  levels: ['Grade 10'],
  rating: 4.7,
);

class _FailingRepository implements TeacherRepository {
  @override
  Future<List<Teacher>> fetchTeachers() async => throw Exception('offline');
}

Future<void> _open(WidgetTester tester, TeacherRepository repo) async {
  // A tall screen so the whole list is built at once.
  tester.view.physicalSize = const Size(800, 3000);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);

  TeacherRepository.instance = repo;
  await tester.pumpWidget(
    const MaterialApp(home: Scaffold(body: DiscoverPage())),
  );
  await tester.pumpAndSettle();
}

void main() {  testWidgets('sort chips change the order', (tester) async {
  const amy = Teacher(id: '3', name: 'Amy', qualification: 'x', rating: 4.1);
  const zed = Teacher(id: '4', name: 'Zed', qualification: 'x', rating: 4.9);
  await _open(tester, InMemoryTeacherRepository([amy, zed]));

  double top(String name) => tester.getTopLeft(find.text(name)).dy;

  // Top rated is the default: Zed comes first.
  expect(top('Zed') < top('Amy'), isTrue);

  await tester.tap(find.text('Name A-Z'));
  await tester.pump();
  expect(top('Amy') < top('Zed'), isTrue);
  expect(find.text('2 teachers found'), findsOneWidget);
});

testWidgets('tapping a teacher opens the detail sheet', (tester) async {
  await _open(tester, InMemoryTeacherRepository([_tanka]));
  await tester.tap(find.text('Tanka Prasad'));
  await tester.pumpAndSettle();
  expect(find.text('Request a class'), findsOneWidget);
});
  late TeacherRepository original;

  setUp(() {
    AppText.useGoogleFonts = false;
    original = TeacherRepository.instance;
  });
  tearDown(() => TeacherRepository.instance = original);

  testWidgets('shows the teachers that were loaded', (tester) async {
    await _open(tester, InMemoryTeacherRepository([_tanka, _sita]));
    expect(find.text('Tanka Prasad'), findsOneWidget);
    expect(find.text('Sita Sharma'), findsOneWidget);
  });

  testWidgets('search narrows the list', (tester) async {
    await _open(tester, InMemoryTeacherRepository([_tanka, _sita]));
    await tester.enterText(find.byType(TextField), 'tanka');
    await tester.pump();
    expect(find.text('Tanka Prasad'), findsOneWidget);
    expect(find.text('Sita Sharma'), findsNothing);
  });

  testWidgets('search with no match shows the empty message', (tester) async {
    await _open(tester, InMemoryTeacherRepository([_tanka, _sita]));
    await tester.enterText(find.byType(TextField), 'zzz');
    await tester.pump();
    expect(find.text('No teachers found'), findsOneWidget);
  });

  testWidgets('a failed load shows an error and a retry button',
          (tester) async {
        await _open(tester, _FailingRepository());
        expect(find.text('Could not load teachers'), findsOneWidget);
        expect(find.text('Try again'), findsOneWidget);
      });
testWidgets('a search with no match offers to reset', (tester) async {
  await _open(tester, InMemoryTeacherRepository([_tanka, _sita]));
  await tester.enterText(find.byType(TextField), 'zzz');
  await tester.pump();
  expect(find.text('No teachers found'), findsOneWidget);

  await tester.tap(find.text('Reset search and filters'));
  await tester.pump();
  expect(find.text('Tanka Prasad'), findsOneWidget);
  expect(find.text('Sita Sharma'), findsOneWidget);
});
}