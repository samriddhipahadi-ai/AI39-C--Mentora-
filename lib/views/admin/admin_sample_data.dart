import '../../services/admin_repository.dart';

/// Demo records so the admin screens are not empty while testing.
/// Used only by a button that appears in debug builds.
class AdminSampleData {
  static const _records = <String, List<Map<String, dynamic>>>{
    'categories': [
      {'name': 'Physics'},
      {'name': 'Mathematics'},
      {'name': 'Chemistry'},
      {'name': 'Biology'},
      {'name': 'Management'},
      {'name': 'Law'},
    ],
    'classes': [
      {
        'title': 'A-Level Mathematics Masterclass',
        'teacherName': 'Sita Karki',
        'subject': 'Mathematics',
        'price': 1500,
        'seats': 12,
        'seatsLeft': 11,
        'mode': 'Online',
        'publishStatus': 'published',
        'approvalStatus': 'approved',
      },
      {
        'title': 'Grade 11 Chemistry',
        'teacherName': 'Tanka Prasad',
        'subject': 'Chemistry',
        'price': 1000,
        'seats': 20,
        'seatsLeft': 20,
        'mode': 'Online',
        'publishStatus': 'draft',
        'approvalStatus': 'pending',
      },
    ],
    'enrolments': [
      {
        'studentName': 'Arin Parajuli',
        'classTitle': 'A-Level Mathematics Masterclass',
        'price': 1500,
        'status': 'pending',
      },
    ],
    'payments': [
      {
        'studentName': 'Jennifer Chitrakar',
        'classTitle': 'A-Level Mathematics Masterclass',
        'teacherName': 'Parbati Duwadi',
        'amount': 1500,
        'bookingStatus': 'Confirmed',
        'received': false,
      },
    ],
  };

  /// Fills only the collections that are still empty.
  static Future<void> addIfEmpty() async {
    final repo = AdminRepository.instance;
    for (final entry in _records.entries) {
      if ((await repo.watch(entry.key).first).isNotEmpty) continue;
      for (final record in entry.value) {
        await repo.add(entry.key, record);
      }
    }
  }
}