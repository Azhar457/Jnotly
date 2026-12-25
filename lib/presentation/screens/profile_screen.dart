import 'dart:io' as io;

import 'package:file_picker/file_picker.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:path_provider/path_provider.dart';
import 'package:provider/provider.dart';

import '../providers/catatan_provider.dart';
import '../providers/note_provider.dart';
import '../providers/settings_provider.dart';

/// Profile screen — edit name, role, photo, view stats.
class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  late TextEditingController _nameController;
  late TextEditingController _roleController;

  @override
  void initState() {
    super.initState();
    final settings = context.read<SettingsProvider>();
    _nameController = TextEditingController(text: settings.userName);
    _roleController = TextEditingController(text: settings.userRole);
  }

  @override
  void dispose() {
    _nameController.dispose();
    _roleController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final noteProvider = context.watch<NoteProvider>();
    final catatanProvider = context.watch<CatatanProvider>();
    final settings = context.watch<SettingsProvider>();
    final initials = settings.userName.isNotEmpty
        ? settings.userName.split(' ').where((w) => w.isNotEmpty).map((w) => w[0]).take(2).join().toUpperCase()
        : '?';

    final total = noteProvider.totalNotes;
    final active = noteProvider.activeCount;
    final completed = noteProvider.completedCount;
    final totalCatatan = catatanProvider.allCatatan.length;
    final doneCatatan = catatanProvider.allCatatan.where((c) => c.isDone).length;

    return Scaffold(
      backgroundColor: cs.surface,
      appBar: AppBar(
        backgroundColor: cs.surfaceContainerLowest,
        leading: IconButton(icon: Icon(Icons.arrow_back, color: cs.onSurface), onPressed: () => Navigator.pop(context)),
        title: Text('Profil', style: TextStyle(fontWeight: FontWeight.w700, color: cs.onSurface, fontSize: 18)),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Column(
          children: [
            // Avatar
            GestureDetector(
              onTap: () => _pickPhoto(context, settings),
              child: Stack(
                children: [
                  Container(
                    width: 96, height: 96,
                    decoration: BoxDecoration(
                      color: cs.primary.withAlpha(30),
                      shape: BoxShape.circle,
                      border: Border.all(color: cs.primary, width: 2),
                      image: (!kIsWeb && settings.profilePhotoPath.isNotEmpty && io.File(settings.profilePhotoPath).existsSync())
                          ? DecorationImage(image: ResizeImage(FileImage(io.File(settings.profilePhotoPath)), width: 256, height: 256), fit: BoxFit.cover)
                          : null,
                    ),
                    child: (!kIsWeb && settings.profilePhotoPath.isNotEmpty && io.File(settings.profilePhotoPath).existsSync())
                        ? null
                        : Center(child: Text(initials, style: TextStyle(fontSize: 34, fontWeight: FontWeight.w800, color: cs.primary))),
                  ),
                  Positioned(
                    right: 0, bottom: 0,
                    child: Container(
                      width: 30, height: 30,
                      decoration: BoxDecoration(color: cs.primary, shape: BoxShape.circle, border: Border.all(color: cs.surface, width: 2)),
                      child: const Icon(Icons.camera_alt, size: 14, color: Colors.white),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 8),
            TextButton(onPressed: () => _pickPhoto(context, settings), child: Text('Ubah foto profil', style: TextStyle(color: cs.primary, fontWeight: FontWeight.w600))),
            const SizedBox(height: 16),

            // Stats
            Row(
              children: [
                _StatCard(cs: cs, value: '$total', label: 'Acara'),
                const SizedBox(width: 12),
                _StatCard(cs: cs, value: '$active', label: 'Aktif'),
                const SizedBox(width: 12),
                _StatCard(cs: cs, value: '$completed', label: 'Selesai'),
              ],
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                _StatCard(cs: cs, value: '$totalCatatan', label: 'Catatan'),
                const SizedBox(width: 12),
                _StatCard(cs: cs, value: '$doneCatatan', label: 'Catatan Selesai'),
                const SizedBox(width: 12),
                Expanded(child: Container()),
              ],
            ),
            const SizedBox(height: 32),

            // Name
            Align(alignment: Alignment.centerLeft, child: Text('Nama', style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600, color: cs.onSurface))),
            const SizedBox(height: 8),
            TextField(
              controller: _nameController,
              style: TextStyle(color: cs.onSurface),
              decoration: InputDecoration(
                hintText: 'Nama lengkap',
                filled: true,
                fillColor: cs.surfaceContainerLowest,
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(10), borderSide: BorderSide(color: cs.outlineVariant.withAlpha(60))),
                enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(10), borderSide: BorderSide(color: cs.outlineVariant.withAlpha(60))),
              ),
            ),
            const SizedBox(height: 20),

            // Role
            Align(alignment: Alignment.centerLeft, child: Text('Peran', style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600, color: cs.onSurface))),
            const SizedBox(height: 8),
            TextField(
              controller: _roleController,
              style: TextStyle(color: cs.onSurface),
              decoration: InputDecoration(
                hintText: 'Event Organizer, Project Manager, dll',
                filled: true,
                fillColor: cs.surfaceContainerLowest,
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(10), borderSide: BorderSide(color: cs.outlineVariant.withAlpha(60))),
                enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(10), borderSide: BorderSide(color: cs.outlineVariant.withAlpha(60))),
              ),
            ),
            const SizedBox(height: 32),

            SizedBox(
              width: double.infinity,
              height: 52,
              child: ElevatedButton(
                onPressed: () async {
                  await settings.setUserProfile(name: _nameController.text.trim(), role: _roleController.text.trim());
                  if (context.mounted) {
                    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: const Text('Profil disimpan!'), backgroundColor: cs.primary));
                  }
                },
                style: ElevatedButton.styleFrom(backgroundColor: cs.primary, foregroundColor: Colors.white, shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12))),
                child: const Text('Simpan', style: TextStyle(fontSize: 15, fontWeight: FontWeight.w700)),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _pickPhoto(BuildContext context, SettingsProvider settings) async {
    try {
      final result = await FilePicker.platform.pickFiles(type: FileType.image, allowMultiple: false);
      final path = result?.files.single.path;
      if (path == null) return;
      // copy to app dir so it persists
      final dir = await getApplicationDocumentsDirectory();
      final ext = path.contains('.') ? path.split('.').last : 'jpg';
      final saved = io.File('${dir.path}/profile_photo.$ext');
      await io.File(path).copy(saved.path);
      await settings.setProfilePhotoPath(saved.path);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: const Text('Foto profil diperbarui'), backgroundColor: Theme.of(context).colorScheme.primary));
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Gagal memilih foto: $e'), backgroundColor: Colors.red));
      }
    }
  }
}

class _StatCard extends StatelessWidget {
  final ColorScheme cs;
  final String value;
  final String label;
  const _StatCard({required this.cs, required this.value, required this.label});

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 16),
        decoration: BoxDecoration(color: cs.surfaceContainerLowest, borderRadius: BorderRadius.circular(14), border: Border.all(color: cs.outlineVariant.withAlpha(50))),
        child: Column(children: [
          Text(value, style: TextStyle(fontSize: 22, fontWeight: FontWeight.w800, color: cs.primary)),
          const SizedBox(height: 4),
          Text(label, style: TextStyle(fontSize: 12, color: cs.onSurfaceVariant), textAlign: TextAlign.center),
        ]),
      ),
    );
  }
}
