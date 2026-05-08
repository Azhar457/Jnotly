import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../../data/models/note_model.dart';
import '../../data/models/status_model.dart';
import '../../core/utils/status_calculator.dart';

/// Note card widget for dashboard list — theme aware.
class NoteCardWidget extends StatelessWidget {
  final NoteModel note;
  final StatusModel? status;
  final VoidCallback onTap;

  const NoteCardWidget({
    super.key,
    required this.note,
    this.status,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final statusColor = status != null ? Color(status!.colorValue) : cs.primary;
    final statusName = status?.name ?? 'Planned';
    final countdown = StatusCalculator.getCountdownText(note.eventDate);
    final dateFormat = DateFormat('dd MMM yyyy', 'id');

    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: cs.surfaceContainerLowest,
          borderRadius: BorderRadius.circular(16),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Status badge + countdown
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                  decoration: BoxDecoration(color: statusColor.withAlpha(30), borderRadius: BorderRadius.circular(9999)),
                  child: Text(statusName, style: TextStyle(fontSize: 10, fontWeight: FontWeight.w800, color: statusColor, letterSpacing: 0.5)),
                ),
                Text(countdown, style: TextStyle(fontSize: 12, fontWeight: FontWeight.w700, color: statusColor)),
              ],
            ),
            const SizedBox(height: 12),

            // Title
            Text(note.title, style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700, color: cs.onSurface), maxLines: 1, overflow: TextOverflow.ellipsis),
            const SizedBox(height: 4),

            // Description preview
            if (note.description.isNotEmpty)
              Text(note.description, style: TextStyle(fontSize: 13, color: cs.onSurfaceVariant, height: 1.4), maxLines: 2, overflow: TextOverflow.ellipsis),

            const SizedBox(height: 12),

            // Date + multi-day badge
            Row(
              children: [
                Icon(Icons.calendar_today, size: 14, color: cs.onSurfaceVariant),
                const SizedBox(width: 6),
                Text(
                  note.isMultiDay
                      ? '${dateFormat.format(note.eventDate)} - ${dateFormat.format(note.eventEndDate!)}'
                      : dateFormat.format(note.eventDate),
                  style: TextStyle(fontSize: 12, color: cs.onSurfaceVariant),
                ),
                if (note.isMultiDay) ...[
                  const SizedBox(width: 8),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                    decoration: BoxDecoration(color: cs.primary.withAlpha(15), borderRadius: BorderRadius.circular(4)),
                    child: Text('${note.eventDurationDays} hari', style: TextStyle(fontSize: 9, fontWeight: FontWeight.w700, color: cs.primary)),
                  ),
                ],
              ],
            ),
          ],
        ),
      ),
    );
  }
}
