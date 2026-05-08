import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/catatan_provider.dart';
import '../providers/note_provider.dart';
import '../providers/ad_provider.dart'; // add AdProvider
import '../../core/constants/app_constants.dart';

/// Catatan list screen — shows all catatan grouped by event.
class CatatanListScreen extends StatefulWidget {
  const CatatanListScreen({super.key});

  @override
  State<CatatanListScreen> createState() => _CatatanListScreenState();
}

class _CatatanListScreenState extends State<CatatanListScreen> {
  String? _selectedEventId;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final noteProvider = context.watch<NoteProvider>();
    final catatanProvider = context.watch<CatatanProvider>();
    final events = noteProvider.allNotes;

    return Scaffold(
      backgroundColor: cs.surface,
      appBar: AppBar(
        backgroundColor: cs.surfaceContainerLowest,
        title: Text('Catatan', style: TextStyle(fontWeight: FontWeight.w700, color: cs.onSurface, fontSize: 18)),
      ),
      body: events.isEmpty
          ? Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(Icons.note_alt_outlined, size: 64, color: cs.onSurfaceVariant.withAlpha(100)),
                  const SizedBox(height: 16),
                  Text('Belum ada acara', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600, color: cs.onSurface)),
                  const SizedBox(height: 8),
                  Text('Buat acara dulu, lalu tambahkan catatan', style: TextStyle(fontSize: 13, color: cs.onSurfaceVariant)),
                ],
              ),
            )
          : Column(
              children: [
                // Event filter chips
                SizedBox(
                  height: 56,
                  child: ListView(
                    scrollDirection: Axis.horizontal,
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                    children: [
                      _buildFilterChip(context, null, 'Semua'),
                      ...events.map((e) => _buildFilterChip(context, e.id, e.title)),
                    ],
                  ),
                ),
                // Catatan list
                Expanded(child: _buildCatatanList(context, catatanProvider, noteProvider)),
              ],
            ),
      floatingActionButton: events.isEmpty
          ? null
          : FloatingActionButton(
              onPressed: () => _showAddCatatanDialog(context, noteProvider, catatanProvider),
              child: const Icon(Icons.add),
            ),
    );
  }

  Widget _buildFilterChip(BuildContext context, String? eventId, String label) {
    final cs = Theme.of(context).colorScheme;
    final isActive = _selectedEventId == eventId;
    return Padding(
      padding: const EdgeInsets.only(right: 8),
      child: GestureDetector(
        onTap: () => setState(() => _selectedEventId = eventId),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          decoration: BoxDecoration(
            color: isActive ? cs.primary : cs.surfaceContainerLow,
            borderRadius: BorderRadius.circular(9999),
          ),
          child: Text(
            label.length > 15 ? '${label.substring(0, 15)}...' : label,
            style: TextStyle(
              color: isActive ? cs.onPrimary : cs.onSurfaceVariant,
              fontSize: 13,
              fontWeight: isActive ? FontWeight.w700 : FontWeight.w500,
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildCatatanList(BuildContext context, CatatanProvider cp, NoteProvider np) {
    final cs = Theme.of(context).colorScheme;
    final items = _selectedEventId != null
        ? cp.getCatatanForEvent(_selectedEventId!)
        : cp.allCatatan;

    if (items.isEmpty) {
      return Center(
        child: Text('Belum ada catatan', style: TextStyle(color: cs.onSurfaceVariant)),
      );
    }

    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: items.length,
      itemBuilder: (context, index) {
        final item = items[index];
        final event = np.getNoteById(item.noteId);
        return Padding(
          padding: const EdgeInsets.only(bottom: 8),
          child: Dismissible(
            key: ValueKey(item.id),
            direction: DismissDirection.endToStart,
            background: Container(
              alignment: Alignment.centerRight,
              padding: const EdgeInsets.only(right: 20),
              decoration: BoxDecoration(
                color: cs.error,
                borderRadius: BorderRadius.circular(16),
              ),
              child: Icon(Icons.delete, color: cs.onError),
            ),
            onDismissed: (_) => cp.deleteCatatan(item.id),
            child: Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: cs.surfaceContainerLowest,
                borderRadius: BorderRadius.circular(16),
              ),
              child: Row(
                children: [
                  GestureDetector(
                    onTap: () => cp.toggleDone(item.id),
                    child: Container(
                      width: 24,
                      height: 24,
                      decoration: BoxDecoration(
                        color: item.isDone ? cs.primary : Colors.transparent,
                        borderRadius: BorderRadius.circular(6),
                        border: Border.all(
                          color: item.isDone ? cs.primary : cs.outline,
                          width: 2,
                        ),
                      ),
                      child: item.isDone
                          ? Icon(Icons.check, size: 16, color: cs.onPrimary)
                          : null,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          item.content,
                          style: TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w500,
                            color: cs.onSurface,
                            decoration: item.isDone ? TextDecoration.lineThrough : null,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Row(
                          children: [
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                              decoration: BoxDecoration(
                                color: cs.primary.withAlpha(25),
                                borderRadius: BorderRadius.circular(4),
                              ),
                              child: Text(
                                item.category,
                                style: TextStyle(fontSize: 10, fontWeight: FontWeight.w600, color: cs.primary),
                              ),
                            ),
                            if (event != null) ...[
                              const SizedBox(width: 8),
                              Flexible(
                                child: Text(
                                  event.title,
                                  style: TextStyle(fontSize: 11, color: cs.onSurfaceVariant),
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ),
                            ],
                          ],
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  void _showAddCatatanDialog(BuildContext context, NoteProvider np, CatatanProvider cp) {
    final cs = Theme.of(context).colorScheme;
    final contentController = TextEditingController();
    String selectedCategory = AppConstants.defaultCategories.last;
    String? selectedNoteId = _selectedEventId ?? (np.allNotes.isNotEmpty ? np.allNotes.first.id : null);

    if (selectedNoteId == null) return;

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: cs.surfaceContainerLowest,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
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
                // Event picker
                DropdownButtonFormField<String>(
                  initialValue: selectedNoteId,
                  decoration: const InputDecoration(labelText: 'Pilih Acara'),
                  items: np.allNotes.map((e) => DropdownMenuItem(value: e.id, child: Text(e.title, overflow: TextOverflow.ellipsis))).toList(),
                  onChanged: (v) => setModalState(() => selectedNoteId = v),
                ),
                const SizedBox(height: 12),
                // Category picker
                DropdownButtonFormField<String>(
                  initialValue: selectedCategory,
                  decoration: const InputDecoration(labelText: 'Kategori'),
                  items: AppConstants.defaultCategories.map((c) => DropdownMenuItem(value: c, child: Text(c))).toList(),
                  onChanged: (v) => setModalState(() => selectedCategory = v ?? selectedCategory),
                ),
                const SizedBox(height: 12),
                // Content
                TextFormField(
                  controller: contentController,
                  decoration: const InputDecoration(hintText: 'Isi catatan...'),
                  maxLines: 2,
                  autofocus: true,
                ),
                const SizedBox(height: 16),
                SizedBox(
                  width: double.infinity,
                  height: 48,
                  child: ElevatedButton(
                    onPressed: () {
                      if (contentController.text.trim().isNotEmpty && selectedNoteId != null) {
                        cp.addCatatan(
                          noteId: selectedNoteId!,
                          content: contentController.text.trim(),
                          category: selectedCategory,
                        );
                        if (ctx.mounted) {
                          ctx.read<AdProvider>().onCatatanSaved(); // Trigger ad point
                        }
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
