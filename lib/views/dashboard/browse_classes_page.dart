import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

import '../../models/enrollment.dart';
import '../../services/browse_class_service.dart';
import '../../services/enrollment_service.dart';
import '../../services/profile_store.dart';
import '../../theme/app_colors.dart';
import '../../theme/app_text_styles.dart';
import '../../utils/date_helpers.dart';
import '../widgets/empty_state.dart';

/// Story 6.1: a student browses approved classes and asks to join one.
class BrowseClassesPage extends StatefulWidget {
  const BrowseClassesPage({
    super.key,
    this.classService,
    this.enrollmentService,
  });

  final BrowseClassService? classService;
  final EnrollmentService? enrollmentService;

  @override
  State<BrowseClassesPage> createState() => _BrowseClassesPageState();
}

class _BrowseClassesPageState extends State<BrowseClassesPage> {
  late final BrowseClassService _classes =
      widget.classService ?? BrowseClassService();
  late final EnrollmentService _enrol =
      widget.enrollmentService ?? EnrollmentService();

  String? _busyClassId;

  String? _uid() {
    try {
      return FirebaseAuth.instance.currentUser?.uid;
    } catch (_) {
      return null;
    }
  }

  void _toast(String message) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message)));
  }

  Future<void> _request(BrowseClass c) async {
    final uid = _uid();
    if (uid == null) {
      _toast('Please sign in again.');
      return;
    }
    final profile = ProfileStore.instance.current;

    setState(() => _busyClassId = c.id);
    try {
      await _enrol.request(
        classId: c.id,
        classTitle: c.title,
        teacherId: c.teacherId,
        teacherName: c.teacherName,
        studentId: uid,
        studentName: profile?.name ?? '',
        studentEmail: profile?.email ?? '',
      );
      if (!mounted) return;
      _toast('Request sent to the teacher');
    } on EnrollmentException catch (e) {
      if (!mounted) return;
      _toast(e.message);
    } catch (_) {
      if (!mounted) return;
      _toast('Could not send the request. Please try again.');
    } finally {
      if (mounted) setState(() => _busyClassId = null);
    }
  }

  Widget _badge(String label, Color background, Color color) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: background,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(label, style: AppText.chip.copyWith(color: color)),
    );
  }

  Widget _action(BrowseClass c, Enrollment? e) {
    if (e != null && e.isPending) {
      return _badge('Requested', AppColors.tint, AppColors.accent);
    }
    if (e != null && e.isApproved) {
      return _badge('Enrolled', AppColors.successTint, AppColors.success);
    }
    final busy = _busyClassId == c.id;
    return FilledButton(
      style: FilledButton.styleFrom(backgroundColor: AppColors.navy),
      onPressed: busy ? null : () => _request(c),
      child: Text(e == null ? 'Request to enrol' : 'Request again',
          style: AppText.button),
    );
  }

  Widget _card(BrowseClass c, Enrollment? e) {
    final start = c.startsAt;
    final when = start == null
        ? 'No date set'
        : '${DateHelpers.longDate(start)} · ${TimeOfDay.fromDateTime(start).format(context)}';

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (c.subject.isNotEmpty)
            Text(c.subject.toUpperCase(), style: AppText.eyebrow),
          const SizedBox(height: 4),
          Text(c.title, style: AppText.cardTitle.copyWith(fontSize: 15)),
          const SizedBox(height: 2),
          if (c.teacherName.isNotEmpty)
            Text('Teacher: ${c.teacherName}', style: AppText.small),
          Text('${c.mode} · Rs. ${c.price}', style: AppText.small),
          Text(when, style: AppText.small),
          const SizedBox(height: 10),
          Align(alignment: Alignment.centerRight, child: _action(c, e)),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final uid = _uid();

    return Scaffold(
      backgroundColor: AppColors.pale,
      appBar: AppBar(title: const Text('Browse classes')),
      body: StreamBuilder<List<BrowseClass>>(
        stream: _classes.watchApproved(),
        builder: (context, classSnap) {
          if (classSnap.hasError) {
            return const Padding(
              padding: EdgeInsets.all(20),
              child: EmptyState(
                title: 'Could not load classes',
                message: 'Check your internet connection and try again.',
              ),
            );
          }
          if (!classSnap.hasData) {
            return const Center(
                child: CircularProgressIndicator(color: AppColors.navy));
          }
          final classes = classSnap.data!;
          if (classes.isEmpty) {
            return const Padding(
              padding: EdgeInsets.all(20),
              child: EmptyState(
                title: 'No classes yet',
                message: 'Approved classes will show here.',
              ),
            );
          }

          return StreamBuilder<List<Enrollment>>(
            stream: uid == null
                ? Stream<List<Enrollment>>.empty()
                : _enrol.watchForStudent(uid),
            builder: (context, enrolSnap) {
              final mine = {
                for (final e in enrolSnap.data ?? <Enrollment>[]) e.classId: e,
              };
              return ListView(
                padding: const EdgeInsets.all(20),
                children: [for (final c in classes) _card(c, mine[c.id])],
              );
            },
          );
        },
      ),
    );
  }
}