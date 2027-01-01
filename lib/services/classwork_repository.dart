import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';

import '../models/classwork.dart';

/// Classes, materials, assignments and quizzes.
/// main.dart switches to Firestore. Tests keep the do-nothing version.
abstract class ClassworkRepository {
  static ClassworkRepository instance = NoopClassworkRepository();

  /// Goes up after every save so open screens can reload.
  final changes = ValueNotifier<int>(0);

  Future<List<ClassRoom>> myClasses();
  Future<void> createClass(Map<String, dynamic> data);
  Future<List<MaterialItem>> myMaterials();
  Future<void> uploadMaterial(ClassRoom room, String title, String description,
      String fileName, Uint8List bytes);
  Future<List<Assignment>> myAssignments();
  Future<void> createAssignment(ClassRoom room, String title, String note);
  Future<List<Quiz>> myQuizzes();
  Future<List<Quiz>> allQuizzes();
  Future<void> publishQuiz(ClassRoom room, String title, List<QuizQuestion> questions);
  Future<List<QuizAttempt>> classAttempts();
  Future<List<QuizAttempt>> myAttempts();
  Future<void> submitQuiz(Quiz quiz, int score, String studentName);
}

class NoopClassworkRepository extends ClassworkRepository {
  @override
  Future<List<ClassRoom>> myClasses() async => [];
  @override
  Future<void> createClass(Map<String, dynamic> data) async {}
  @override
  Future<List<MaterialItem>> myMaterials() async => [];
  @override
  Future<void> uploadMaterial(ClassRoom room, String title, String description,
      String fileName, Uint8List bytes) async {}
  @override
  Future<List<Assignment>> myAssignments() async => [];
  @override
  Future<void> createAssignment(ClassRoom room, String title, String note) async {}
  @override
  Future<List<Quiz>> myQuizzes() async => [];
  @override
  Future<List<Quiz>> allQuizzes() async => [];
  @override
  Future<void> publishQuiz(
      ClassRoom room, String title, List<QuizQuestion> questions) async {}
  @override
  Future<List<QuizAttempt>> classAttempts() async => [];
  @override
  Future<List<QuizAttempt>> myAttempts() async => [];
  @override
  Future<void> submitQuiz(Quiz quiz, int score, String studentName) async {}
}

class FirestoreClassworkRepository extends ClassworkRepository {
  FirebaseFirestore get _db => FirebaseFirestore.instance;
  String get _uid => FirebaseAuth.instance.currentUser!.uid;

  Future<List<QueryDocumentSnapshot<Map<String, dynamic>>>> _mine(
      String collection, String field) async {
    final result = await _db.collection(collection).where(field, isEqualTo: _uid).get();
    return result.docs;
  }

  Map<String, dynamic> _base(ClassRoom room, String title) => {
    'teacherId': _uid,
    'classId': room.id,
    'classTitle': room.title,
    'title': title,
    'createdAt': FieldValue.serverTimestamp(),
  };

  @override
  Future<List<ClassRoom>> myClasses() async => [
    for (final d in await _mine('classes', 'teacherId'))
      ClassRoom(id: d.id, title: d['title'] as String),
  ];

  @override
  Future<void> createClass(Map<String, dynamic> data) async {
    await _db.collection('classes').add({...data, 'teacherId': _uid});
    changes.value++;
  }

  @override
  Future<List<MaterialItem>> myMaterials() async => [
    for (final d in await _mine('materials', 'teacherId'))
      MaterialItem(
        classTitle: d['classTitle'] as String,
        title: d['title'] as String,
        fileName: d['fileName'] as String,
      ),
  ];

  @override
  Future<void> uploadMaterial(ClassRoom room, String title, String description,
      String fileName, Uint8List bytes) async {
    final doc = _db.collection('materials').doc();
    final batch = _db.batch();
    batch.set(doc, {
      ..._base(room, title),
      'description': description,
      'fileName': fileName,
    });
    // The file is kept apart so that listing materials stays fast.
    batch.set(_db.collection('materialFiles').doc(doc.id), {
      'teacherId': _uid,
      'data': Blob(bytes),
    });
    await batch.commit();
    changes.value++;
  }

  @override
  Future<List<Assignment>> myAssignments() async => [
    for (final d in await _mine('assignments', 'teacherId'))
      Assignment(
        classTitle: d['classTitle'] as String,
        title: d['title'] as String,
        note: d['note'] as String,
      ),
  ];

  @override
  Future<void> createAssignment(ClassRoom room, String title, String note) async {
    await _db.collection('assignments').add({..._base(room, title), 'note': note});
    changes.value++;
  }

  Quiz _quiz(QueryDocumentSnapshot<Map<String, dynamic>> d) => Quiz(
    id: d.id,
    classId: d['classId'] as String,
    classTitle: d['classTitle'] as String,
    teacherId: d['teacherId'] as String,
    title: d['title'] as String,
    questions: [
      for (final q in d['questions'] as List)
        QuizQuestion.fromMap(Map<String, dynamic>.from(q as Map)),
    ],
  );

  @override
  Future<List<Quiz>> myQuizzes() async =>
      (await _mine('quizzes', 'teacherId')).map(_quiz).toList();

  // There is no enrolment yet, so students see every published quiz.
  @override
  Future<List<Quiz>> allQuizzes() async =>
      (await _db.collection('quizzes').get()).docs.map(_quiz).toList();

  @override
  Future<void> publishQuiz(
      ClassRoom room, String title, List<QuizQuestion> questions) async {
    await _db.collection('quizzes').add({
      ..._base(room, title),
      'questions': [for (final q in questions) q.toMap()],
    });
    changes.value++;
  }

  QuizAttempt _attempt(QueryDocumentSnapshot<Map<String, dynamic>> d) => QuizAttempt(
    quizId: d['quizId'] as String,
    classId: d['classId'] as String,
    studentId: d['studentId'] as String,
    studentName: d['studentName'] as String,
    score: d['score'] as int,
    total: d['total'] as int,
  );

  @override
  Future<List<QuizAttempt>> classAttempts() async =>
      (await _mine('quizAttempts', 'teacherId')).map(_attempt).toList();

  @override
  Future<List<QuizAttempt>> myAttempts() async =>
      (await _mine('quizAttempts', 'studentId')).map(_attempt).toList();

  @override
  Future<void> submitQuiz(Quiz quiz, int score, String studentName) async {
    // One document per student per quiz, so only one submission is allowed.
    await _db.collection('quizAttempts').doc('${quiz.id}_$_uid').set({
      'quizId': quiz.id,
      'classId': quiz.classId,
      'teacherId': quiz.teacherId,
      'studentId': _uid,
      'studentName': studentName,
      'score': score,
      'total': quiz.questions.length,
    });
    changes.value++;
  }
}