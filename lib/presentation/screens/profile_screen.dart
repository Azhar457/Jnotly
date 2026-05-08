import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/settings_provider.dart';
import '../providers/note_provider.dart';

/// Profile screen — edit name, role, view stats.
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
    final settings = context.watch<SettingsProvider>();
    final initials = settings.userName.isNotEmpty
        ? settings.userName.split(' ').map((w) => w.isNotEmpty ? w[0] : '').take(2).join().toUpperCase()
        : 'EO';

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
            CircleAvatar(
              radius: 48,
              backgroundColor: cs.primary,
              child: Text(initials, style: TextStyle(color: cs.onPrimary, fontSize: 28, fontWeight: FontWeight.w800)),
            ),
            const SizedBox(height: 24),

            // Name field
            TextFormField(
              controller: _nameController,
              decoration: const InputDecoration(labelText: 'Nama', hintText: 'Masukkan nama Anda'),
              onChanged: (v) => settings.setUserName(v),
            ),
            const SizedBox(height: 16),

            // Role field
            TextFormField(
              controller: _roleController,
              decoration: const InputDecoration(labelText: 'Role', hintText: 'Event Organizer'),
              onChanged: (v) => settings.setUserRole(v),
            ),
            const SizedBox(height: 32),

            // Stats
            Text('STATISTIK', style: TextStyle(fontSize: 11, fontWeight: FontWeight.w800, color: cs.onSurfaceVariant, letterSpacing: 1.5)),
            const SizedBox(height: 16),
            Row(
              children: [
                _StatCard(label: 'Total Acara', value: '${noteProvider.totalNotes}', color: cs.primary, cs: cs),
                const SizedBox(width: 12),
                _StatCard(label: 'Aktif', value: '${noteProvider.activeCount}', color: const Color(0xFF3B82F6), cs: cs),
                const SizedBox(width: 12),
                _StatCard(label: 'Selesai', value: '${noteProvider.completedCount}', color: const Color(0xFF10B981), cs: cs),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _StatCard extends StatelessWidget {
  final String label;
  final String value;
  final Color color;
  final ColorScheme cs;
  const _StatCard({required this.label, required this.value, required this.color, required this.cs});

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(color: cs.surfaceContainerLowest, borderRadius: BorderRadius.circular(16)),
        child: Column(
          children: [
            Text(value, style: TextStyle(fontSize: 24, fontWeight: FontWeight.w800, color: color)),
            const SizedBox(height: 4),
            Text(label, style: TextStyle(fontSize: 11, color: cs.onSurfaceVariant, fontWeight: FontWeight.w600)),
          ],
        ),
      ),
    );
  }
}
