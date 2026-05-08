import 'dart:convert';
import 'dart:io';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/material.dart';
import 'package:path_provider/path_provider.dart';
import 'package:file_picker/file_picker.dart';
import 'package:share_plus/share_plus.dart';
import 'package:provider/provider.dart';
import '../../data/database/database_service.dart';
import '../providers/note_provider.dart';
import '../providers/status_provider.dart';
import '../providers/catatan_provider.dart';

/// Backup & Restore screen.
class BackupRestoreScreen extends StatelessWidget {
  const BackupRestoreScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return Scaffold(
      backgroundColor: cs.surface,
      appBar: AppBar(
        backgroundColor: cs.surfaceContainerLowest,
        leading: IconButton(icon: Icon(Icons.arrow_back, color: cs.onSurface), onPressed: () => Navigator.pop(context)),
        title: Text('Backup & Restore', style: TextStyle(fontWeight: FontWeight.w700, color: cs.onSurface, fontSize: 18)),
      ),
      body: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Info
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(color: cs.primary.withAlpha(15), borderRadius: BorderRadius.circular(12)),
              child: Row(
                children: [
                  Icon(Icons.info_outline, color: cs.primary, size: 20),
                  const SizedBox(width: 12),
                  Expanded(child: Text('Data disimpan dalam format JSON (.jnotly.bak). Semua operasi bersifat lokal.', style: TextStyle(fontSize: 13, color: cs.primary, fontWeight: FontWeight.w500))),
                ],
              ),
            ),
            const SizedBox(height: 32),

            // BACKUP
            Text('BACKUP', style: TextStyle(fontSize: 11, fontWeight: FontWeight.w800, color: cs.onSurfaceVariant, letterSpacing: 1.5)),
            const SizedBox(height: 12),

            // Export JSON
            _ActionCard(
              cs: cs,
              icon: Icons.save_outlined,
              title: 'Backup Data (JSON)',
              subtitle: 'Simpan seluruh data ke file .jnotly.bak',
              onTap: () => _backupJson(context),
            ),
            const SizedBox(height: 12),
            _ActionCard(
              cs: cs,
              icon: Icons.table_chart_outlined,
              title: 'Ekspor CSV',
              subtitle: 'Ekspor daftar acara ke file CSV',
              onTap: () => _exportCsv(context),
            ),
            const SizedBox(height: 32),

            // RESTORE
            Text('RESTORE', style: TextStyle(fontSize: 11, fontWeight: FontWeight.w800, color: cs.onSurfaceVariant, letterSpacing: 1.5)),
            const SizedBox(height: 12),
            _ActionCard(
              cs: cs,
              icon: Icons.restore,
              title: 'Restore Data',
              subtitle: 'Pulihkan data dari file .jnotly.bak',
              onTap: () => _restoreData(context),
              isDestructive: true,
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _backupJson(BuildContext context) async {
    final messenger = ScaffoldMessenger.of(context);
    try {
      final data = DatabaseService.exportAllData();
      final jsonStr = const JsonEncoder.withIndent('  ').convert(data);

      if (kIsWeb) {
        messenger.showSnackBar(
          const SnackBar(content: Text('Backup tidak tersedia di web')),
        );
        return;
      }

      final dir = await getApplicationDocumentsDirectory();
      final timestamp = DateTime.now().toIso8601String().replaceAll(':', '-').split('.').first;
      final file = File('${dir.path}/jnotly_backup_$timestamp.jnotly.bak');
      await file.writeAsString(jsonStr);

      await Share.shareXFiles(
        [XFile(file.path)],
        subject: 'JNOTLY Backup',
      );
      messenger.showSnackBar(
        const SnackBar(content: Text('✅ Backup berhasil disimpan!')),
      );
    } catch (e) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('❌ Gagal backup: $e')),
        );
      }
    }
  }

  Future<void> _exportCsv(BuildContext context) async {
    final messenger = ScaffoldMessenger.of(context);
    try {
      final csvStr = DatabaseService.exportNotesToCsv();

      if (kIsWeb) {
        messenger.showSnackBar(
          const SnackBar(content: Text('Ekspor CSV tidak tersedia di web')),
        );
        return;
      }

      final dir = await getApplicationDocumentsDirectory();
      final timestamp = DateTime.now().toIso8601String().replaceAll(':', '-').split('.').first;
      final file = File('${dir.path}/jnotly_events_$timestamp.csv');
      await file.writeAsString(csvStr);

      await Share.shareXFiles(
        [XFile(file.path)],
        subject: 'JNOTLY Events CSV',
      );
      messenger.showSnackBar(
        const SnackBar(content: Text('✅ CSV berhasil diekspor!')),
      );
    } catch (e) {
      messenger.showSnackBar(
        SnackBar(content: Text('❌ Gagal ekspor: $e')),
      );
    }
  }

  Future<void> _restoreData(BuildContext context) async {
    // Confirm dialog
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Restore Data?'),
        content: const Text('PERINGATAN: Semua data saat ini akan diganti dengan data dari file backup. Pastikan Anda sudah mem-backup data terbaru.'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Batal')),
          TextButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: Text('Lanjutkan', style: TextStyle(color: Theme.of(context).colorScheme.error)),
          ),
        ],
      ),
    );

    if (confirmed != true) return;

    try {
      final result = await FilePicker.platform.pickFiles(
        type: FileType.any,
        allowMultiple: false,
      );

      if (result == null || result.files.isEmpty) return;

      final file = File(result.files.single.path!);
      final jsonStr = await file.readAsString();
      final data = jsonDecode(jsonStr) as Map<String, dynamic>;

      await DatabaseService.importAllData(data);

      if (context.mounted) {
        // Reload all providers
        context.read<NoteProvider>().loadNotes();
        context.read<StatusProvider>().loadStatuses();
        context.read<CatatanProvider>().loadCatatan();

        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('✅ Data berhasil dipulihkan!')),
        );
      }
    } catch (e) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('❌ Gagal restore: $e')),
        );
      }
    }
  }
}

class _ActionCard extends StatelessWidget {
  final ColorScheme cs;
  final IconData icon;
  final String title;
  final String subtitle;
  final VoidCallback onTap;
  final bool isDestructive;

  const _ActionCard({
    required this.cs,
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.onTap,
    this.isDestructive = false,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(color: cs.surfaceContainerLowest, borderRadius: BorderRadius.circular(16)),
        child: Row(
          children: [
            Container(
              width: 44, height: 44,
              decoration: BoxDecoration(
                color: (isDestructive ? cs.error : cs.primary).withAlpha(25),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(icon, color: isDestructive ? cs.error : cs.primary, size: 22),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title, style: TextStyle(fontSize: 15, fontWeight: FontWeight.w600, color: cs.onSurface)),
                  const SizedBox(height: 2),
                  Text(subtitle, style: TextStyle(fontSize: 12, color: cs.onSurfaceVariant)),
                ],
              ),
            ),
            Icon(Icons.chevron_right, color: cs.outlineVariant, size: 20),
          ],
        ),
      ),
    );
  }
}
