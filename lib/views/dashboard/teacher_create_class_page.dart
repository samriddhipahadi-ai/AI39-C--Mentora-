import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

import '../../models/teacher_class.dart';
import '../../services/class_changes.dart';
import '../../services/class_service.dart';
import '../../theme/app_colors.dart';
import '../../theme/app_text_styles.dart';
import '../../utils/class_form_rules.dart';
import '../../utils/date_helpers.dart';
import '../widgets/form_field_box.dart';
import '../widgets/section_card.dart';
import 'widgets/page_header.dart';

/// Teacher "Create" tab: the "Create and schedule a class" form (story 4.2).
/// Saving now stores the class in Firestore as a draft.
class TeacherCreateClassPage extends StatefulWidget {
  const TeacherCreateClassPage({super.key, this.service});

  final ClassService? service;

  @override
  State<TeacherCreateClassPage> createState() => _TeacherCreateClassPageState();
}

class _TeacherCreateClassPageState extends State<TeacherCreateClassPage> {
  late final ClassService _service = widget.service ?? ClassService();

  final _formKey = GlobalKey<FormState>();
  final _title = TextEditingController();
  final _subject = TextEditingController();
  final _description = TextEditingController();
  final _price = TextEditingController();
  final _duration = TextEditingController(text: '60');
  final _maxStudents = TextEditingController(text: '20');
  String _type = 'Group';
  String _mode = 'Online';
  DateTime? _when;
  bool _saving = false;

  /// Goes up after a save, so the dropdowns are rebuilt with their first value.
  int _formVersion = 0;

  @override
  void dispose() {
    for (final c in [
      _title,
      _subject,
      _description,
      _price,
      _duration,
      _maxStudents,
    ]) {
      c.dispose();
    }
    super.dispose();
  }

  String? _teacherId() {
    try {
      return FirebaseAuth.instance.currentUser?.uid;
    } catch (_) {
      return null;
    }
  }

  void _message(String text) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(text)));
  }

  Future<void> _pickDateTime() async {
    final today = DateTime.now();
    final date = await showDatePicker(
      context: context,
      initialDate: today,
      firstDate: today,
      lastDate: today.add(const Duration(days: 365)),
    );
    if (date == null || !mounted) return;
    final time = await showTimePicker(
      context: context,
      initialTime: TimeOfDay.now(),
    );
    if (time == null || !mounted) return;
    setState(() {
      _when = DateTime(date.year, date.month, date.day, time.hour, time.minute);
    });
  }

  void _resetForm() {
    _formKey.currentState?.reset();
    setState(() {
      _title.clear();
      _subject.clear();
      _description.clear();
      _price.clear();
      _duration.text = '60';
      _maxStudents.text = '20';
      _type = 'Group';
      _mode = 'Online';
      _when = null;
      _formVersion++;
    });
  }

  Future<void> _submit() async {
    if (_saving) return;
    if (!_formKey.currentState!.validate()) return;
    if (_when == null) {
      _message('Choose a date and time.');
      return;
    }
    final teacherId = _teacherId();
    if (teacherId == null) {
      _message('Please sign in again.');
      return;
    }

    setState(() => _saving = true);
    try {
      await _service.create(
        teacherId: teacherId,
        title: _title.text,
        subject: _subject.text,
        description: _description.text,
        classType: _type,
        mode: _mode,
        price: ClassFormRules.parseNumber(_price.text),
        durationMinutes: ClassFormRules.parseNumber(_duration.text),
        maxStudents: ClassFormRules.parseNumber(_maxStudents.text),
        startsAt: _when,
      );
      if (!mounted) return;
      _resetForm();
      ClassChanges.notify();
      _message('Class saved as a draft.');
    } on ClassException catch (e) {
      if (!mounted) return;
      _message(e.message);
    } catch (_) {
      if (!mounted) return;
      _message('Could not save the class. Check your internet connection and try again.');
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  Widget _dropdown(String label, String value, List<String> options,
      ValueChanged<String> onChanged) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: AppText.bodyDark),
        const SizedBox(height: 8),
        DropdownButtonFormField<String>(
          key: ValueKey('$label-$_formVersion'),
          initialValue: value,
          isExpanded: true,
          items: [
            for (final o in options) DropdownMenuItem(value: o, child: Text(o)),
          ],
          onChanged: (v) {
            if (v != null) setState(() => onChanged(v));
          },
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final when = _when;
    final whenText = when == null
        ? 'Choose date and time'
        : '${DateHelpers.longDate(when)} · ${TimeOfDay.fromDateTime(when).format(context)}';

    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
      children: [
        const PageHeader(
          eyebrow: 'Teaching',
          title: 'Create a class.',
          subtitle: 'Fill in the details and save it as a draft.',
        ),
        Form(
          key: _formKey,
          child: SectionCard(
            title: 'Create and schedule a class',
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                FormFieldBox(
                  label: 'Class title',
                  controller: _title,
                  hint: 'e.g. Grade 12 Physics Revision',
                  validator: ClassFormRules.checkTitle,
                ),
                const SizedBox(height: 16),
                FormFieldBox(
                  label: 'Subject',
                  controller: _subject,
                  hint: 'e.g. Physics',
                  validator: ClassFormRules.checkSubject,
                ),
                const SizedBox(height: 16),
                Text('Description', style: AppText.bodyDark),
                const SizedBox(height: 8),
                TextFormField(
                  controller: _description,
                  maxLines: 4,
                  validator: ClassFormRules.checkDescription,
                  decoration: const InputDecoration(
                    hintText: 'Learning outcomes, topics and who this class is for...',
                  ),
                ),
                const SizedBox(height: 16),
                _dropdown('Class type', _type, TeacherClass.classTypes,
                        (v) => _type = v),
                const SizedBox(height: 16),
                _dropdown('Mode', _mode, TeacherClass.modes, (v) => _mode = v),
                const SizedBox(height: 16),
                FormFieldBox(
                  label: 'Price (Rs.)',
                  controller: _price,
                  hint: 'e.g. 1200',
                  keyboardType: TextInputType.number,
                  validator: (v) =>
                      ClassFormRules.checkPrice(ClassFormRules.parseNumber(v)),
                ),
                const SizedBox(height: 16),
                FormFieldBox(
                  label: 'Duration (minutes)',
                  controller: _duration,
                  hint: 'e.g. 60',
                  keyboardType: TextInputType.number,
                  validator: (v) => ClassFormRules.checkDuration(
                      ClassFormRules.parseNumber(v)),
                ),
                const SizedBox(height: 16),
                FormFieldBox(
                  label: 'Maximum students',
                  controller: _maxStudents,
                  hint: 'e.g. 20',
                  keyboardType: TextInputType.number,
                  validator: (v) => ClassFormRules.checkMaxStudents(
                      ClassFormRules.parseNumber(v)),
                ),
                const SizedBox(height: 16),
                Text('Date and time', style: AppText.bodyDark),
                const SizedBox(height: 8),
                SizedBox(
                  width: double.infinity,
                  height: 52,
                  child: OutlinedButton.icon(
                    style: OutlinedButton.styleFrom(
                      foregroundColor: AppColors.navy,
                      alignment: Alignment.centerLeft,
                      side: const BorderSide(color: AppColors.border),
                      shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(13)),
                    ),
                    onPressed: _pickDateTime,
                    icon: const Icon(Icons.calendar_today_outlined, size: 18),
                    label: Text(whenText),
                  ),
                ),
                const SizedBox(height: 20),
                SizedBox(
                  width: double.infinity,
                  height: 52,
                  child: FilledButton(
                    style: FilledButton.styleFrom(
                      backgroundColor: AppColors.navy,
                      shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(13)),
                    ),
                    onPressed: _saving ? null : _submit,
                    child: _saving
                        ? const SizedBox(
                      width: 22,
                      height: 22,
                      child: CircularProgressIndicator(
                          strokeWidth: 2, color: Colors.white),
                    )
                        : Text('Create draft class', style: AppText.button),
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}