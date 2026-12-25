import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:table_calendar/table_calendar.dart';
import 'package:intl/intl.dart';
import '../providers/note_provider.dart';

/// Calendar view screen — theme aware.
class CalendarViewScreen extends StatefulWidget {
  const CalendarViewScreen({super.key});

  @override
  State<CalendarViewScreen> createState() => _CalendarViewScreenState();
}

class _CalendarViewScreenState extends State<CalendarViewScreen> {
  CalendarFormat _calendarFormat = CalendarFormat.month;
  DateTime _focusedDay = DateTime.now();
  DateTime? _selectedDay;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final noteProvider = context.watch<NoteProvider>();
    final eventMap = noteProvider.getEventMap();
    final selectedEvents = _selectedDay != null
        ? noteProvider.getNotesForDate(_selectedDay!)
        : [];
    final dateFormat = DateFormat('dd MMM yyyy', 'id');

    return Scaffold(
      backgroundColor: cs.surface,
      appBar: AppBar(
        backgroundColor: cs.surfaceContainerLowest,
        title: Text('Kalender', style: TextStyle(fontWeight: FontWeight.w700, color: cs.onSurface, fontSize: 18)),
      ),
      body: Column(
        children: [
          // Calendar
          Container(
            margin: const EdgeInsets.all(16),
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(color: cs.surfaceContainerLowest, borderRadius: BorderRadius.circular(16)),
            child: TableCalendar(
              firstDay: DateTime.utc(2020),
              lastDay: DateTime.utc(2030),
              focusedDay: _focusedDay,
              calendarFormat: _calendarFormat,
              locale: 'id',
              selectedDayPredicate: (day) => isSameDay(_selectedDay, day),
              onDaySelected: (selected, focused) => setState(() { _selectedDay = selected; _focusedDay = focused; }),
              onFormatChanged: (format) => setState(() => _calendarFormat = format),
              onPageChanged: (focused) => _focusedDay = focused,
              eventLoader: (day) {
                final key = DateTime(day.year, day.month, day.day);
                return eventMap[key] ?? [];
              },
              calendarStyle: CalendarStyle(
                todayDecoration: BoxDecoration(color: cs.primary.withAlpha(40), shape: BoxShape.circle),
                todayTextStyle: TextStyle(color: cs.primary, fontWeight: FontWeight.w700),
                selectedDecoration: BoxDecoration(color: cs.primary, shape: BoxShape.circle),
                selectedTextStyle: TextStyle(color: cs.onPrimary, fontWeight: FontWeight.w700),
                markerDecoration: BoxDecoration(color: cs.primary, shape: BoxShape.circle),
                markerSize: 5,
                markersMaxCount: 3,
                defaultTextStyle: TextStyle(color: cs.onSurface),
                weekendTextStyle: TextStyle(color: cs.onSurfaceVariant),
                outsideTextStyle: TextStyle(color: cs.outlineVariant),
              ),
              headerStyle: HeaderStyle(
                titleCentered: true,
                formatButtonVisible: false,
                titleTextStyle: TextStyle(fontSize: 16, fontWeight: FontWeight.w700, color: cs.onSurface),
                leftChevronIcon: Icon(Icons.chevron_left, color: cs.onSurfaceVariant),
                rightChevronIcon: Icon(Icons.chevron_right, color: cs.onSurfaceVariant),
              ),
              daysOfWeekStyle: DaysOfWeekStyle(
                weekdayStyle: TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: cs.onSurfaceVariant),
                weekendStyle: TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: cs.onSurfaceVariant),
              ),
            ),
          ),
          // Events list for selected day
          Expanded(
            child: selectedEvents.isEmpty
                ? Center(child: Text(_selectedDay == null ? 'Pilih tanggal' : 'Tidak ada acara', style: TextStyle(color: cs.onSurfaceVariant)))
                : ListView.builder(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    itemCount: selectedEvents.length,
                    itemBuilder: (context, index) {
                      final note = selectedEvents[index];
                      final status = noteProvider.getStatusForNote(note);
                      final statusColor = status != null ? Color(status.colorValue) : cs.primary;
                      return Padding(
                        padding: const EdgeInsets.only(bottom: 8),
                        child: GestureDetector(
                          onTap: () => Navigator.pushNamed(context, '/note-detail', arguments: note.id),
                          child: Container(
                            padding: const EdgeInsets.all(16),
                            decoration: BoxDecoration(color: cs.surfaceContainerLowest, borderRadius: BorderRadius.circular(12)),
                            child: Row(
                              children: [
                                Container(width: 4, height: 40, decoration: BoxDecoration(color: statusColor, borderRadius: BorderRadius.circular(2))),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Text(note.title, style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600, color: cs.onSurface)),
                                      const SizedBox(height: 2),
                                      Text(
                                        note.isMultiDay
                                            ? '${dateFormat.format(note.eventDate)} - ${dateFormat.format(note.eventEndDate!)}'
                                            : dateFormat.format(note.eventDate),
                                        style: TextStyle(fontSize: 12, color: cs.onSurfaceVariant),
                                      ),
                                    ],
                                  ),
                                ),
                                Container(
                                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                                  decoration: BoxDecoration(color: statusColor.withAlpha(25), borderRadius: BorderRadius.circular(8)),
                                  child: Text(status?.name ?? '', style: TextStyle(fontSize: 10, fontWeight: FontWeight.w700, color: statusColor)),
                                ),
                              ],
                            ),
                          ),
                        ),
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }
}
