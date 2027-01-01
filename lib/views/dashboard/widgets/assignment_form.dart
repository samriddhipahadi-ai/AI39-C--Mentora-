import 'package:flutter/material.dart';

import '../../../models/classwork.dart';
import '../../../services/classwork_repository.dart';
import '../../../theme/app_text_styles.dart';
import '../../widgets/form_field_box.dart';
import '../../widgets/section_card.dart';
import 'class_picker.dart';

class AssignmentForm extends StatefulWidget {
  const AssignmentForm({super.key, required this.classes});
  final List<ClassRoom> classes;

  @override
  State<AssignmentForm> createState() => _AssignmentFormState();
}

class _AssignmentFormState extends State<AssignmentForm> {
  final _formKey = GlobalKey<FormState>();
  final _title = TextEditingController();
  final _note = TextEditingController();
  String? _classId;
  bool _saving = false;

  @override
  void dispose() {
    _title.dispose();
    _note.dispose();
    super.dispose();
  }

  Future<void> _share() async {
    if (!_formKey.currentState!.validate()) return;
    final messenger = ScaffoldMessenger.of(context);
    setState(() => _saving = true);
    try {
      await ClassworkRepository.instance.createAssignment(
        widget.classes.firstWhere((c) => c.id == _classId),
        _title.text.trim(),
        _note.text.trim(),
      );
      if (!mounted) return;
      _title.clear();
      _note.clear();
      messenger.showSnackBar(const SnackBar(content: Text('Assignment saved.')));
    } catch (_) {
      messenger.showSnackBar(const SnackBar(content: Text('Could not save the assignment.')));
    }
    if (mounted) setState(() => _saving = false);
  }

  @override
  Widget build(BuildContext context) {
    return Form(
      key: _formKey,
      child: SectionCard(
        title: 'Create Assignment',
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            ClassPicker(
              classes: widget.classes,
              value: _classId,
              onChanged: (v) => _classId = v,
            ),
            const SizedBox(height: 14),
            FormFieldBox(
              label: 'Assignment title',
              controller: _title,
              hint: 'e.g. Electrostatics revision',
              validator: (v) => (v ?? '').trim().isEmpty ? 'Title is required' : null,
            ),
            const SizedBox(height: 14),
            Text('Note', style: AppText.bodyDark),
            const SizedBox(height: 8),
            TextFormField(
              controller: _note,
              maxLines: 4,
              decoration: const InputDecoration(
                  hintText: 'Add key ideas, homework or revision guidance...'),
            ),
            const SizedBox(height: 16),
            navyButton('Share with students', _saving ? null : _share),
          ],
        ),
      ),
    );
  }
}