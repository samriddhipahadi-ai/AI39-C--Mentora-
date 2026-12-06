import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mentora/models/account_role.dart';
import 'package:mentora/models/teacher.dart';
import 'package:mentora/models/user_profile.dart';
import 'package:mentora/services/profile_store.dart';
import 'package:mentora/services/teacher_repository.dart';
import 'package:mentora/theme/app_text_styles.dart';
import 'package:mentora/views/dashboard/student_home_page.dart';

const _student = UserProfile(
  role: AccountRole.student,
  name: 'Asha Rai',
  email: 'asha@mentora.com',
  classLevel: 'Grade 12',
  subjects: ['Physics'],
);

Future<void> _open(WidgetTester tester, List<Teacher> teachers) async {
  // A tall screen so the whole home page is built at once.
  tester.view.physicalSize = const Size(800, 4000);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);

  TeacherRepository.instance = InMemoryTeacherRepository(teachers);
  ProfileStore.instance.signIn(_student);

  await tester.pumpWidget(MaterialApp(
    home: Scaffold(body: StudentHomePage(onGoTo: (_) {})),
  ));
  await tester.pumpAndSettle();
}

void main() {
  late TeacherRepository original;

  setUp(() {
    AppText.useGoogleFonts = false;
    original = TeacherRepository.instance;
  });
  tearDown(() {
    TeacherRepository.instance = original;
    ProfileStore.instance.signOut();
  });

  testWidgets('the home page recommends teachers who match the student',
          (tester) async {
        await _open(tester, const [
          Teacher(
            id: '1',
            name: 'Match Physics',
            qualification: 'x',
            subjects: ['Physics'],
            levels: ['Grade 12'],
            rating: 3.0,
          ),
          Teacher(
            id: '2',
            name: 'Other Chemistry',
            qualification: 'x',
            subjects: ['Chemistry'],
            levels: ['Grade 10'],
            rating: 4.9,
          ),
        ]);

        expect(find.text('Match Physics'), findsOneWidget);
        expect(find.text('Other Chemistry'), findsNothing);
      });

  testWidgets('with no match the best rated teachers are shown',
          (tester) async {
        await _open(tester, const [
          Teacher(
            id: '1',
            name: 'Chem Teacher',
            qualification: 'x',
            subjects: ['Chemistry'],
            levels: ['Grade 10'],
            rating: 4.9,
          ),
        ]);

        expect(find.text('Chem Teacher'), findsOneWidget);
      });
}