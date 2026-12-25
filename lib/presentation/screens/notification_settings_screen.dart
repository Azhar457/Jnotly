import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../core/services/notification_service.dart';
import '../providers/settings_provider.dart';

/// Notification Settings screen — theme aware with permission handling.
class NotificationSettingsScreen extends StatefulWidget {
  const NotificationSettingsScreen({super.key});

  @override
  State<NotificationSettingsScreen> createState() => _NotificationSettingsScreenState();
}

class _NotificationSettingsScreenState extends State<NotificationSettingsScreen> {
  bool _testing = false;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final settings = context.watch<SettingsProvider>();

    return Scaffold(
      backgroundColor: cs.surface,
      appBar: AppBar(
        backgroundColor: cs.surfaceContainerLowest,
        leading: IconButton(icon: Icon(Icons.arrow_back, color: cs.onSurface), onPressed: () => Navigator.pop(context)),
        title: Text('Notifikasi & Alarm', style: TextStyle(fontWeight: FontWeight.w700, color: cs.onSurface, fontSize: 18)),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(color: cs.primary.withAlpha(20), borderRadius: BorderRadius.circular(12)),
              child: Row(
                children: [
                  Icon(Icons.info_outline, color: cs.primary, size: 20),
                  const SizedBox(width: 12),
                  Expanded(child: Text('Aktifkan izin notifikasi & alarm agar pengingat acara berbunyi tepat waktu.', style: TextStyle(fontSize: 13, color: cs.onSurface))),
                ],
              ),
            ),
            const SizedBox(height: 24),
            _ToggleCard(
              cs: cs,
              icon: Icons.notifications_active_outlined,
              title: 'Pengingat Acara',
              subtitle: 'Terima notifikasi H-30/H-7/H-1 sebelum acara',
              value: settings.notificationsEnabled,
              onChanged: (v) => settings.setNotificationsEnabled(v),
            ),
            const SizedBox(height: 16),
            _ToggleCard(
              cs: cs,
              icon: Icons.alarm,
              title: 'Alarm Harian',
              subtitle: 'Alarm pengingat cek jadwal harian',
              value: settings.dailyAlarmEnabled,
              onChanged: (v) => settings.setDailyAlarmEnabled(v),
            ),
            const SizedBox(height: 16),
            _buildTimeCard(context, cs, settings),
            const SizedBox(height: 16),
            _buildSoundCard(context, cs, settings),
            const SizedBox(height: 16),
            _buildTestButton(cs, settings),
            const SizedBox(height: 24),
            Text('Catatan', style: TextStyle(fontSize: 14, fontWeight: FontWeight.w700, color: cs.onSurface)),
            const SizedBox(height: 8),
            Text(
              '• Pengingat event mengikuti status (H-30/H-7/H-3/H-1) saat notifikasi aktif.\n• Alarm harian berbunyi pada jam yang dipilih.\n• Setelah ganti nada, tekan "Tes bunyi" untuk memastikan suaranya.',
              style: TextStyle(fontSize: 13, color: cs.onSurfaceVariant, height: 1.7),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTimeCard(BuildContext context, ColorScheme cs, SettingsProvider settings) {
    final timeStr = '${settings.alarmTime.hour.toString().padLeft(2, '0')}:${settings.alarmTime.minute.toString().padLeft(2, '0')}';
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(color: cs.surfaceContainerLowest, borderRadius: BorderRadius.circular(14), border: Border.all(color: cs.outlineVariant.withAlpha(60))),
      child: Row(
        children: [
          Container(
            width: 40, height: 40,
            decoration: BoxDecoration(color: cs.primary.withAlpha(20), borderRadius: BorderRadius.circular(10)),
            child: Icon(Icons.access_time, color: cs.primary, size: 20),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text('Waktu Alarm Harian', style: TextStyle(fontSize: 15, fontWeight: FontWeight.w700, color: cs.onSurface)),
              const SizedBox(height: 2),
              Text('Jam $timeStr', style: TextStyle(fontSize: 12, color: cs.onSurfaceVariant)),
            ]),
          ),
          TextButton(
            onPressed: () async {
              final picked = await showTimePicker(context: context, initialTime: settings.alarmTime);
              if (picked != null) settings.setAlarmTime(picked);
            },
            child: Text('Ubah', style: TextStyle(color: cs.primary, fontWeight: FontWeight.w700)),
          ),
        ],
      ),
    );
  }

  Widget _buildSoundCard(BuildContext context, ColorScheme cs, SettingsProvider settings) {
    final soundName = NotificationService.alarmSounds[settings.alarmSound] ?? settings.alarmSound;
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(color: cs.surfaceContainerLowest, borderRadius: BorderRadius.circular(14), border: Border.all(color: cs.outlineVariant.withAlpha(60))),
      child: Row(
        children: [
          Container(
            width: 40, height: 40,
            decoration: BoxDecoration(color: cs.primary.withAlpha(20), borderRadius: BorderRadius.circular(10)),
            child: Icon(Icons.music_note, color: cs.primary, size: 20),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text('Nada Alarm', style: TextStyle(fontSize: 15, fontWeight: FontWeight.w700, color: cs.onSurface)),
              const SizedBox(height: 2),
              Text(soundName, style: TextStyle(fontSize: 12, color: cs.onSurfaceVariant)),
            ]),
          ),
          TextButton(
            onPressed: () => _pickSound(context, settings),
            child: Text('Pilih', style: TextStyle(color: cs.primary, fontWeight: FontWeight.w700)),
          ),
        ],
      ),
    );
  }

  Future<void> _pickSound(BuildContext context, SettingsProvider settings) async {
    final cs = Theme.of(context).colorScheme;
    final selected = await showModalBottomSheet<String>(
      context: context,
      backgroundColor: cs.surfaceContainerLowest,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(20))),
      builder: (ctx) {
        return SafeArea(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const SizedBox(height: 12),
              Container(width: 40, height: 4, decoration: BoxDecoration(color: cs.outlineVariant, borderRadius: BorderRadius.circular(2))),
              const SizedBox(height: 16),
              Text('Pilih Nada Alarm', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700, color: cs.onSurface)),
              const SizedBox(height: 8),
              ...NotificationService.alarmSounds.entries.map((e) {
                final active = e.key == settings.alarmSound;
                return ListTile(
                  leading: Icon(active ? Icons.radio_button_checked : Icons.radio_button_off, color: active ? cs.primary : cs.onSurfaceVariant),
                  title: Text(e.value, style: TextStyle(color: cs.onSurface, fontWeight: active ? FontWeight.w700 : FontWeight.w500)),
                  onTap: () => Navigator.pop(ctx, e.key),
                );
              }),
              const SizedBox(height: 8),
            ],
          ),
        );
      },
    );
    if (selected != null) {
      await settings.setAlarmSound(selected);
    }
  }

  Widget _buildTestButton(ColorScheme cs, SettingsProvider settings) {
    return SizedBox(
      width: double.infinity,
      height: 50,
      child: OutlinedButton.icon(
        onPressed: _testing ? null : () async {
          setState(() => _testing = true);
          try {
            await NotificationService.instance.showTestAlarm(sound: settings.alarmSound);
            if (mounted) {
              ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Tes alarm dikirim (cek notifikasi/bunyi).'), backgroundColor: cs.primary));
            }
          } catch (e) {
            if (mounted) {
              ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Gagal memutar tes: $e'), backgroundColor: Colors.red));
            }
          } finally {
            if (mounted) setState(() => _testing = false);
          }
        },
        icon: _testing
            ? SizedBox(width: 18, height: 18, child: CircularProgressIndicator(strokeWidth: 2, color: cs.primary))
            : Icon(Icons.play_arrow_rounded, color: cs.primary),
        label: Text('Tes bunyi alarm', style: TextStyle(color: cs.primary, fontWeight: FontWeight.w700)),
        style: OutlinedButton.styleFrom(side: BorderSide(color: cs.primary), shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12))),
      ),
    );
  }
}

class _ToggleCard extends StatelessWidget {
  final ColorScheme cs;
  final IconData icon;
  final String title;
  final String subtitle;
  final bool value;
  final ValueChanged<bool> onChanged;
  const _ToggleCard({required this.cs, required this.icon, required this.title, required this.subtitle, required this.value, required this.onChanged});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(color: cs.surfaceContainerLowest, borderRadius: BorderRadius.circular(14), border: Border.all(color: cs.outlineVariant.withAlpha(60))),
      child: Row(
        children: [
          Container(
            width: 40, height: 40,
            decoration: BoxDecoration(color: cs.primary.withAlpha(20), borderRadius: BorderRadius.circular(10)),
            child: Icon(icon, color: cs.primary, size: 20),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(title, style: TextStyle(fontSize: 15, fontWeight: FontWeight.w700, color: cs.onSurface)),
              const SizedBox(height: 2),
              Text(subtitle, style: TextStyle(fontSize: 12, color: cs.onSurfaceVariant)),
            ]),
          ),
          Switch(value: value, onChanged: onChanged, activeTrackColor: cs.primary),
        ],
      ),
    );
  }
}
