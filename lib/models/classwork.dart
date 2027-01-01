class ClassRoom {
  const ClassRoom({required this.id, required this.title});
  final String id;
  final String title;
}

class MaterialItem {
  const MaterialItem({required this.classTitle, required this.title, required this.fileName});
  final String classTitle;
  final String title;
  final String fileName;
}

class Assignment {
  const Assignment({required this.classTitle, required this.title, required this.note});
  final String classTitle;
  final String title;
  final String note;
}

class QuizQuestion {
  const QuizQuestion({required this.text, required this.options, required this.correct});
  final String text;
  final List<String> options;
  final int correct;

  Map<String, dynamic> toMap() => {'text': text, 'options': options, 'correct': correct};

  factory QuizQuestion.fromMap(Map<String, dynamic> m) => QuizQuestion(
    text: m['text'] as String,
    options: List<String>.from(m['options'] as List),
    correct: m['correct'] as int,
  );
}

class Quiz {
  const Quiz({
    required this.id,
    required this.classId,
    required this.classTitle,
    required this.teacherId,
    required this.title,
    required this.questions,
  });
  final String id;
  final String classId;
  final String classTitle;
  final String teacherId;
  final String title;
  final List<QuizQuestion> questions;
}

class QuizAttempt {
  const QuizAttempt({
    required this.quizId,
    required this.classId,
    required this.studentId,
    required this.studentName,
    required this.score,
    required this.total,
  });
  final String quizId;
  final String classId;
  final String studentId;
  final String studentName;
  final int score;
  final int total;

  double get percent => total == 0 ? 0 : score * 100 / total;
}