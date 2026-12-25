import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import '../../data/models/catatan_model.dart';
import '../providers/catatan_provider.dart';
import '../providers/note_provider.dart';

class CatatanListScreen extends StatefulWidget {
  const CatatanListScreen({super.key});
  @override
  State<CatatanListScreen> createState() => _CatatanListScreenState();
}

class _CatatanListScreenState extends State<CatatanListScreen> {
  final _searchCtrl = TextEditingController();
  bool _searching = false;

  @override
  void dispose() { _searchCtrl.dispose(); super.dispose(); }

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final provider = context.watch<CatatanProvider>();
    final noteProvider = context.watch<NoteProvider>();
    final notes = provider.filteredActive();
    final pinned = notes.where((c) => c.isPinned).toList();
    final others = notes.where((c) => !c.isPinned).toList();
    final tags = provider.allTags;

    return Scaffold(
      backgroundColor: cs.surface,
      appBar: AppBar(
        backgroundColor: cs.surfaceContainerLowest,
        title: _searching
            ? TextField(
                controller: _searchCtrl,
                autofocus: true,
                decoration: const InputDecoration(hintText: 'Cari catatan...', border: InputBorder.none),
                onChanged: provider.setSearch,
              )
            : Text('Catatan', style: TextStyle(fontWeight: FontWeight.w700, color: cs.onSurface, fontSize: 18)),
        actions: [
          IconButton(icon: Icon(_searching ? Icons.close : Icons.search, color: cs.onSurface), onPressed: () {
            setState(() { _searching = !_searching; if (!_searching) { _searchCtrl.clear(); provider.setSearch(''); } });
          }),
          PopupMenuButton<String>(
            icon: Icon(Icons.sort, color: cs.onSurface),
            onSelected: (v) {
              if (v.startsWith('sort:')) {
                provider.setSort(CatatanSort.values.firstWhere((e) => e.name == v.substring(5)));
              } else if (v == 'archive') {
                Navigator.pushNamed(context, '/catatan-archive');
              }
            },
            itemBuilder: (_) => [
              _sortItem(provider, 'sort:manual', 'Urutan manual (drag)'),
              _sortItem(provider, 'sort:updatedDesc', 'Tanggal diubah (terbaru)'),
              _sortItem(provider, 'sort:createdDesc', 'Tanggal dibuat'),
              _sortItem(provider, 'sort:title', 'Nama (A-Z)'),
              _sortItem(provider, 'sort:label', 'Label'),
              const PopupMenuDivider(),
              const PopupMenuItem(value: 'archive', child: Row(children: [Icon(Icons.archive_outlined, size: 18), SizedBox(width: 8), Text('Arsip')])),
            ],
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        backgroundColor: cs.primary,
        onPressed: () async {
          final c = await context.read<CatatanProvider>().createEmpty();
          if (mounted) Navigator.pushNamed(context, '/catatan-editor', arguments: c.id);
        },
        child: const Icon(Icons.add, color: Colors.white),
      ),
      body: Column(
        children: [
          if (tags.isNotEmpty)
            SizedBox(
              height: 44,
              child: ListView(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
                children: [
                  Padding(padding: const EdgeInsets.only(right: 8), child: ChoiceChip(label: const Text('Semua label'), selected: provider.filterTag == null, onSelected: (_) => provider.setFilterTag(null), selectedColor: cs.primary.withAlpha(30))),
                  ...tags.map((t) => Padding(padding: const EdgeInsets.only(right: 8), child: ChoiceChip(label: Text(t), selected: provider.filterTag == t, onSelected: (_) => provider.setFilterTag(provider.filterTag == t ? null : t), selectedColor: cs.primary.withAlpha(30)))),
                ],
              ),
            ),
          Expanded(
            child: notes.isEmpty
                ? Center(child: Column(mainAxisSize: MainAxisSize.min, children: [
                    Icon(Icons.note_alt_outlined, size: 64, color: cs.outlineVariant),
                    const SizedBox(height: 16),
                    Text('Belum ada catatan', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600, color: cs.onSurface)),
                    const SizedBox(height: 8),
                    Text('Tap + untuk membuat catatan baru', style: TextStyle(fontSize: 13, color: cs.onSurfaceVariant)),
                  ]))
                : provider.sort == CatatanSort.manual
                    // Manual reorder needs shrink-wrapped reorderables; kept only for explicit manual mode.
                    ? ListView(
                        padding: const EdgeInsets.fromLTRB(16, 8, 16, 100),
                        children: [
                          if (pinned.isNotEmpty) ...[
                            _sectionLabel(cs, 'Dipin'),
                            ReorderableListView.builder(
                              shrinkWrap: true,
                              physics: const NeverScrollableScrollPhysics(),
                              itemCount: pinned.length,
                              onReorder: (o, n) => context.read<CatatanProvider>().reorderPinned(o, n),
                              itemBuilder: (ctx, i) => _noteCard(ctx, pinned[i], noteProvider, key: ValueKey(pinned[i].id)),
                            ),
                            const SizedBox(height: 8),
                            _sectionLabel(cs, 'Lainnya'),
                          ],
                          ReorderableListView.builder(
                            shrinkWrap: true,
                            physics: const NeverScrollableScrollPhysics(),
                            itemCount: others.length,
                            onReorder: (o, n) => context.read<CatatanProvider>().reorderUnpinned(o, n),
                            itemBuilder: (ctx, i) => _noteCard(ctx, others[i], noteProvider, key: ValueKey(others[i].id)),
                          ),
                        ],
                      )
                    // Default: lazy-build only visible cards.
                    : ListView.builder(
                        padding: const EdgeInsets.fromLTRB(16, 8, 16, 100),
                        itemCount: (pinned.isNotEmpty ? pinned.length + 2 : 0) + others.length,
                        itemBuilder: (ctx, i) {
                          if (pinned.isNotEmpty) {
                            if (i == 0) return _sectionLabel(cs, 'Dipin');
                            final pEnd = 1 + pinned.length;
                            if (i < pEnd) return _noteCard(ctx, pinned[i - 1], noteProvider, key: ValueKey(pinned[i - 1].id));
                            if (i == pEnd) return Padding(padding: const EdgeInsets.only(top: 8), child: _sectionLabel(cs, 'Lainnya'));
                            final oi = i - pEnd - 1;
                            return _noteCard(ctx, others[oi], noteProvider, key: ValueKey(others[oi].id));
                          }
                          return _noteCard(ctx, others[i], noteProvider, key: ValueKey(others[i].id));
                        },
                      ),
          ),
        ],
      ),
    );
  }

  PopupMenuItem<String> _sortItem(CatatanProvider p, String v, String label) {
    final selected = v == 'sort:${p.sort.name}';
    return PopupMenuItem(value: v, child: Row(children: [Icon(selected ? Icons.radio_button_checked : Icons.radio_button_off, size: 18), const SizedBox(width: 8), Text(label)]));
  }

  Widget _sectionLabel(ColorScheme cs, String text) => Padding(
    padding: const EdgeInsets.fromLTRB(4, 8, 4, 8),
    child: Text(text, style: TextStyle(fontSize: 12, fontWeight: FontWeight.w700, color: cs.onSurfaceVariant, letterSpacing: 0.4)),
  );

  ({int done, int total}) _taskStats(String content) {
    final done = RegExp(r'(^|\n)\s*- \[x\] ', multiLine: true).allMatches(content).length
        + RegExp(r'(^|\n)\s*☑ ').allMatches(content).length;
    final open = RegExp(r'(^|\n)\s*- \[ \] ', multiLine: true).allMatches(content).length
        + RegExp(r'(^|\n)\s*☐ ').allMatches(content).length;
    return (done: done, total: done + open);
  }

  Widget _noteCard(BuildContext context, CatatanModel c, NoteProvider noteProvider, {Key? key}) {
    final cs = Theme.of(context).colorScheme;
    final fmt = DateFormat('dd MMM yyyy, HH:mm', 'id');
    final linked = c.linkedNoteId != null ? noteProvider.getNoteById(c.linkedNoteId!) : null;
    final preview = c.content
        .replaceAll(RegExp(r'\[\[(img|audio):[^\]]+\]\]'), '')
        .replaceAll(RegExp(r'(^|\n)\s*[-*]\s+\[(x| )\]\s*', multiLine: true), ' ')
        .replaceAll(RegExp(r'(^|\n)\s*☑\s*', multiLine: true), ' ')
        .replaceAll(RegExp(r'(^|\n)\s*☐\s*', multiLine: true), ' ')
        .replaceAll(RegExp(r'\s+'), ' ')
        .trim();
    final tasks = _taskStats(c.content);
    return Card(
      key: key,
      margin: const EdgeInsets.only(bottom: 10),
      color: cs.surfaceContainerLowest,
      elevation: 0,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14), side: BorderSide(color: cs.outlineVariant.withAlpha(60))),
      child: InkWell(
        borderRadius: BorderRadius.circular(14),
        onTap: () => Navigator.pushNamed(context, '/catatan-editor', arguments: c.id),
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Row(children: [
              if (c.isPinned) Padding(padding: const EdgeInsets.only(right: 6), child: Icon(Icons.push_pin, size: 14, color: cs.primary)),
              Expanded(child: Text(c.title.isEmpty ? '(Tanpa judul)' : c.title, maxLines: 1, overflow: TextOverflow.ellipsis, style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700, color: cs.onSurface))),
              if (c.reminderAt != null) Icon(Icons.alarm, size: 16, color: cs.onSurfaceVariant),
            ]),
            const SizedBox(height: 4),
            Text(fmt.format(c.updatedAt), style: TextStyle(fontSize: 11, color: cs.onSurfaceVariant)),
            if (preview.isNotEmpty) ...[
              const SizedBox(height: 8),
              Text(preview, maxLines: 2, overflow: TextOverflow.ellipsis, style: TextStyle(fontSize: 13, color: cs.onSurfaceVariant, height: 1.4)),
            ],
            if (tasks.total > 0 || c.tags.isNotEmpty || linked != null || c.imagePaths.isNotEmpty || c.audioPaths.isNotEmpty) ...[
              const SizedBox(height: 10),
              Wrap(spacing: 6, runSpacing: 6, crossAxisAlignment: WrapCrossAlignment.center, children: [
                if (tasks.total > 0) _taskBadge(cs, tasks.done, tasks.total),
                ...c.tags.take(3).map((t) => _labelBox(cs, t)),
                if (linked != null) _chip(cs, linked.title, cs.tertiary, icon: Icons.link),
                if (c.imagePaths.isNotEmpty) _meta(cs, Icons.image_outlined, '${c.imagePaths.length}'),
                if (c.audioPaths.isNotEmpty) _meta(cs, Icons.mic_none, '${c.audioPaths.length}'),
              ]),
            ],
          ]),
        ),
      ),
    );
  }

  Widget _chip(ColorScheme cs, String text, Color color, {IconData? icon}) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
    decoration: BoxDecoration(color: color.withAlpha(20), borderRadius: BorderRadius.circular(999)),
    child: Row(mainAxisSize: MainAxisSize.min, children: [
      if (icon != null) ...[Icon(icon, size: 11, color: color), const SizedBox(width: 4)],
      Text(text, style: TextStyle(fontSize: 10, fontWeight: FontWeight.w700, color: color)),
    ]),
  );

  Widget _labelBox(ColorScheme cs, String text) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
    decoration: BoxDecoration(
      color: cs.secondaryContainer.withAlpha(90),
      borderRadius: BorderRadius.circular(6),
      border: Border.all(color: cs.secondary.withAlpha(80)),
    ),
    child: Row(mainAxisSize: MainAxisSize.min, children: [
      Icon(Icons.label_outline, size: 11, color: cs.secondary),
      const SizedBox(width: 4),
      Text(text, style: TextStyle(fontSize: 10, fontWeight: FontWeight.w700, color: cs.secondary)),
    ]),
  );

  Widget _taskBadge(ColorScheme cs, int done, int total) {
    final allDone = done == total && total > 0;
    final color = allDone ? Colors.green : cs.primary;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: color.withAlpha(18),
        borderRadius: BorderRadius.circular(6),
        border: Border.all(color: color.withAlpha(70)),
      ),
      child: Row(mainAxisSize: MainAxisSize.min, children: [
        Icon(allDone ? Icons.check_box : Icons.check_box_outlined, size: 12, color: color),
        const SizedBox(width: 4),
        Text('$done/$total task', style: TextStyle(fontSize: 10, fontWeight: FontWeight.w700, color: color)),
      ]),
    );
  }

  Widget _meta(ColorScheme cs, IconData icon, String text) => Row(mainAxisSize: MainAxisSize.min, children: [
    Icon(icon, size: 14, color: cs.onSurfaceVariant), const SizedBox(width: 2), Text(text, style: TextStyle(fontSize: 11, color: cs.onSurfaceVariant)),
  ]);
}
