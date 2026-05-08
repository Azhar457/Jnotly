import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../core/constants/app_constants.dart';
import '../providers/settings_provider.dart';

/// Settings screen matching the Stitch design (04_settings).
/// Updated with Dark Mode, Profile, Privacy Policy, Backup/Restore navigation.
class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final settings = context.watch<SettingsProvider>();

    return Scaffold(
      backgroundColor: cs.surface,
      appBar: AppBar(
        backgroundColor: cs.surfaceContainerLowest,
        elevation: 0,
        title: Text('Pengaturan', style: TextStyle(fontWeight: FontWeight.w700, color: cs.onSurface, fontSize: 18)),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Account section
            _SectionHeader(title: 'Akun', cs: cs),
            const SizedBox(height: 12),
            _SettingsCard(
              cs: cs,
              children: [
                _SettingsItem(
                  cs: cs,
                  icon: Icons.person_outline,
                  title: 'Profil',
                  subtitle: settings.userName.isNotEmpty ? settings.userName : settings.userRole,
                  onTap: () => Navigator.of(context).pushNamed('/profile'),
                ),
              ],
            ),
            const SizedBox(height: 28),

            // Preferences
            _SectionHeader(title: 'Preferensi', cs: cs),
            const SizedBox(height: 12),
            _SettingsCard(
              cs: cs,
              children: [
                _SettingsItem(
                  cs: cs,
                  icon: Icons.palette_outlined,
                  title: 'Tema',
                  subtitle: settings.themeMode == ThemeMode.dark ? 'Gelap' : settings.themeMode == ThemeMode.system ? 'Sistem' : 'Terang',
                  onTap: () => _showThemeDialog(context, settings),
                ),
              ],
            ),
            const SizedBox(height: 28),

            // Status Rules
            _SectionHeader(title: 'Manajemen Status', cs: cs),
            const SizedBox(height: 12),
            _SettingsCard(
              cs: cs,
              children: [
                _SettingsItem(
                  cs: cs,
                  icon: Icons.rule_rounded,
                  title: 'Aturan Status',
                  subtitle: 'Kelola aturan status otomatis',
                  onTap: () => Navigator.of(context).pushNamed('/status-rules'),
                ),
              ],
            ),
            const SizedBox(height: 28),

            // Notifications
            _SectionHeader(title: 'Notifikasi', cs: cs),
            const SizedBox(height: 12),
            _SettingsCard(
              cs: cs,
              children: [
                _SettingsItem(
                  cs: cs,
                  icon: Icons.notifications_outlined,
                  title: 'Pengaturan Notifikasi',
                  subtitle: 'Notifikasi push & alarm harian',
                  onTap: () => Navigator.of(context).pushNamed('/notification-settings'),
                ),
              ],
            ),
            const SizedBox(height: 28),

            // Data
            _SectionHeader(title: 'Data', cs: cs),
            const SizedBox(height: 12),
            _SettingsCard(
              cs: cs,
              children: [
                _SettingsItem(
                  cs: cs,
                  icon: Icons.backup_outlined,
                  title: 'Backup & Restore',
                  subtitle: 'Cadangkan, ekspor, atau pulihkan data',
                  onTap: () => Navigator.of(context).pushNamed('/backup-restore'),
                ),
              ],
            ),
            const SizedBox(height: 28),

            // About
            _SectionHeader(title: 'Tentang', cs: cs),
            const SizedBox(height: 12),
            _SettingsCard(
              cs: cs,
              children: [
                _SettingsItem(
                  cs: cs,
                  icon: Icons.workspace_premium,
                  title: 'Hapus Iklan',
                  subtitle: 'Tukarkan voucher JNOTLY Pro',
                  onTap: () => Navigator.of(context).pushNamed('/remove-ads'),
                ),
                _SettingsItem(
                  cs: cs,
                  icon: Icons.info_outline,
                  title: 'Tentang Jnotly',
                  subtitle: AppConstants.appVersion,
                  onTap: () {},
                ),
                _SettingsItem(
                  cs: cs,
                  icon: Icons.privacy_tip_outlined,
                  title: 'Kebijakan Privasi',
                  subtitle: 'Perlindungan data Anda',
                  onTap: () => Navigator.of(context).pushNamed('/privacy-policy'),
                ),
              ],
            ),
            const SizedBox(height: 40),
          ],
        ),
      ),
    );
  }

  void _showThemeDialog(BuildContext context, SettingsProvider settings) {
    showDialog(
      context: context,
      builder: (ctx) {
        return AlertDialog(
          title: const Text('Pilih Tema'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              _themeOption(ctx, settings, ThemeMode.light, 'Terang', Icons.light_mode),
              _themeOption(ctx, settings, ThemeMode.dark, 'Gelap', Icons.dark_mode),
              _themeOption(ctx, settings, ThemeMode.system, 'Ikuti Sistem', Icons.settings_suggest),
            ],
          ),
        );
      },
    );
  }

  Widget _themeOption(BuildContext ctx, SettingsProvider settings, ThemeMode mode, String label, IconData icon) {
    final isSelected = settings.themeMode == mode;
    final cs = Theme.of(ctx).colorScheme;
    return ListTile(
      leading: Icon(icon, color: isSelected ? cs.primary : cs.onSurfaceVariant),
      title: Text(label, style: TextStyle(fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500)),
      trailing: isSelected ? Icon(Icons.check_circle, color: cs.primary) : null,
      onTap: () { settings.setThemeMode(mode); Navigator.pop(ctx); },
    );
  }
}

class _SectionHeader extends StatelessWidget {
  final String title;
  final ColorScheme cs;
  const _SectionHeader({required this.title, required this.cs});

  @override
  Widget build(BuildContext context) {
    return Text(
      title.toUpperCase(),
      style: TextStyle(fontSize: 11, fontWeight: FontWeight.w800, color: cs.onSurfaceVariant, letterSpacing: 1.5),
    );
  }
}

class _SettingsCard extends StatelessWidget {
  final List<Widget> children;
  final ColorScheme cs;
  const _SettingsCard({required this.children, required this.cs});

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(color: cs.surfaceContainerLowest, borderRadius: BorderRadius.circular(16)),
      child: Column(children: children),
    );
  }
}

class _SettingsItem extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;
  final VoidCallback onTap;
  final ColorScheme cs;

  const _SettingsItem({required this.icon, required this.title, required this.subtitle, required this.onTap, required this.cs});

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(16),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
        child: Row(
          children: [
            Container(
              width: 40, height: 40,
              decoration: BoxDecoration(color: cs.surfaceContainerLow, borderRadius: BorderRadius.circular(12)),
              child: Icon(icon, size: 20, color: cs.primary),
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
