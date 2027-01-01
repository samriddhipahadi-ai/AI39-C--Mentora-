import 'package:flutter_test/flutter_test.dart';
import 'package:mentora/services/meeting_service.dart';

void main() {
  group('validateLink', () {
    test('an empty link is rejected', () {
      expect(MeetingService.validateLink('   '), isNotNull);
    });

    test('a link without https is rejected', () {
      expect(MeetingService.validateLink('http://meet.google.com/abc'),
          isNotNull);
      expect(MeetingService.validateLink('meet.google.com/abc'), isNotNull);
    });

    test('a link without a dot is rejected', () {
      expect(MeetingService.validateLink('https://localhost'), isNotNull);
    });

    test('a normal https link is accepted', () {
      expect(MeetingService.validateLink('https://meet.google.com/abc-defg'),
          isNull);
    });

    test('spaces around the link are ignored', () {
      expect(MeetingService.validateLink('  https://zoom.us/j/123  '), isNull);
    });
  });

  group('MeetingInfo', () {
    test('a started class with a link is live', () {
      const info = MeetingInfo(link: 'https://zoom.us/j/1', status: 'live');
      expect(info.isLive, isTrue);
    });

    test('a started class without a link is not live', () {
      const info = MeetingInfo(link: '', status: 'live');
      expect(info.isLive, isFalse);
    });

    test('an ended class is ended and not live', () {
      const info = MeetingInfo(link: 'https://zoom.us/j/1', status: 'ended');
      expect(info.isEnded, isTrue);
      expect(info.isLive, isFalse);
    });
  });
}