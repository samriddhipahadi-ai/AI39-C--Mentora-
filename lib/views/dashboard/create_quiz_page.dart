import 'package:flutter/material.dart';

import '../../models/classwork.dart';
import '../../services/classwork_repository.dart';
import '../../theme/app_colors.dart';
import '../../theme/app_text_styles.dart';
import '../widgets/form_field_box.dart';
import 'widgets/class_picker.dart';

class _Question {
  final text = TextEditingController();
  final options = List.generate(4, (_) => TextEditingController());
  int correct = 0;

  void dispose() {
    text.dispose();
    for (final o in options) {
      o.dispose();
    }
  }
}

/// Pop-up form: "Create a quiz".
class CreateQuizDialog extends StatefulWidget {
  const CreateQuizDialog({super.key, required this.classes});
  final List<ClassRoom> classes;

  @override
  State<CreateQuizDialog> createState() => _CreateQuizDialogState();
}

class _CreateQuizDialogState extends State<CreateQuizDialog> {
  final _formKey = GlobalKey<FormState>();
  final _title = TextEditingController();
  final _questions = [_Question()];
  String? _classId;
  bool _saving = false;

  @override
  void dispose() {
    _title.dispose();
    for (final q in _questions) {
      q.dispose();
    }
    super.dispose();
  }

  String? _required(String? v) => (v == null || v.trim().isEmpty) ? 'Required' : null;

  Future<void> _publish() async {
    if (!_formKey.currentState!.validate()) return;
    final messenger = ScaffoldMessenger.of(context);
    final navigator = Navigator.of(context);
    setState(() => _saving = true);
    try {
      await ClassworkRepository.instance.publishQuiz(
        widget.classes.firstWhere((c) => c.id == _classId),
        _title.text.trim(),
        [
          for (final q in _questions)
            QuizQuestion(
              text: q.text.text.trim(),
              options: [for (final o in q.options) o.text.trim()],
              correct: q.correct,
            ),
        ],
      );
      navigator.pop();
      messenger.showSnackBar(const SnackBar(content: Text('Quiz published.')));
    } catch (_) {
      if (mounted) setState(() => _saving = false);
      messenger.showSnackBar(const SnackBar(content: Text('Could not publish the quiz.')));
    }
  }

  Widget _questionBox(int i) {
    final q = _questions[i];
    return Container(
      margin: const EdgeInsets.only(top: 16),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AppColors.pale,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Question ${i + 1}', style: AppText.cardTitle),
          const SizedBox(height: 10),
          FormFieldBox(label: 'Question text', controller: q.text, validator: _required),
          for (var o = 0; o < 4; o++) ...[
            const SizedBox(height: 10),
            FormFieldBox(
              label: 'Option ${'ABCD'[o]}',
              controller: q.options[o],
              validator: _required,
            ),
          ],
          const SizedBox(height: 10),
          Text('Correct answer', style: AppText.bodyDark),
          DropdownButton<int>(
            value: q.correct,
            items: [
              for (var o = 0; o < 4; o++)
                DropdownMenuItem(value: o, child: Text('Option ${'ABCD'[o]}')),
            ],
            onChanged: (v) => setState(() => q.correct = v!),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Dialog(
      backgroundColor: Colors.white,
      insetPadding: const EdgeInsets.all(16),
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(18),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(child: Text('Create a quiz', style: AppText.sectionTitle)),
                  OutlinedButton(
                    onPressed: () => Navigator.pop(context),
                    child: const Text('Close'),
                  ),
                ],
              ),
              Text('Write multiple-choice questions and publish them to one class.',
                  style: AppText.body),
              const Divider(height: 28),
              ClassPicker(
                classes: widget.classes,
                value: _classId,
                onChanged: (v) => _classId = v,
              ),
              const SizedBox(height: 14),
              FormFieldBox(
                label: 'Quiz title',
                controller: _title,
                hint: 'e.g. Mechanics checkpoint',
                validator: _required,
              ),
              for (var i = 0; i < _questions.length; i++) _questionBox(i),
              const SizedBox(height: 14),
              OutlinedButton.icon(
                onPressed: () => setState(() => _questions.add(_Question())),
                icon: const Icon(Icons.add),
                label: const Text('Add question'),
              ),
              const SizedBox(height: 10),
              Text(
                  'Students get one graded submission. Published questions cannot be edited.',
                  style: AppText.body),
              const SizedBox(height: 14),
              navyButton('Publish quiz', _saving ? null : _publish),
            ],
          ),
        ),
      ),
    );
  }
}