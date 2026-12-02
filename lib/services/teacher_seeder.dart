import 'package:cloud_firestore/cloud_firestore.dart';

import '../models/teacher.dart';

/// Fills Firestore with sample teachers the first time the app runs.
/// It does nothing if the `teachers` collection already has data.
class TeacherSeeder {
  static Future<void> seedIfEmpty() async {
    final collection = FirebaseFirestore.instance.collection('teachers');
    final existing = await collection.limit(1).get();
    if (existing.docs.isNotEmpty) return;

    for (final teacher in _samples) {
      await collection.doc(teacher.id).set(teacher.toMap());
    }
  }

  static const _samples = [
    Teacher(
      id: 't1',
      name: 'Tanka Prasad',
      qualification: 'M.Sc.Ed. in Chemistry',
      about: 'A passionate Chemistry educator who makes every lesson an adventure.',
      subjects: ['Chemistry', 'Science'],
      levels: ['Grade 11', 'Grade 12'],
      rating: 4.8,
      reviews: 12,
      experienceYears: 9,
      availability: 'Weekdays after 4pm',
      pricePerClass: 1200,
    ),
    Teacher(
      id: 't2',
      name: 'Raj Shah',
      qualification: 'M.Ed English Literature',
      about: 'Interactive and student-centred English teaching.',
      subjects: ['English', 'Language'],
      levels: ['Grade 10', 'Grade 11', 'Grade 12'],
      rating: 4.8,
      reviews: 41,
      experienceYears: 7,
      availability: '7pm sharp',
      pricePerClass: 1000,
    ),
    Teacher(
      id: 't3',
      name: 'Sita Sharma',
      qualification: 'M.Sc. Mathematics',
      about: 'Clear step-by-step Mathematics for exams.',
      subjects: ['Mathematics'],
      levels: ['Grade 10', 'Grade 11', 'Grade 12', 'Bachelor'],
      rating: 4.7,
      reviews: 25,
      experienceYears: 6,
      availability: 'Weekends',
      pricePerClass: 1500,
    ),
    Teacher(
      id: 't4',
      name: 'Anil Karki',
      qualification: 'M.Sc. Physics',
      about: 'Physics made simple with daily-life examples.',
      subjects: ['Physics', 'Science'],
      levels: ['Grade 11', 'Grade 12', 'Bachelor'],
      rating: 4.6,
      reviews: 18,
      experienceYears: 8,
      availability: 'Evenings',
      pricePerClass: 1300,
    ),
    Teacher(
      id: 't5',
      name: 'Mina Thapa',
      qualification: 'BSc Computer Science',
      about: 'Programming and computer basics for beginners.',
      subjects: ['Computer', 'Computer Science'],
      levels: ['Grade 10', 'Grade 11', 'Grade 12', 'Bachelor'],
      rating: 4.9,
      reviews: 30,
      experienceYears: 5,
      availability: 'Weekdays after 5pm',
      pricePerClass: 1400,
    ),
    Teacher(
      id: 't6',
      name: 'Bishal Gurung',
      qualification: 'MBS Accounting',
      about: 'Accounts and business studies for +2 and Bachelor.',
      subjects: ['Accounts', 'Business', 'Economics'],
      levels: ['Grade 11', 'Grade 12', 'Bachelor'],
      rating: 4.5,
      reviews: 14,
      experienceYears: 10,
      availability: 'Weekends',
      pricePerClass: 1100,
    ),
    Teacher(
      id: 't7',
      name: 'Prakriti Rai',
      qualification: 'M.Sc. Biology',
      about: 'Biology with diagrams and revision notes.',
      subjects: ['Biology', 'Science'],
      levels: ['Grade 10', 'Grade 11', 'Grade 12'],
      rating: 4.7,
      reviews: 22,
      experienceYears: 6,
      availability: 'Weekdays after 4pm',
      pricePerClass: 1200,
    ),
    Teacher(
      id: 't8',
      name: 'Hari Bhandari',
      qualification: 'MA Nepali',
      about: 'Nepali language and literature for school and +2.',
      subjects: ['Nepali', 'Language'],
      levels: ['Grade 10', 'Grade 11', 'Grade 12'],
      rating: 4.4,
      reviews: 9,
      experienceYears: 12,
      availability: 'Mornings',
      pricePerClass: 900,
    ),
  ];
}