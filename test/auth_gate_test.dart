import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mentora/models/account_role.dart';
import 'package:mentora/models/user_profile.dart';
import 'package:mentora/services/profile_store.dart';
import 'package:mentora/views/auth_gate.dart';

Widget _gate(Future<UserProfile?> Function() restore) {
  return MaterialApp(
    home: AuthGate(
      key: UniqueKey(),
      signedOut: const Text('SIGNED OUT'),
      signedIn: const Text('DASHBOARD'),
      restoreSession: restore,
    ),
  );
}

void main() {
  setUp(AuthGate.reset);

  tearDown(() {
    AuthGate.reset();
    ProfileStore.instance.signOut();
  });

  testWidgets(
    'shows a spinner, then the signed-out page when nobody is signed in',
    (tester) async {
      final completer = Completer<UserProfile?>();

      await tester.pumpWidget(_gate(() => completer.future));

      expect(find.byType(CircularProgressIndicator), findsOneWidget);

      completer.complete(null);
      await tester.pumpAndSettle();

      expect(find.text('SIGNED OUT'), findsOneWidget);
    },
  );

  testWidgets(
    'opens the dashboard and loads the profile when someone is signed in',
    (tester) async {
      const profile = UserProfile(
        role: AccountRole.student,
        name: 'Asha Rai',
        email: 'asha@mentora.com',
      );

      await tester.pumpWidget(_gate(() async => profile));
      await tester.pumpAndSettle();

      expect(find.text('DASHBOARD'), findsOneWidget);
      expect(ProfileStore.instance.current?.name, 'Asha Rai');
    },
  );

  testWidgets(
    'a failed restore falls back to the signed-out page',
    (tester) async {
      await tester.pumpWidget(
        _gate(() async => throw Exception('offline')),
      );

      await tester.pumpAndSettle();

      expect(find.text('SIGNED OUT'), findsOneWidget);
    },
  );

  testWidgets(
    'after the first check, later visits skip it',
    (tester) async {
      await tester.pumpWidget(_gate(() async => null));
      await tester.pumpAndSettle();

      await tester.pumpWidget(
        _gate(() async => throw StateError('should not be called')),
      );

      expect(find.text('SIGNED OUT'), findsOneWidget);
    },
  );
}
