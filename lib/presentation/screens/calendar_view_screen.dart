import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:table_calendar/table_calendar.dart';
import 'package:intl/intl.dart';
import '../providers/note_provider.dart';
import '../providers/holiday_provider.dart';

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
  void initState() {
    super.initState();
    _selectedDay = DateTime.now();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      context.read<HolidayProvider>().ensureYear(_focusedDay.year);
    });
  }

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final noteProvider = context.watch<NoteProvider>();
    final holidayProvider = context.watch<HolidayProvider>();
    final eventMap = noteProvider.getEventMap();
    final selectedEvents = _selectedDay != null
        ? noteProvider.getNotesForDate(_selectedDay!)
        : [];
    final selectedHolidays = _selectedDay != null ? holidayProvider.holidaysForDate(_selectedDay!) : const [];
    final dateFormat = DateFormat('dd MMM yyyy', 'id');

    return Scaffold(
      backgroundColor: cs.surface,
      appBar: AppBar(
        backgroundColor: cs.surfaceContainerLowest,
        title: Text('Kalender', style: TextStyle(fontWeight: FontWeight.w700, color: cs.onSurface, fontSize: 18)),
        actions: [
          if (holidayProvider.isLoading)
            const Padding(
              padding: EdgeInsets.only(right: 16),
              child: SizedBox(width: 18, height: 18, child: CircularProgressIndicator(strokeWidth: 2)),
            )
          else
            IconButton(
              tooltip: 'Muat ulang hari libur',
              icon: Icon(Icons.refresh, color: cs.onSurfaceVariant),
              onPressed: () => context.read<HolidayProvider>().ensureYear(_focusedDay.year, forceRefresh: true),
            ),
        ],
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
              holidayPredicate: (day) => holidayProvider.isHoliday(day),
              onDaySelected: (selected, focused) => setState(() { _selectedDay = selected; _focusedDay = focused; }),
              onFormatChanged: (format) => setState(() => _calendarFormat = format),
              onPageChanged: (focused) {
                _focusedDay = focused;
                context.read<HolidayProvider>().ensureYear(focused.year);
              },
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
                holidayTextStyle: TextStyle(color: Colors.red.shade700, fontWeight: FontWeight.w600),
                holidayDecoration: const BoxDecoration(shape: BoxShape.circle),
                defaultTextStyle: TextStyle(color: cs.onSurface),
                weekendTextStyle: TextStyle(color: Colors.red.shade400),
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
                weekendStyle: TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: Colors.red.shade300),
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 0, 20, 8),
            child: Row(
              children: [
                _legendDot(Colors.red.shade500, 'Libur/Cuti bersama'),
                const SizedBox(width: 12),
                _legendDot(cs.primary, 'Acara'),
              ],
            ),
          ),
          // Holiday + events list for selected day
          Expanded(
            child: (selectedHolidays.isEmpty && selectedEvents.isEmpty)
                ? Center(child: Text(_selectedDay == null ? 'Pilih tanggal' : 'Tidak ada acara/libur', style: TextStyle(color: cs.onSurfaceVariant)))
                : ListView(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    children: [
                      ...selectedHolidays.map((h) => Padding(
                            padding: const EdgeInsets.only(bottom: 8),
                            child: Container(
                              padding: const EdgeInsets.all(14),
                              decoration: BoxDecoration(
                                color: Colors.red.shade50,
                                borderRadius: BorderRadius.circular(12),
                                border: Border.all(color: Colors.red.shade100),
                              ),
                              child: Row(
                                children: [
                                  Icon(Icons.event_busy, size: 18, color: Colors.red.shade600),
                                  const SizedBox(width: 10),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment: CrossAxisAlignment.start,
                                      children: [
                                        Text(h.name, style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600, color: Colors.red.shade800)),
                                        const SizedBox(height: 2),
                                        Text(h.isCutiBersama ? 'Cuti bersama' : 'Hari libur nasional', style: TextStyle(fontSize: 12, color: Colors.red.shade600)),
                                      ],
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          )),
                      ...selectedEvents.map((note) {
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
                      }),
                    ],
                  ),
          ),
        ],
      ),
    );
  }

  Widget _legendDot(Color color, String label) {
    return Row(mainAxisSize: MainAxisSize.min, children: [
      Container(width: 8, height: 8, decoration: BoxDecoration(color: color, shape: BoxShape.circle)),
      const SizedBox(width: 6),
      Text(label, style: TextStyle(fontSize: 11, color: Theme.of(context).colorScheme.onSurfaceVariant)),
    ]);
  }
}
