import 'package:file_selector/file_selector.dart';
import 'package:flutter/material.dart';

import '../../../models/classwork.dart';
import '../../../services/classwork_repository.dart';
import '../../../theme/app_text_styles.dart';
import '../../widgets/form_field_box.dart';
import '../../widgets/section_card.dart';
import 'class_picker.dart';

class MaterialForm extends StatefulWidget {
  const MaterialForm({super.key, required this.classes});
  final List<ClassRoom> classes;

  @override
  State<MaterialForm> createState() => _MaterialFormState();
}

class _MaterialFormState extends State<MaterialForm> {
  /// Firestore documents must stay under 1 MB.
  static const _maxBytes = 700 * 1000;

  final _formKey = GlobalKey<FormState>();
  final _title = TextEditingController();
  final _description = TextEditingController();
  String? _classId;
  XFile? _file;
  bool _saving = false;

  @override
  void dispose() {
    _title.dispose();
    _description.dispose();
    super.dispose();
  }

  Future<void> _pick() async {
    final file = await openFile();
    if (file != null && mounted) setState(() => _file = file);
  }

  void _say(String text) =>
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(text)));

  Future<void> _upload() async {
    if (!_formKey.currentState!.validate()) return;
    final file = _file;
    if (file == null) return _say('Choose a file.');
    setState(() => _saving = true);
    try {
      if (await file.length() > _maxBytes) {
        if (mounted) _say('File must be smaller than 700 KB.');
      } else {
        await ClassworkRepository.instance.uploadMaterial(
          widget.classes.firstWhere((c) => c.id == _classId),
          _title.text.trim(),
          _description.text.trim(),
          file.name,
          await file.readAsBytes(),
        );
        if (!mounted) return;
        _title.clear();
        _description.clear();
        _file = null;
        _say('Material uploaded.');
      }
    } catch (_) {
      if (mounted) _say('Could not upload the material.');
    }
    if (mounted) setState(() => _saving = false);
  }

  @override
  Widget build(BuildContext context) {
    return Form(
      key: _formKey,
      child: SectionCard(
        title: 'Upload course material',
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
              label: 'Material title',
              controller: _title,
              hint: 'e.g. Chapter 4 practice sheet',
              validator: (v) => (v ?? '').trim().isEmpty ? 'Title is required' : null,
            ),
            const SizedBox(height: 14),
            Text('Description', style: AppText.bodyDark),
            const SizedBox(height: 8),
            TextFormField(
              controller: _description,
              maxLines: 4,
              decoration: const InputDecoration(
                  hintText: 'Tell students what this material covers...'),
            ),
            const SizedBox(height: 14),
            Text('File', style: AppText.bodyDark),
            const SizedBox(height: 8),
            OutlinedButton.icon(
              onPressed: _pick,
              icon: const Icon(Icons.attach_file),
              label: Text(_file?.name ?? 'Choose file'),
            ),
            const SizedBox(height: 16),
            navyButton('Upload for students', _saving ? null : _upload),
          ],
        ),
      ),
    );
  }
}