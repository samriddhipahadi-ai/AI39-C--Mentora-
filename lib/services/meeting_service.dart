import 'package:cloud_firestore/cloud_firestore.dart';

import 'class_fields.dart';

class MeetingException implements Exception {
  MeetingException(this.message);

  final String message;

  @override
  String toString() => message;
}

/// A class with its meeting details (story 6.3).
class LiveClass {
  const LiveClass({
    required this.id,
    required this.title,
    required this.link,
    required this.status,
  });

  final String id;
  final String title;
  final String link;

  /// "none", "live" or "ended".
  final String status;

  bool get isLive => status == MeetingService.live;
}

/// What a student needs to know about a class meeting.
class MeetingInfo {
  const MeetingInfo({required this.link, required this.status});

  final String link;
  final String status;

  bool get isLive => status == MeetingService.live && link.isNotEmpty;
  bool get isEnded => status == MeetingService.ended;
}

class MeetingService {
  MeetingService({FirebaseFirestore? firestore}) : _firestore = firestore;

  static const String none = 'none';
  static const String live = 'live';
  static const String ended = 'ended';

  final FirebaseFirestore? _firestore;

  CollectionReference<Map<String, dynamic>> get _ref =>
      (_firestore ?? FirebaseFirestore.instance).collection('classes');

  /// Returns an error text, or null when the link is fine.
  static String? validateLink(String link) {
    final text = link.trim();
    if (text.isEmpty) return 'Enter the meeting link';
    if (!text.startsWith('https://') || !text.contains('.')) {
      return 'The link must start with https://';
    }
    return null;
  }

  /// The teacher's approved classes with their meeting state.
  Stream<List<LiveClass>> watchTeacherClasses(String teacherId) {
    return _ref
        .where(ClassFields.teacherId, isEqualTo: teacherId)
        .where(ClassFields.status, isEqualTo: 'approved')
        .snapshots()
        .map((snapshot) => [
      for (final doc in snapshot.docs)
        LiveClass(
          id: doc.id,
          title: (doc.data()['title'] ?? doc.data()['name'] ?? '')
              .toString(),
          link: (doc.data()['meetingLink'] ?? '').toString(),
          status: (doc.data()['meetingStatus'] ?? none).toString(),
        ),
    ]);
  }

  /// The meeting state of one class, for the students of that class.
  Stream<MeetingInfo> watchMeeting(String classId) {
    return _ref.doc(classId).snapshots().map((doc) {
      final data = doc.data() ?? <String, dynamic>{};
      return MeetingInfo(
        link: (data['meetingLink'] ?? '').toString(),
        status: (data['meetingStatus'] ?? none).toString(),
      );
    });
  }

  Future<void> saveLink(String classId, String link) async {
    final error = validateLink(link);
    if (error != null) throw MeetingException(error);
    await _ref.doc(classId).update({
      'meetingLink': link.trim(),
      'meetingStatus': none,
    });
  }

  Future<void> start(String classId) async {
    final doc = await _ref.doc(classId).get();
    final link = (doc.data()?['meetingLink'] ?? '').toString();
    if (link.isEmpty) {
      throw MeetingException('Save a meeting link first.');
    }
    await _ref.doc(classId).update({
      'meetingStatus': live,
      'meetingStartedAt': FieldValue.serverTimestamp(),
    });
  }

  Future<void> end(String classId) async {
    await _ref.doc(classId).update({
      'meetingStatus': ended,
      'meetingEndedAt': FieldValue.serverTimestamp(),
    });
  }
}