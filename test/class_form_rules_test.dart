import 'package:flutter_test/flutter_test.dart';
import 'package:mentora/utils/class_form_rules.dart';

void main() {
  final now = DateTime(2026, 12, 15, 9);
  final future = DateTime(2026, 12, 20, 10);

  group('parseNumber', () {
    test('reads whole numbers and ignores spaces', () {
      expect(ClassFormRules.parseNumber(' 12 '), 12);
    });

    test('returns null for anything else', () {
      expect(ClassFormRules.parseNumber('abc'), isNull);
      expect(ClassFormRules.parseNumber('12.5'), isNull);
      expect(ClassFormRules.parseNumber(''), isNull);
      expect(ClassFormRules.parseNumber(null), isNull);
    });
  });

  group('checkTitle', () {
    test('is required', () {
      expect(ClassFormRules.checkTitle(null), 'Class title is required');
      expect(ClassFormRules.checkTitle('   '), 'Class title is required');
    });

    test('needs at least 3 letters', () {
      expect(ClassFormRules.checkTitle('ab'), 'Title must be at least 3 letters');
    });

    test('allows at most 80 letters', () {
      expect(ClassFormRules.checkTitle('a' * 80), isNull);
      expect(ClassFormRules.checkTitle('a' * 81),
          'Title must be at most 80 letters');
    });

    test('accepts a normal title', () {
      expect(ClassFormRules.checkTitle('Grade 12 Physics'), isNull);
    });
  });

  group('checkSubject', () {
    test('is required, 2 to 40 letters', () {
      expect(ClassFormRules.checkSubject(''), 'Subject is required');
      expect(ClassFormRules.checkSubject('P'),
          'Subject must be at least 2 letters');
      expect(ClassFormRules.checkSubject('a' * 41),
          'Subject must be at most 40 letters');
      expect(ClassFormRules.checkSubject('Physics'), isNull);
    });
  });

  group('checkDescription', () {
    test('is optional and at most 500 characters', () {
      expect(ClassFormRules.checkDescription(null), isNull);
      expect(ClassFormRules.checkDescription('a' * 500), isNull);
      expect(ClassFormRules.checkDescription('a' * 501),
          'Description must be at most 500 characters');
    });
  });

  group('checkPrice', () {
    test('must be a number above zero', () {
      expect(ClassFormRules.checkPrice(null), 'Enter a valid price');
      expect(ClassFormRules.checkPrice(0), 'Enter a valid price');
      expect(ClassFormRules.checkPrice(-5), 'Enter a valid price');
    });

    test('cannot be above 1000000', () {
      expect(ClassFormRules.checkPrice(1000000), isNull);
      expect(ClassFormRules.checkPrice(1000001),
          'Price cannot be more than Rs. 1000000');
    });

    test('accepts a normal price', () {
      expect(ClassFormRules.checkPrice(1200), isNull);
    });
  });

  group('checkDuration', () {
    test('must be a number above zero', () {
      expect(ClassFormRules.checkDuration(null), 'Enter a valid duration');
      expect(ClassFormRules.checkDuration(0), 'Enter a valid duration');
    });

    test('must be between 15 minutes and 8 hours', () {
      expect(ClassFormRules.checkDuration(10),
          'Duration must be at least 15 minutes');
      expect(ClassFormRules.checkDuration(15), isNull);
      expect(ClassFormRules.checkDuration(480), isNull);
      expect(ClassFormRules.checkDuration(481),
          'Duration cannot be more than 8 hours');
    });
  });

  group('checkMaxStudents', () {
    test('must be between 1 and 500', () {
      expect(ClassFormRules.checkMaxStudents(null),
          'Enter a valid number of students');
      expect(ClassFormRules.checkMaxStudents(0),
          'Enter a valid number of students');
      expect(ClassFormRules.checkMaxStudents(1), isNull);
      expect(ClassFormRules.checkMaxStudents(500), isNull);
      expect(ClassFormRules.checkMaxStudents(501),
          'Maximum students cannot be more than 500');
    });
  });

  group('checkStartsAt', () {
    test('a date and time must be chosen', () {
      expect(ClassFormRules.checkStartsAt(null, now), 'Choose a date and time');
    });

    test('cannot be in the past', () {
      expect(ClassFormRules.checkStartsAt(DateTime(2026, 12, 10), now),
          'The class cannot start in the past');
    });

    test('a past date is fine when requireFuture is false', () {
      expect(
        ClassFormRules.checkStartsAt(DateTime(2026, 12, 10), now,
            requireFuture: false),
        isNull,
      );
    });

    test('accepts a future date', () {
      expect(ClassFormRules.checkStartsAt(future, now), isNull);
    });
  });

  group('checkAll', () {
    String? check({
      String? title = 'Grade 12 Physics',
      String classType = 'Group',
      String mode = 'Online',
      int? price = 1200,
    }) {
      return ClassFormRules.checkAll(
        title: title,
        subject: 'Physics',
        description: '',
        classType: classType,
        mode: mode,
        price: price,
        durationMinutes: 60,
        maxStudents: 20,
        startsAt: future,
        now: now,
      );
    }

    test('returns null when everything is fine', () {
      expect(check(), isNull);
    });

    test('rejects an unknown class type or mode', () {
      expect(check(classType: 'Weekly'), 'Choose a class type');
      expect(check(mode: 'Telepathy'), 'Choose a mode');
    });

    test('returns the first error in form order', () {
      expect(check(title: 'ab', price: 0), 'Title must be at least 3 letters');
    });
  });
}