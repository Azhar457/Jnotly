import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/settings_provider.dart';

/// Notification Settings screen — theme aware with permission handling.
class NotificationSettingsScreen extends StatelessWidget {
  const NotificationSettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final settings = context.watch<SettingsProvider>();

    return Scaffold(
      backgroundColor: cs.surface,
      appBar: AppBar(
        backgroundColor: cs.surfaceContainerLowest,
        leading: IconButton(icon: Icon(Icons.arrow_back, color: cs.onSurface), onPressed: () => Navigator.pop(context)),
        title: Text('Notifikasi', style: TextStyle(fontWeight: FontWeight.w700, color: cs.onSurface, fontSize: 18)),
      ),
      body: SingleChildScrollView(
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
                  Expanded(child: Text('Aktifkan notifikasi untuk menerima pengingat acara. Izin diperlukan.', style: TextStyle(fontSize: 13, color: cs.primary, fontWeight: FontWeight.w500))),
                ],
              ),
            ),
            const SizedBox(height: 24),

            // Notifications toggle
            _ToggleCard(
              cs: cs,
              icon: Icons.notifications_outlined,
              title: 'Notifikasi Push',
              subtitle: 'Pengingat acara mendekati H-hari',
              value: settings.notificationsEnabled,
              onChanged: (v) async {
                await settings.setNotificationsEnabled(v);
                if (v && context.mounted) {
                  _requestNotificationPermission(context);
                }
              },
            ),
            const SizedBox(height: 12),

            // Daily alarm
            _ToggleCard(
              cs: cs,
              icon: Icons.alarm,
              title: 'Alarm Harian',
              subtitle: 'Ringkasan acara setiap pagi',
              value: settings.dailyAlarmEnabled,
              onChanged: (v) => settings.setDailyAlarmEnabled(v),
            ),
            const SizedBox(height: 12),

            // Alarm time picker
            if (settings.dailyAlarmEnabled)
              GestureDetector(
                onTap: () => _pickAlarmTime(context, settings),
                child: Container(
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(color: cs.surfaceContainerLowest, borderRadius: BorderRadius.circular(16)),
                  child: Row(
                    children: [
                      Icon(Icons.access_time, color: cs.primary, size: 22),
                      const SizedBox(width: 16),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text('Waktu Alarm', style: TextStyle(fontSize: 15, fontWeight: FontWeight.w600, color: cs.onSurface)),
                            Text(settings.alarmTime.format(context), style: TextStyle(fontSize: 12, color: cs.onSurfaceVariant)),
                          ],
                        ),
                      ),
                      Icon(Icons.chevron_right, color: cs.outlineVariant, size: 20),
                    ],
                  ),
                ),
              ),
            const SizedBox(height: 12),

            // Vibration
            _ToggleCard(
              cs: cs,
              icon: Icons.vibration,
              title: 'Getar',
              subtitle: 'Getar saat menerima notifikasi',
              value: settings.vibrationEnabled,
              onChanged: (v) => settings.setVibrationEnabled(v),
            ),
          ],
        ),
      ),
    );
  }

  void _requestNotificationPermission(BuildContext context) {
    // On web/desktop, just show a message
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Izin notifikasi diperlukan. Aktifkan di pengaturan perangkat jika diminta.')),
    );
    // On Android, permission_handler would be used:
    // final status = await Permission.notification.request();
    // if (status.isDenied) { show settings dialog }
  }

  void _pickAlarmTime(BuildContext context, SettingsProvider settings) async {
    final picked = await showTimePicker(context: context, initialTime: settings.alarmTime);
    if (picked != null) settings.setAlarmTime(picked);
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
      decoration: BoxDecoration(color: cs.surfaceContainerLowest, borderRadius: BorderRadius.circular(16)),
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
                Text(subtitle, style: TextStyle(fontSize: 12, color: cs.onSurfaceVariant)),
              ],
            ),
          ),
          Switch(value: value, onChanged: onChanged),
        ],
      ),
    );
  }
}
