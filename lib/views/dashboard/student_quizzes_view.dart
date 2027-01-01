import 'package:flutter/material.dart';

import '../../models/classwork.dart';
import '../../services/classwork_repository.dart';
import '../../services/profile_store.dart';
import '../../theme/app_text_styles.dart';
import '../widgets/empty_state.dart';
import '../widgets/section_card.dart';
import 'widgets/class_picker.dart';

class StudentQuizzesView extends StatefulWidget {
  const StudentQuizzesView({super.key, required this.onBack});
  final VoidCallback onBack;

  @override
  State<StudentQuizzesView> createState() => _StudentQuizzesViewState();
}

class _StudentQuizzesViewState extends State<StudentQuizzesView> {
  List<Quiz> _quizzes = [];
  Map<String, QuizAttempt> _done = {};
  bool _loading = true;
  bool _failed = false;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() {
      _loading = true;
      _failed = false;
    });
    try {
      final quizzes = await ClassworkRepository.instance.allQuizzes();
      final attempts = await ClassworkRepository.instance.myAttempts();
      if (!mounted) return;
      setState(() {
        _quizzes = quizzes;
        _done = {for (final a in attempts) a.quizId: a};
        _loading = false;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _loading = false;
        _failed = true;
      });
    }
  }

  Future<void> _open(Quiz quiz) async {
    await Navigator.push(
        context, MaterialPageRoute(builder: (_) => TakeQuizPage(quiz: quiz)));
    if (mounted) _load();
  }

  Widget _stat(String label, String value) => SectionCard(
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: AppText.body),
        Text(value, style: AppText.sectionTitle),
      ],
    ),
  );

  @override
  Widget build(BuildContext context) {
    final done = _quizzes.where((q) => _done.containsKey(q.id)).toList();
    final average = done.isEmpty
        ? '—'
        : '${(done.fold<double>(0, (s, q) => s + _done[q.id]!.percent) / done.length).round()}%';

    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
      children: [
        Align(
          alignment: Alignment.centerLeft,
          child: TextButton.icon(
            onPressed: widget.onBack,
            icon: const Icon(Icons.arrow_back),
            label: const Text('My classes'),
          ),
        ),
        SectionCard(
          eyebrow: 'Student workspace',
          title: 'Quizzes & progress',
          subtitle: 'Answer quizzes and keep track of your scores.',
          child: OutlinedButton(onPressed: _load, child: const Text('Refresh results')),
        ),
        if (_loading)
          const Center(child: CircularProgressIndicator())
        else if (_failed)
          const EmptyState(
              title: 'Could not load quizzes', message: 'Tap Refresh results to try again.')
        else ...[
            _stat('Completed', '${done.length}/${_quizzes.length}'),
            _stat('To do', '${_quizzes.length - done.length}'),
            _stat('Average score', average),
            if (_quizzes.isEmpty)
              const EmptyState(
                  title: 'No quizzes yet',
                  message: 'Quizzes appear here when a teacher publishes one.'),
            for (final q in _quizzes)
              SectionCard(
                title: q.title,
                subtitle: '${q.classTitle} · ${q.questions.length} questions',
                child: _done.containsKey(q.id)
                    ? Text('Score: ${_done[q.id]!.score}/${_done[q.id]!.total}',
                    style: AppText.bodyDark)
                    : navyButton('Start quiz', () => _open(q)),
              ),
          ],
      ],
    );
  }
}

class TakeQuizPage extends StatefulWidget {
  const TakeQuizPage({super.key, required this.quiz});
  final Quiz quiz;

  @override
  State<TakeQuizPage> createState() => _TakeQuizPageState();
}

class _TakeQuizPageState extends State<TakeQuizPage> {
  final _answers = <int, int>{};
  bool _saving = false;

  Future<void> _submit() async {
    final messenger = ScaffoldMessenger.of(context);
    final navigator = Navigator.of(context);
    final questions = widget.quiz.questions;
    if (_answers.length < questions.length) {
      messenger.showSnackBar(const SnackBar(content: Text('Answer every question.')));
      return;
    }
    var score = 0;
    for (var i = 0; i < questions.length; i++) {
      if (_answers[i] == questions[i].correct) score++;
    }
    setState(() => _saving = true);
    try {
      await ClassworkRepository.instance.submitQuiz(
          widget.quiz, score, ProfileStore.instance.current?.name ?? 'Student');
      navigator.pop();
      messenger.showSnackBar(
          SnackBar(content: Text('You scored $score/${questions.length}.')));
    } catch (_) {
      if (mounted) setState(() => _saving = false);
      messenger.showSnackBar(const SnackBar(content: Text('Could not submit the quiz.')));
    }
  }

  @override
  Widget build(BuildContext context) {
    final questions = widget.quiz.questions;
    return Scaffold(
      appBar: AppBar(title: Text(widget.quiz.title)),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          for (var i = 0; i < questions.length; i++)
            SectionCard(
              title: '${i + 1}. ${questions[i].text}',
              child: Column(
                children: [
                  for (var o = 0; o < questions[i].options.length; o++)
                    ListTile(
                      contentPadding: EdgeInsets.zero,
                      leading: Icon(_answers[i] == o
                          ? Icons.radio_button_checked
                          : Icons.radio_button_off),
                      title: Text(questions[i].options[o]),
                      onTap: () => setState(() => _answers[i] = o),
                    ),
                ],
              ),
            ),
          navyButton('Submit quiz', _saving ? null : _submit),
        ],
      ),
    );
  }
}