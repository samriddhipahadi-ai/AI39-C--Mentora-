import 'package:flutter/material.dart';

import '../../../models/class_session.dart';
import '../../../models/class_summary.dart';
import '../../../services/schedule_service.dart';
import '../../../theme/app_colors.dart';
import '../../../theme/app_text_styles.dart';
import '../../../utils/date_helpers.dart';
import '../../../utils/schedule_rules.dart';
import '../../widgets/form_field_box.dart';

/// Opens the "Add session" / "Edit session" form.
/// Returns true when a session was saved.
Future<bool?> showScheduleForm(
    BuildContext context, {
      required String teacherId,
      required List<ClassSummary> classes,
      required ScheduleService service,
      ClassSession? existing,
    }) {
  return showDialog<bool>(
    context: context,
    barrierDismissible: false,
    builder: (_) => _ScheduleFormDialog(
      teacherId: teacherId,
      classes: classes,
      service: service,
      existing: existing,
    ),
  );
}

class _ScheduleFormDialog extends StatefulWidget {
  const _ScheduleFormDialog({
    required this.teacherId,
    required this.classes,
    required this.service,
    this.existing,
  });

  final String teacherId;
  final List<ClassSummary> classes;
  final ScheduleService service;
  final ClassSession? existing;

  @override
  State<_ScheduleFormDialog> createState() => _ScheduleFormDialogState();
}

class _ScheduleFormDialogState extends State<_ScheduleFormDialog> {
  final _formKey = GlobalKey<FormState>();
  final _link = TextEditingController();
  final _notes = TextEditingController();

  String? _classId;
  DateTime? _date;
  TimeOfDay? _startTime;
  TimeOfDay? _endTime;
  String? _timeError;
  String? _serverError;
  bool _saving = false;

  bool get _isEdit => widget.existing != null;

  @override
  void initState() {
    super.initState();
    final s = widget.existing;
    if (s != null) {
      _classId = s.classId;
      _date = DateTime(s.startAt.year, s.startAt.month, s.startAt.day);
      _startTime = TimeOfDay.fromDateTime(s.startAt);
      _endTime = TimeOfDay.fromDateTime(s.endAt);
      _link.text = s.meetingLink;
      _notes.text = s.notes;
    }
  }

  @override
  void dispose() {
    _link.dispose();
    _notes.dispose();
    super.dispose();
  }

  DateTime _combine(DateTime date, TimeOfDay time) =>
      DateTime(date.year, date.month, date.day, time.hour, time.minute);

  Future<void> _pickDate() async {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final current = _date;
    // When editing an old session, its date can be before today.
    final first = (current != null && current.isBefore(today)) ? current : today;

    final picked = await showDatePicker(
      context: context,
      initialDate: current ?? today,
      firstDate: first,
      lastDate: today.add(const Duration(days: 365)),
    );
    if (picked != null) setState(() => _date = picked);
  }

  Future<void> _pickTime({required bool isStart}) async {
    final picked = await showTimePicker(
      context: context,
      initialTime: (isStart ? _startTime : _endTime) ?? TimeOfDay.now(),
    );
    if (picked == null) return;
    setState(() {
      if (isStart) {
        _startTime = picked;
      } else {
        _endTime = picked;
      }
    });
  }

  Future<void> _save() async {
    setState(() {
      _serverError = null;
      _timeError = null;
    });

    final formOk = _formKey.currentState!.validate();

    if (_date == null || _startTime == null || _endTime == null) {
      setState(() => _timeError = 'Choose a date, a start time and an end time');
      return;
    }
    if (!formOk) return;

    final start = _combine(_date!, _startTime!);
    final end = _combine(_date!, _endTime!);

    setState(() => _saving = true);
    try {
      final existing = widget.existing;
      if (existing == null) {
        final chosen = widget.classes.firstWhere((c) => c.id == _classId);
        await widget.service.create(
          teacherId: widget.teacherId,
          classId: _classId,
          classTitle: chosen.title,
          start: start,
          end: end,
          meetingLink: _link.text,
          notes: _notes.text,
        );
      } else {
        await widget.service.update(
          existing,
          start: start,
          end: end,
          meetingLink: _link.text,
          notes: _notes.text,
        );
      }
      if (!mounted) return;
      Navigator.of(context).pop(true);
    } on ScheduleException catch (e) {
      if (!mounted) return;
      setState(() {
        _saving = false;
        _serverError = e.message;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _saving = false;
        _serverError =
        'Could not save. Check your internet connection and try again.';
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      backgroundColor: Colors.white,
      title: Text(_isEdit ? 'Edit session' : 'Add session',
          style: AppText.sectionTitle),
      content: SizedBox(
        width: 400,
        child: Form(
          key: _formKey,
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Class', style: AppText.bodyDark),
                const SizedBox(height: 8),
                DropdownButtonFormField<String>(
                  initialValue: _classId,
                  isExpanded: true,
                  hint: const Text('Choose a class'),
                  items: [
                    for (final c in widget.classes)
                      DropdownMenuItem(
                        value: c.id,
                        child: Text(c.title, overflow: TextOverflow.ellipsis),
                      ),
                  ],
                  // The class of an existing session cannot be changed.
                  onChanged:
                  _isEdit ? null : (v) => setState(() => _classId = v),
                  validator: ScheduleRules.checkClass,
                ),
                const SizedBox(height: 16),
                Text('Date and time', style: AppText.bodyDark),
                const SizedBox(height: 8),
                SizedBox(
                  width: double.infinity,
                  height: 48,
                  child: OutlinedButton.icon(
                    style: _outlinedStyle(),
                    onPressed: _pickDate,
                    icon: const Icon(Icons.calendar_today_outlined, size: 18),
                    label: Text(_date == null
                        ? 'Choose a date'
                        : DateHelpers.longDate(_date!)),
                  ),
                ),
                const SizedBox(height: 8),
                Row(
                  children: [
                    Expanded(
                      child: SizedBox(
                        height: 48,
                        child: OutlinedButton.icon(
                          style: _outlinedStyle(),
                          onPressed: () => _pickTime(isStart: true),
                          icon: const Icon(Icons.schedule, size: 18),
                          label: Text(_startTime == null
                              ? 'Start'
                              : _startTime!.format(context)),
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: SizedBox(
                        height: 48,
                        child: OutlinedButton.icon(
                          style: _outlinedStyle(),
                          onPressed: () => _pickTime(isStart: false),
                          icon: const Icon(Icons.schedule, size: 18),
                          label: Text(_endTime == null
                              ? 'End'
                              : _endTime!.format(context)),
                        ),
                      ),
                    ),
                  ],
                ),
                if (_timeError != null)
                  Padding(
                    padding: const EdgeInsets.only(top: 8),
                    child: Text(
                      _timeError!,
                      style: TextStyle(color: Theme.of(context).colorScheme.error),
                    ),
                  ),
                const SizedBox(height: 16),
                FormFieldBox(
                  label: 'Meeting link (optional)',
                  controller: _link,
                  hint: 'https://meet.jit.si/...',
                  keyboardType: TextInputType.url,
                  validator: ScheduleRules.checkLink,
                ),
                const SizedBox(height: 16),
                Text('Notes (optional)', style: AppText.bodyDark),
                const SizedBox(height: 8),
                TextFormField(
                  controller: _notes,
                  maxLines: 2,
                  validator: ScheduleRules.checkNotes,
                  decoration: const InputDecoration(
                    hintText: 'Topics to cover, things to bring...',
                  ),
                ),
                if (_serverError != null)
                  Padding(
                    padding: const EdgeInsets.only(top: 12),
                    child: Text(
                      _serverError!,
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

  ButtonStyle _outlinedStyle() => OutlinedButton.styleFrom(
    foregroundColor: AppColors.navy,
    alignment: Alignment.centerLeft,
    side: const BorderSide(color: AppColors.border),
    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(13)),
  );
}