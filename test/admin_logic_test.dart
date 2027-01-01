import 'package:flutter_test/flutter_test.dart';
import 'package:mentora/services/admin_repository.dart';
import 'package:mentora/utils/admin_logic.dart';

void main() {
  const users = [
    AdminDoc('1', {'role': 'teacher', 'name': 'sita', 'email': 'sita@x.com'}),
    AdminDoc('2', {
      'role': 'teacher',
      'name': 'Raj Shah',
      'approvalStatus': 'approved',
    }),
    AdminDoc('3', {'role': 'student', 'name': 'sam'}),
  ];

  test('a new teacher is pending until Admin decides', () {
    final teachers = AdminLogic.withRole(users, 'teacher');
    expect(AdminLogic.pendingApproval(teachers).map((t) => t.id), ['1']);
  });

  test('a student is active by default', () {
    expect(AdminLogic.account(users[2]), 'active');
  });

  test('search matches name or email and ignores capitals', () {
    expect(AdminLogic.search(users, 'SITA').single.id, '1');
    expect(AdminLogic.search(users, 'shah').single.id, '2');
  });

  test('initials and rupees are formatted', () {
    expect(AdminLogic.initials('Parbati Duwadi'), 'PD');
    expect(AdminLogic.rupees(1500), 'Rs. 1,500');
    expect(AdminLogic.rupees(0), 'Rs. 0');
  });

  test('the fake database sends updates to listeners', () async {
    final repo = InMemoryAdminRepository({
      'users': {
        'a': {'accountStatus': 'active'},
      },
    });
    final seen = <String>[];
    final sub = repo
        .watch('users')
        .listen((docs) => seen.add(docs.single.text('accountStatus')));
    await Future<void>.delayed(Duration.zero);
    await repo.update('users', 'a', {'accountStatus': 'suspended'});
    await Future<void>.delayed(Duration.zero);
    await sub.cancel();
    expect(seen, ['active', 'suspended']);
  });
}