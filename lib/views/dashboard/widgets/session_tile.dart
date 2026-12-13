import 'package:flutter/material.dart';

import '../../../models/class_session.dart';
import '../../../theme/app_colors.dart';
import '../../../theme/app_text_styles.dart';
import '../../../utils/date_helpers.dart';

/// What the teacher can do with a session from its menu.
enum SessionAction { edit, cancel, delete }

/// One session row. Give it [onAction] to show the menu with Edit, Cancel
/// and Delete. Leave [onAction] out for a plain row (used on the home page).
class SessionTile extends StatelessWidget {
  const SessionTile({super.key, required this.session, this.onAction});

  final ClassSession session;
  final ValueChanged<SessionAction>? onAction;

  @override
  Widget build(BuildContext context) {
    final start = TimeOfDay.fromDateTime(session.startAt).format(context);
    final end = TimeOfDay.fromDateTime(session.endAt).format(context);

    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.border),
      ),
      child: Row(
        children: [
          Container(
            width: 44,
            height: 44,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: AppColors.tint,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(
              session.isCancelled
                  ? Icons.event_busy_outlined
                  : Icons.event_outlined,
              color: AppColors.accent,
              size: 22,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  session.classTitle,
                  style: AppText.cardTitle.copyWith(
                    fontSize: 14,
                    decoration:
                    session.isCancelled ? TextDecoration.lineThrough : null,
                  ),
                ),
                const SizedBox(height: 2),
                Text(DateHelpers.longDate(session.startAt),
                    style: AppText.small),
                Text(
                  '$start - $end',
                  style: AppText.small.copyWith(color: AppColors.accent),
                ),
                if (!session.isScheduled)
                  Text(session.isCancelled ? 'Cancelled' : 'Completed',
                      style: AppText.small),
                if (session.meetingLink.isNotEmpty)
                  Text(
                    session.meetingLink,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: AppText.link,
                  ),
              ],
            ),
          ),
          if (onAction != null)
            PopupMenuButton<SessionAction>(
              onSelected: onAction,
              icon: const Icon(Icons.more_vert, color: AppColors.navy),
              itemBuilder: (_) => [
                if (session.isScheduled)
                  const PopupMenuItem(
                    value: SessionAction.edit,
                    child: Text('Edit'),
                  ),
                if (session.isScheduled)
                  const PopupMenuItem(
                    value: SessionAction.cancel,
                    child: Text('Cancel session'),
                  ),
                const PopupMenuItem(
                  value: SessionAction.delete,
                  child: Text('Delete'),
                ),
              ],
            ),
        ],
      ),
    );
  }
}