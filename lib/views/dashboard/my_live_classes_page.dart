import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../models/enrollment.dart';
import '../../services/enrollment_service.dart';
import '../../services/meeting_service.dart';
import '../../theme/app_colors.dart';
import '../../theme/app_text_styles.dart';
import '../widgets/empty_state.dart';

/// Story 6.3: an enrolled student joins a class when the teacher starts it.
class MyLiveClassesPage extends StatelessWidget {
  const MyLiveClassesPage({super.key, this.enrollments, this.meetings});

  final EnrollmentService? enrollments;
  final MeetingService? meetings;

  String? _uid() {
    try {
      return FirebaseAuth.instance.currentUser?.uid;
    } catch (_) {
      return null;
    }
  }

  @override
  Widget build(BuildContext context) {
    final enrol = enrollments ?? EnrollmentService();
    final meet = meetings ?? MeetingService();
    final uid = _uid();

    return Scaffold(
      backgroundColor: AppColors.pale,
      appBar: AppBar(title: const Text('My live classes')),
      body: uid == null
          ? const Center(child: Text('Please sign in again.'))
          : StreamBuilder<List<Enrollment>>(
        stream: enrol.watchForStudent(uid),
        builder: (context, snapshot) {
          if (snapshot.hasError) {
            return const Center(child: Text('Could not load classes.'));
          }
          if (!snapshot.hasData) {
            return const Center(
                child:
                CircularProgressIndicator(color: AppColors.navy));
          }
          final enrolled =
          snapshot.data!.where((e) => e.isApproved).toList();
          if (enrolled.isEmpty) {
            return const Padding(
              padding: EdgeInsets.all(20),
              child: EmptyState(
                title: 'No enrolled classes',
                message:
                'Your classes appear here after a teacher approves your request.',
              ),
            );
          }
          return ListView(
            padding: const EdgeInsets.all(16),
            children: [
              for (final e in enrolled)
                _JoinCard(enrollment: e, meetings: meet),
            ],
          );
        },
      ),
    );
  }
}

class _JoinCard extends StatelessWidget {
  const _JoinCard({required this.enrollment, required this.meetings});

  final Enrollment enrollment;
  final MeetingService meetings;

  Widget _status(String text) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
      decoration: BoxDecoration(
        color: AppColors.tint,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(text, style: AppText.chip.copyWith(color: AppColors.accent)),
    );
  }

  @override
  Widget build(BuildContext context) {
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
          Text(enrollment.classTitle,
              style: AppText.cardTitle.copyWith(fontSize: 15)),
          if (enrollment.teacherName.isNotEmpty)
            Text('Teacher: ${enrollment.teacherName}', style: AppText.small),
          const SizedBox(height: 10),
          StreamBuilder<MeetingInfo>(
            stream: meetings.watchMeeting(enrollment.classId),
            builder: (context, snapshot) {
              final info = snapshot.data;
              if (info == null) {
                return Text('Checking class status...', style: AppText.small);
              }
              if (!info.isLive) {
                return _status(info.isEnded ? 'Class ended' : 'Not live yet');
              }
              return Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  SelectableText(info.link, style: AppText.small),
                  const SizedBox(height: 8),
                  SizedBox(
                    width: double.infinity,
                    child: FilledButton.icon(
                      style: FilledButton.styleFrom(
                          backgroundColor: AppColors.navy),
                      onPressed: () async {
                        await Clipboard.setData(
                            ClipboardData(text: info.link));
                        if (!context.mounted) return;
                        ScaffoldMessenger.of(context)
                          ..hideCurrentSnackBar()
                          ..showSnackBar(const SnackBar(
                              content: Text(
                                  'Link copied. Paste it in your browser to join.')));
                      },
                      icon: const Icon(Icons.videocam, size: 18),
                      label: const Text('Join class'),
                    ),
                  ),
                ],
              );
            },
          ),
        ],
      ),
    );
  }
}