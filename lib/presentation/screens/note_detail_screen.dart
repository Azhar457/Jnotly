import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import '../../core/utils/status_calculator.dart';
import '../providers/note_provider.dart';
import '../providers/catatan_provider.dart';
import '../../core/constants/app_constants.dart';

/// Note Detail screen with catatan list and event summary.
class NoteDetailScreen extends StatelessWidget {
  const NoteDetailScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final noteId = ModalRoute.of(context)?.settings.arguments as String?;
    if (noteId == null) return Scaffold(body: Center(child: Text('Acara tidak ditemukan')));

    final noteProvider = context.watch<NoteProvider>();
    final catatanProvider = context.watch<CatatanProvider>();
    final note = noteProvider.getNoteById(noteId);
    if (note == null) return Scaffold(body: Center(child: Text('Acara tidak ditemukan')));

    final status = noteProvider.getStatusForNote(note);
    final statusColor = status != null ? Color(status.colorValue) : cs.primary;
    final dateFormat = DateFormat('dd MMMM yyyy', 'id');
    final countdown = StatusCalculator.getCountdownText(note.eventDate);
    final catatan = catatanProvider.getCatatanForEvent(noteId);
    final progress = catatanProvider.getProgress(noteId);
    final doneCount = catatanProvider.getCompletedCount(noteId);
    final totalCount = catatanProvider.getTotalCount(noteId);

    return Scaffold(
      backgroundColor: cs.surface,
      appBar: AppBar(
        backgroundColor: cs.surfaceContainerLowest,
        leading: IconButton(icon: Icon(Icons.arrow_back, color: cs.onSurface), onPressed: () => Navigator.pop(context)),
        title: Text('Detail Acara', style: TextStyle(fontWeight: FontWeight.w700, color: cs.onSurface, fontSize: 18)),
        actions: [
          if (status?.name != 'Completed')
            TextButton(
              onPressed: () { noteProvider.markCompleted(noteId); Navigator.pop(context); },
              child: Text('Selesai', style: TextStyle(color: const Color(0xFF10B981), fontWeight: FontWeight.w700)),
            ),
          IconButton(
            icon: Icon(Icons.delete_outline, color: cs.error),
            onPressed: () => _confirmDelete(context, noteProvider, noteId),
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Status badge + countdown
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                  decoration: BoxDecoration(color: statusColor.withAlpha(30), borderRadius: BorderRadius.circular(9999)),
                  child: Text(status?.name ?? 'Planned', style: TextStyle(fontSize: 11, fontWeight: FontWeight.w800, color: statusColor, letterSpacing: 0.5)),
                ),
                const SizedBox(width: 12),
                Text(countdown, style: TextStyle(fontSize: 14, fontWeight: FontWeight.w700, color: statusColor)),
              ],
            ),
            const SizedBox(height: 20),

            // Title
            Text(note.title, style: TextStyle(fontSize: 24, fontWeight: FontWeight.w800, color: cs.onSurface)),
            const SizedBox(height: 16),

            // Date info
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(color: cs.surfaceContainerLowest, borderRadius: BorderRadius.circular(12)),
              child: Column(
                children: [
                  _InfoRow(cs: cs, icon: Icons.calendar_today, label: note.isMultiDay ? 'Tanggal Mulai' : 'Tanggal Acara', value: dateFormat.format(note.eventDate)),
                  if (note.isMultiDay) ...[
                    const SizedBox(height: 12),
                    _InfoRow(cs: cs, icon: Icons.event, label: 'Tanggal Selesai', value: dateFormat.format(note.eventEndDate!)),
                    const SizedBox(height: 12),
                    _InfoRow(cs: cs, icon: Icons.timelapse, label: 'Durasi', value: '${note.eventDurationDays} hari'),
                  ],
                ],
              ),
            ),
            const SizedBox(height: 16),

            // Description
            if (note.description.isNotEmpty) ...[
              Text('Deskripsi', style: TextStyle(fontSize: 14, fontWeight: FontWeight.w700, color: cs.onSurface)),
              const SizedBox(height: 8),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(color: cs.surfaceContainerLowest, borderRadius: BorderRadius.circular(12)),
                child: Text(note.description, style: TextStyle(fontSize: 14, color: cs.onSurfaceVariant, height: 1.6)),
              ),
              const SizedBox(height: 24),
            ],

            // Progress bar for catatan
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(color: cs.surfaceContainerLowest, borderRadius: BorderRadius.circular(12)),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text('Progres Persiapan', style: TextStyle(fontSize: 14, fontWeight: FontWeight.w700, color: cs.onSurface)),
                      Text('$doneCount/$totalCount', style: TextStyle(fontSize: 14, fontWeight: FontWeight.w700, color: cs.primary)),
                    ],
                  ),
                  const SizedBox(height: 10),
                  ClipRRect(
                    borderRadius: BorderRadius.circular(4),
                    child: LinearProgressIndicator(value: progress, backgroundColor: cs.surfaceContainerHigh, valueColor: AlwaysStoppedAnimation(cs.primary), minHeight: 6),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),

            // Summary button
            SizedBox(
              width: double.infinity,
              child: OutlinedButton.icon(
                onPressed: () => Navigator.pushNamed(context, '/event-summary', arguments: noteId),
                icon: const Icon(Icons.summarize),
                label: const Text('Lihat Summary Acara'),
              ),
            ),
            const SizedBox(height: 24),

            // Catatan section
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text('Catatan', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700, color: cs.onSurface)),
                GestureDetector(
                  onTap: () async {
                    final c = await context.read<CatatanProvider>().createEmpty();
                    // pre-link to this event
                    final created = context.read<CatatanProvider>().getById(c.id);
                    if (created != null) {
                      await context.read<CatatanProvider>().saveCatatan(created.copyWith(noteId: noteId, linkedNoteId: noteId, updatedAt: DateTime.now()));
                    }
                    if (context.mounted) Navigator.pushNamed(context, '/catatan-editor', arguments: c.id);
                  },
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                    decoration: BoxDecoration(color: cs.primary.withAlpha(20), borderRadius: BorderRadius.circular(8)),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(Icons.add, size: 16, color: cs.primary),
                        const SizedBox(width: 4),
                        Text('Tambah', style: TextStyle(fontSize: 12, fontWeight: FontWeight.w700, color: cs.primary)),
                      ],
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),

            if (catatan.isEmpty)
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(24),
                decoration: BoxDecoration(color: cs.surfaceContainerLowest, borderRadius: BorderRadius.circular(12)),
                child: Center(child: Text('Belum ada catatan. Tambahkan kebutuhan acara.', style: TextStyle(fontSize: 13, color: cs.onSurfaceVariant))),
              )
            else
              ...catatan.map((item) => Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: InkWell(
                  borderRadius: BorderRadius.circular(12),
                  onTap: () => Navigator.pushNamed(context, '/catatan-editor', arguments: item.id),
                  child: Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(color: cs.surfaceContainerLowest, borderRadius: BorderRadius.circular(12)),
                    child: Row(
                      children: [
                        GestureDetector(
                          onTap: () => catatanProvider.toggleDone(item.id),
                          child: Container(
                            width: 22, height: 22,
                            decoration: BoxDecoration(
                              color: item.isDone ? cs.primary : Colors.transparent,
                              borderRadius: BorderRadius.circular(6),
                              border: Border.all(color: item.isDone ? cs.primary : cs.outline, width: 2),
                            ),
                            child: item.isDone ? Icon(Icons.check, size: 14, color: cs.onPrimary) : null,
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(item.title.isNotEmpty ? item.title : (item.content.isNotEmpty ? item.content : '(Tanpa judul)'), maxLines: 1, overflow: TextOverflow.ellipsis, style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600, color: cs.onSurface, decoration: item.isDone ? TextDecoration.lineThrough : null)),
                              Text(item.isDone ? 'Selesai' : 'Catatan', style: TextStyle(fontSize: 10, color: cs.primary, fontWeight: FontWeight.w600)),
                            ],
                          ),
                        ),
                        Icon(Icons.chevron_right, size: 18, color: cs.onSurfaceVariant),
                      ],
                    ),
                  ),
                ),
              )),
            const SizedBox(height: 40),
          ],
        ),
      ),
    );
  }

  void _confirmDelete(BuildContext context, NoteProvider provider, String id) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Hapus Acara?'),
        content: const Text('Acara dan semua catatan terkait akan dihapus. Tindakan ini tidak dapat dibatalkan.'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Batal')),
          TextButton(
            onPressed: () {
              provider.deleteNote(id);
              Navigator.pop(ctx);
              Navigator.pop(context);
            },
            child: Text('Hapus', style: TextStyle(color: Theme.of(context).colorScheme.error)),
          ),
        ],
      ),
    );
  }

  void _showAddCatatan(BuildContext context, CatatanProvider cp, String noteId) {
    final cs = Theme.of(context).colorScheme;
    final contentController = TextEditingController();
    String selectedCategory = AppConstants.defaultCategories.last;

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: cs.surfaceContainerLowest,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(20))),
      builder: (ctx) {
        return StatefulBuilder(builder: (ctx, setModalState) {
          return Padding(
            padding: EdgeInsets.fromLTRB(24, 24, 24, MediaQuery.of(ctx).viewInsets.bottom + 24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Tambah Catatan', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700, color: cs.onSurface)),
                const SizedBox(height: 16),
                DropdownButtonFormField<String>(
                  initialValue: selectedCategory,
                  decoration: const InputDecoration(labelText: 'Kategori'),
                  items: AppConstants.defaultCategories.map((c) => DropdownMenuItem(value: c, child: Text(c))).toList(),
                  onChanged: (v) => setModalState(() => selectedCategory = v ?? selectedCategory),
                ),
                const SizedBox(height: 12),
                TextFormField(controller: contentController, decoration: const InputDecoration(hintText: 'Isi catatan...'), maxLines: 2, autofocus: true),
                const SizedBox(height: 16),
                SizedBox(
                  width: double.infinity, height: 48,
                  child: ElevatedButton(
                    onPressed: () {
                      if (contentController.text.trim().isNotEmpty) {
                        cp.addCatatan(noteId: noteId, content: contentController.text.trim(), category: selectedCategory);
                        Navigator.pop(ctx);
                      }
                    },
                    child: const Text('Simpan'),
                  ),
                ),
              ],
            ),
          );
        });
      },
    );
  }
}

class _InfoRow extends StatelessWidget {
  final ColorScheme cs;
  final IconData icon;
  final String label;
  final String value;
  const _InfoRow({required this.cs, required this.icon, required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Icon(icon, size: 18, color: cs.primary),
        const SizedBox(width: 12),
        Expanded(
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(label, style: TextStyle(fontSize: 13, color: cs.onSurfaceVariant)),
              Text(value, style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: cs.onSurface)),
            ],
          ),
        ),
      ],
    );
  }
}
