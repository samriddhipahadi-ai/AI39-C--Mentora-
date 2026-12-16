import 'package:flutter/material.dart';

import '../../../models/teacher_class.dart';
import '../../../services/class_manage_service.dart';
import '../../../services/class_service.dart';
import '../../../theme/app_colors.dart';
import '../../../theme/app_text_styles.dart';
import '../../../utils/class_form_rules.dart';
import '../../../utils/date_helpers.dart';
import '../../widgets/form_field_box.dart';

/// Opens the "Edit class" form (story 4.3).
/// Returns true when the class was saved.
Future<bool?> showClassEditDialog(
    BuildContext context, {
      required TeacherClass item,
      required ClassManageService service,
    }) {
  return showDialog<bool>(
    context: context,
    barrierDismissible: false,
    builder: (_) => _ClassEditDialog(item: item, service: service),
  );
}

class _ClassEditDialog extends StatefulWidget {
  const _ClassEditDialog({required this.item, required this.service});

  final TeacherClass item;
  final ClassManageService service;

  @override
  State<_ClassEditDialog> createState() => _ClassEditDialogState();
}

class _ClassEditDialogState extends State<_ClassEditDialog> {
  final _formKey = GlobalKey<FormState>();
  late final _title = TextEditingController(text: widget.item.title);
  late final _subject = TextEditingController(text: widget.item.subject);
  late final _description =
  TextEditingController(text: widget.item.description);
  late final _price = TextEditingController(text: '${widget.item.price}');
  late final _duration =
  TextEditingController(text: '${widget.item.durationMinutes}');
  late final _maxStudents =
  TextEditingController(text: '${widget.item.maxStudents}');

  late String _type = TeacherClass.classTypes.contains(widget.item.classType)
      ? widget.item.classType
      : TeacherClass.classTypes.first;
  late String _mode = TeacherClass.modes.contains(widget.item.mode)
      ? widget.item.mode
      : TeacherClass.modes.first;
  late DateTime? _when = widget.item.startsAt;

  String? _error;
  bool _saving = false;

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

  Future<void> _pickDateTime() async {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final current = _when;
    // An old class can have a date before today.
    final first = (current != null && current.isBefore(today))
        ? DateTime(current.year, current.month, current.day)
        : today;

    final date = await showDatePicker(
      context: context,
      initialDate: current ?? today,
      firstDate: first,
      lastDate: today.add(const Duration(days: 365)),
    );
    if (date == null || !mounted) return;
    final time = await showTimePicker(
      context: context,
      initialTime:
      current != null ? TimeOfDay.fromDateTime(current) : TimeOfDay.now(),
    );
    if (time == null || !mounted) return;
    setState(() {
      _when = DateTime(date.year, date.month, date.day, time.hour, time.minute);
    });
  }

  Future<void> _save() async {
    setState(() => _error = null);
    if (!_formKey.currentState!.validate()) return;

    setState(() => _saving = true);
    try {
      await widget.service.edit(
        widget.item,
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
      Navigator.of(context).pop(true);
    } on ClassException catch (e) {
      if (!mounted) return;
      setState(() {
        _saving = false;
        _error = e.message;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _saving = false;
        _error = 'Could not save. Check your internet connection and try again.';
      });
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

    return AlertDialog(
      backgroundColor: Colors.white,
      title: Text('Edit class', style: AppText.sectionTitle),
      content: SizedBox(
        width: 400,
        child: Form(
          key: _formKey,
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                FormFieldBox(
                  label: 'Class title',
                  controller: _title,
                  validator: ClassFormRules.checkTitle,
                ),
                const SizedBox(height: 16),
                FormFieldBox(
                  label: 'Subject',
                  controller: _subject,
                  validator: ClassFormRules.checkSubject,
                ),
                const SizedBox(height: 16),
                Text('Description', style: AppText.bodyDark),
                const SizedBox(height: 8),
                TextFormField(
                  controller: _description,
                  maxLines: 3,
                  validator: ClassFormRules.checkDescription,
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
                  keyboardType: TextInputType.number,
                  validator: (v) =>
                      ClassFormRules.checkPrice(ClassFormRules.parseNumber(v)),
                ),
                const SizedBox(height: 16),
                FormFieldBox(
                  label: 'Duration (minutes)',
                  controller: _duration,
                  keyboardType: TextInputType.number,
                  validator: (v) => ClassFormRules.checkDuration(
                      ClassFormRules.parseNumber(v)),
                ),
                const SizedBox(height: 16),
                FormFieldBox(
                  label: 'Maximum students',
                  controller: _maxStudents,
                  keyboardType: TextInputType.number,
                  validator: (v) => ClassFormRules.checkMaxStudents(
                      ClassFormRules.parseNumber(v)),
                ),
                const SizedBox(height: 16),
                Text('Date and time', style: AppText.bodyDark),
                const SizedBox(height: 8),
                SizedBox(
                  width: double.infinity,
                  height: 48,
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
                if (_error != null)
                  Padding(
                    padding: const EdgeInsets.only(top: 12),
                    child: Text(
                      _error!,
                      style: TextStyle(color: Theme.of(context).colorScheme.error),
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: _saving ? null : () => Navigator.of(context).pop(false),
          child: const Text('Cancel'),
        ),
        FilledButton(
          style: FilledButton.styleFrom(backgroundColor: AppColors.navy),
          onPressed: _saving ? null : _save,
          child: _saving
              ? const SizedBox(
            width: 18,
            height: 18,
            child: CircularProgressIndicator(
                strokeWidth: 2, color: Colors.white),
          )
              : const Text('Save'),
        ),
      ],
    );
  }
}