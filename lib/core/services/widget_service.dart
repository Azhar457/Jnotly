import 'dart:convert';
import 'package:home_widget/home_widget.dart';
import '../../data/database/database_service.dart';
import '../utils/status_calculator.dart';

/// Pushes compact snapshots to Android home widgets (agenda + catatan).
class WidgetService {
  static const _agendaAndroidName = 'JnotlyWidgetProvider';
  static const _agendaQualified = 'com.jars.jnotly.JnotlyWidgetProvider';
  static const _catatanAndroidName = 'JnotlyCatatanWidgetProvider';
  static const _catatanQualified = 'com.jars.jnotly.JnotlyCatatanWidgetProvider';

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

      final catatanAll = DatabaseService.catatanBox.values
          .where((c) => !c.isArchived)
          .toList()
        ..sort((a, b) {
          if (a.isPinned != b.isPinned) return a.isPinned ? -1 : 1;
          final so = b.sortOrder.compareTo(a.sortOrder);
          if (so != 0) return so;
          return b.updatedAt.compareTo(a.updatedAt);
        });
      final catatanItems = catatanAll.take(5).map((c) {
        final title = c.title.trim().isNotEmpty
            ? c.title.trim()
            : (c.content.trim().isNotEmpty ? c.content.trim().split('\n').first : '(Tanpa judul)');
        final preview = c.content
            .replaceAll(RegExp(r'\[\[(img|audio):[^\]]+\]\]'), '')
            .replaceAll(RegExp(r'(^|\n)\s*[-*]\s*\[[ xX]\]\s*'), ' ')
            .replaceAll(RegExp(r'[*_~`#>\-\[\]]'), ' ')
            .replaceAll(RegExp(r'\s+'), ' ')
            .trim();
        return {
          'id': c.id,
          'title': title,
          'preview': preview.length > 60 ? '${preview.substring(0, 60)}…' : preview,
        };
      }).toList();

      await HomeWidget.saveWidgetData<String>('widget_title', 'Agenda JNOTLY');
      await HomeWidget.saveWidgetData<String>('widget_subtitle', '${upcoming.length} agenda mendatang');
      await HomeWidget.saveWidgetData<String>('widget_items', jsonEncode(items));
      await HomeWidget.updateWidget(
        qualifiedAndroidName: _agendaQualified,
        androidName: _agendaAndroidName,
      );

      await HomeWidget.saveWidgetData<String>('catatan_widget_title', 'Catatan JNOTLY');
      await HomeWidget.saveWidgetData<String>('catatan_widget_subtitle', '${catatanAll.length} catatan');
      await HomeWidget.saveWidgetData<String>('catatan_widget_items', jsonEncode(catatanItems));
      await HomeWidget.updateWidget(
        qualifiedAndroidName: _catatanQualified,
        androidName: _catatanAndroidName,
      );
    } catch (_) {
      // Widget update is best-effort; never block core flows.
    }
  }
}
