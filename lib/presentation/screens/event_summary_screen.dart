import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import '../providers/note_provider.dart';
import '../providers/catatan_provider.dart';
import '../../core/utils/status_calculator.dart';

/// Event Summary screen — shows all catatan for an event grouped by category.
class EventSummaryScreen extends StatelessWidget {
  const EventSummaryScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final noteId = ModalRoute.of(context)?.settings.arguments as String?;
    if (noteId == null) return Scaffold(body: Center(child: Text('Acara tidak ditemukan')));

    final noteProvider = context.watch<NoteProvider>();
    final catatanProvider = context.watch<CatatanProvider>();
    final note = noteProvider.getNoteById(noteId);
    if (note == null) return Scaffold(body: Center(child: Text('Acara tidak ditemukan')));

    final grouped = catatanProvider.getCatatanGrouped(noteId);
    final totalCount = catatanProvider.getTotalCount(noteId);
    final doneCount = catatanProvider.getCompletedCount(noteId);
    final progress = catatanProvider.getProgress(noteId);
    final status = noteProvider.getStatusForNote(note);
    final statusColor = status != null ? Color(status.colorValue) : cs.primary;
    final dateFormat = DateFormat('dd MMM yyyy', 'id');

    return Scaffold(
      backgroundColor: cs.surface,
      appBar: AppBar(
        backgroundColor: cs.surfaceContainerLowest,
        leading: IconButton(icon: Icon(Icons.arrow_back, color: cs.onSurface), onPressed: () => Navigator.pop(context)),
        title: Text('Summary Acara', style: TextStyle(fontWeight: FontWeight.w700, color: cs.onSurface, fontSize: 18)),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Event header
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(color: statusColor.withAlpha(15), borderRadius: BorderRadius.circular(16)),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                    decoration: BoxDecoration(color: statusColor.withAlpha(30), borderRadius: BorderRadius.circular(9999)),
                    child: Text(status?.name ?? 'Planned', style: TextStyle(fontSize: 10, fontWeight: FontWeight.w800, color: statusColor, letterSpacing: 1)),
                  ),
                  const SizedBox(height: 12),
                  Text(note.title, style: TextStyle(fontSize: 20, fontWeight: FontWeight.w800, color: cs.onSurface)),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      Icon(Icons.calendar_today, size: 14, color: cs.onSurfaceVariant),
                      const SizedBox(width: 6),
                      Text(
                        note.isMultiDay
                            ? '${dateFormat.format(note.eventDate)} - ${dateFormat.format(note.eventEndDate!)}'
                            : dateFormat.format(note.eventDate),
                        style: TextStyle(fontSize: 13, color: cs.onSurfaceVariant),
                      ),
                    ],
                  ),
                  const SizedBox(height: 4),
                  Text(StatusCalculator.getCountdownText(note.eventDate),
                      style: TextStyle(fontSize: 14, fontWeight: FontWeight.w700, color: statusColor)),
                ],
              ),
            ),
            const SizedBox(height: 24),

            // Overall progress
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(color: cs.surfaceContainerLowest, borderRadius: BorderRadius.circular(16)),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text('Progres Persiapan', style: TextStyle(fontSize: 14, fontWeight: FontWeight.w700, color: cs.onSurface)),
                      Text('$doneCount / $totalCount', style: TextStyle(fontSize: 14, fontWeight: FontWeight.w700, color: cs.primary)),
                    ],
                  ),
                  const SizedBox(height: 12),
                  ClipRRect(
                    borderRadius: BorderRadius.circular(4),
                    child: LinearProgressIndicator(
                      value: progress,
                      backgroundColor: cs.surfaceContainerHigh,
                      valueColor: AlwaysStoppedAnimation(cs.primary),
                      minHeight: 8,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text('${(progress * 100).toStringAsFixed(0)}% selesai', style: TextStyle(fontSize: 12, color: cs.onSurfaceVariant)),
                ],
              ),
            ),
            const SizedBox(height: 24),

            // Grouped by category
            if (grouped.isEmpty)
              Center(
                child: Padding(
                  padding: const EdgeInsets.symmetric(vertical: 32),
                  child: Column(
                    children: [
                      Icon(Icons.checklist, size: 48, color: cs.onSurfaceVariant.withAlpha(100)),
                      const SizedBox(height: 12),
                      Text('Belum ada catatan untuk acara ini', style: TextStyle(color: cs.onSurfaceVariant)),
                    ],
                  ),
                ),
              )
            else
              ...grouped.entries.map((entry) {
                final category = entry.key;
                final items = entry.value;
                final catDone = items.where((c) => c.isDone).length;
                return Padding(
                  padding: const EdgeInsets.only(bottom: 16),
                  child: Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(color: cs.surfaceContainerLowest, borderRadius: BorderRadius.circular(16)),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(category, style: TextStyle(fontSize: 14, fontWeight: FontWeight.w700, color: cs.onSurface)),
                            Text('$catDone/${items.length}', style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: cs.primary)),
                          ],
                        ),
                        const SizedBox(height: 12),
                        ...items.map((item) => Padding(
                              padding: const EdgeInsets.only(bottom: 8),
                              child: Row(
                                children: [
                                  Icon(
                                    item.isDone ? Icons.check_circle : Icons.radio_button_unchecked,
                                    size: 18,
                                    color: item.isDone ? const Color(0xFF10B981) : cs.outline,
                                  ),
                                  const SizedBox(width: 10),
                                  Expanded(
                                    child: Text(
                                      item.content,
                                      style: TextStyle(
                                        fontSize: 14,
                                        color: cs.onSurface,
                                        decoration: item.isDone ? TextDecoration.lineThrough : null,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            )),
                      ],
                    ),
                  ),
                );
              }),
          ],
        ),
      ),
    );
  }
}
