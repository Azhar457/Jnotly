import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import '../../data/models/catatan_model.dart';
import '../providers/catatan_provider.dart';

class CatatanArchiveScreen extends StatelessWidget {
  const CatatanArchiveScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final provider = context.watch<CatatanProvider>();
    final items = provider.archivedCatatan;
    final fmt = DateFormat('dd MMM yyyy, HH:mm', 'id');
    return Scaffold(
      backgroundColor: cs.surface,
      appBar: AppBar(
        backgroundColor: cs.surfaceContainerLowest,
        title: Text('Arsip Catatan', style: TextStyle(fontWeight: FontWeight.w700, color: cs.onSurface, fontSize: 18)),
      ),
      body: items.isEmpty
          ? Center(child: Column(mainAxisSize: MainAxisSize.min, children: [
              Icon(Icons.archive_outlined, size: 64, color: cs.outlineVariant),
              const SizedBox(height: 16),
              Text('Belum ada arsip', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600, color: cs.onSurface)),
              const SizedBox(height: 8),
              Text('Catatan yang diarsipkan akan muncul di sini', style: TextStyle(fontSize: 13, color: cs.onSurfaceVariant)),
            ]))
          : ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: items.length,
              itemBuilder: (ctx, i) {
                final c = items[i];
                return Card(
                  margin: const EdgeInsets.only(bottom: 10),
                  color: cs.surfaceContainerLowest,
                  elevation: 0,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14), side: BorderSide(color: cs.outlineVariant.withAlpha(60))),
                  child: ListTile(
                    title: Text(c.title.isEmpty ? '(Tanpa judul)' : c.title, maxLines: 1, overflow: TextOverflow.ellipsis),
                    subtitle: Text(fmt.format(c.updatedAt), style: TextStyle(fontSize: 12, color: cs.onSurfaceVariant)),
                    onTap: () => Navigator.pushNamed(context, '/catatan-editor', arguments: c.id),
                    trailing: PopupMenuButton<String>(
                      onSelected: (v) async {
                        if (v == 'unarchive') {
                          await context.read<CatatanProvider>().toggleArchive(c.id);
                        } else if (v == 'delete') {
                          final ok = await showDialog<bool>(context: context, builder: (d) => AlertDialog(
                            title: const Text('Hapus catatan?'),
                            content: const Text('Catatan akan dihapus permanen.'),
                            actions: [TextButton(onPressed: () => Navigator.pop(d, false), child: const Text('Batal')), TextButton(onPressed: () => Navigator.pop(d, true), child: const Text('Hapus'))],
                          ));
                          if (ok == true && context.mounted) context.read<CatatanProvider>().deleteCatatan(c.id);
                        }
                      },
                      itemBuilder: (_) => const [
                        PopupMenuItem(value: 'unarchive', child: Text('Pulihkan')),
                        PopupMenuItem(value: 'delete', child: Text('Hapus permanen')),
                      ],
                    ),
                  ),
                );
              },
            ),
    );
  }
}
