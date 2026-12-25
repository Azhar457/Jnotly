import 'dart:convert';
import 'package:home_widget/home_widget.dart';
import '../../data/database/database_service.dart';
import '../utils/status_calculator.dart';

/// Pushes a compact snapshot of upcoming events to the Android home widget.
class WidgetService {
  static const _androidName = 'JnotlyWidgetProvider';
  static const _qualifiedAndroidName = 'com.jars.jnotly.JnotlyWidgetProvider';

  static Future<void> update() async {
    try {
      final notes = DatabaseService.notesBox.values
          .where((n) => !n.isArchived)
          .toList()
        ..sort((a, b) => a.eventDate.compareTo(b.eventDate));

      final now = DateTime.now();
      final today = DateTime(now.year, now.month, now.day);
      final upcoming = notes.where((n) {
        final end = n.eventEndDate ?? n.eventDate;
        final endDay = DateTime(end.year, end.month, end.day);
        return !endDay.isBefore(today);
      }).take(5).toList();

      final statuses = {for (final s in DatabaseService.statusBox.values) s.id: s};
      final items = upcoming.map((n) {
        final status = statuses[n.statusId];
        final statusName = status?.name ?? '';
        final statusColor = status?.color ?? '#6B7280';
        final days = StatusCalculator.getDaysRemaining(n.eventDate);
        final hLabel = days > 0 ? 'H-$days' : (days == 0 ? 'Hari Ini' : 'Lewat');
        return {
          'title': n.title,
          'h': hLabel,
          'status': statusName,
          'color': statusColor,
        };
      }).toList();

      final catatanCount = DatabaseService.catatanBox.length;
      await HomeWidget.saveWidgetData<String>('widget_title', 'JNOTLY');
      await HomeWidget.saveWidgetData<String>('widget_subtitle', '$catatanCount catatan • ${upcoming.length} agenda');
      await HomeWidget.saveWidgetData<String>('widget_items', jsonEncode(items));
      await HomeWidget.updateWidget(
        qualifiedAndroidName: _qualifiedAndroidName,
        androidName: _androidName,
      );
    } catch (_) {
      // Widget update is best-effort; never block core flows.
    }
  }
}
