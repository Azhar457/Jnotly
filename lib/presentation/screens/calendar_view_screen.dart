import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import 'package:table_calendar/table_calendar.dart';

import '../providers/holiday_provider.dart';
import '../providers/note_provider.dart';

/// Calendar view — week-focused planner with holiday + event markers.
class CalendarViewScreen extends StatefulWidget {
  const CalendarViewScreen({super.key});

  @override
  State<CalendarViewScreen> createState() => _CalendarViewScreenState();
}

class _CalendarViewScreenState extends State<CalendarViewScreen> {
  CalendarFormat _calendarFormat = CalendarFormat.week;
  DateTime _focusedDay = DateTime.now();
  DateTime? _selectedDay;

  @override
  void initState() {
    super.initState();
    final now = DateTime.now();
    _selectedDay = DateTime(now.year, now.month, now.day);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      context.read<HolidayProvider>().ensureYear(_focusedDay.year);
    });
  }

  DateTime _dayOnly(DateTime d) => DateTime(d.year, d.month, d.day);

  DateTime _weekStart(DateTime d) {
    final day = _dayOnly(d);
    // Sunday as first day (matches table_calendar locale default for id/intl).
    return day.subtract(Duration(days: day.weekday % 7));
  }

  DateTime _weekEnd(DateTime d) => _weekStart(d).add(const Duration(days: 6));

  int _weekOfMonth(DateTime d) {
    final first = DateTime(d.year, d.month, 1);
    final firstWeekStart = _weekStart(first);
    final diffDays = _dayOnly(d).difference(firstWeekStart).inDays;
    return (diffDays ~/ 7) + 1;
  }

  String _rangeLabel(DateTime focused) {
    final start = _weekStart(focused);
    final end = _weekEnd(focused);
    final sameMonth = start.month == end.month && start.year == end.year;
    final sameYear = start.year == end.year;
    final dFmt = DateFormat('d MMM', 'id');
    final dOnly = DateFormat('d', 'id');
    if (sameMonth) {
      return '${dOnly.format(start)} - ${dFmt.format(end)} ${end.year}';
    }
    if (sameYear) {
      return '${dFmt.format(start)} - ${dFmt.format(end)} ${end.year}';
    }
    return '${dFmt.format(start)} ${start.year} - ${dFmt.format(end)} ${end.year}';
  }

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final noteProvider = context.watch<NoteProvider>();
    final holidayProvider = context.watch<HolidayProvider>();
    final eventMap = noteProvider.getEventMap();
    final selected = _selectedDay ?? _dayOnly(DateTime.now());
    final selectedEvents = noteProvider.getNotesForDate(selected);
    final selectedHolidays = holidayProvider.holidaysForDate(selected);
    final dateFormat = DateFormat('EEEE, dd MMM yyyy', 'id');
    final weekNo = _weekOfMonth(_focusedDay);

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
          Container(
            margin: const EdgeInsets.fromLTRB(16, 12, 16, 0),
            padding: const EdgeInsets.fromLTRB(12, 12, 12, 8),
            decoration: BoxDecoration(color: cs.surfaceContainerLowest, borderRadius: BorderRadius.circular(16)),
            child: Column(
              children: [
                Row(
                  children: [
                    _navBtn(cs, Icons.chevron_left, () {
                      final next = _focusedDay.subtract(Duration(days: _calendarFormat == CalendarFormat.month ? 30 : 7));
                      setState(() => _focusedDay = next);
                      context.read<HolidayProvider>().ensureYear(next.year);
                    }),
                    Expanded(
                      child: Column(
                        children: [
                          Text(
                            _rangeLabel(_focusedDay),
                            textAlign: TextAlign.center,
                            style: TextStyle(fontSize: 15, fontWeight: FontWeight.w700, color: cs.onSurface),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            _calendarFormat == CalendarFormat.month
                                ? DateFormat('MMMM yyyy', 'id').format(_focusedDay)
                                : 'Minggu ke-$weekNo',
                            style: TextStyle(fontSize: 11, color: cs.onSurfaceVariant, fontWeight: FontWeight.w500),
                          ),
                        ],
                      ),
                    ),
                    _navBtn(cs, Icons.chevron_right, () {
                      final next = _focusedDay.add(Duration(days: _calendarFormat == CalendarFormat.month ? 30 : 7));
                      setState(() => _focusedDay = next);
                      context.read<HolidayProvider>().ensureYear(next.year);
                    }),
                    const SizedBox(width: 4),
                    InkWell(
                      borderRadius: BorderRadius.circular(8),
                      onTap: () => setState(() {
                        _calendarFormat = _calendarFormat == CalendarFormat.week ? CalendarFormat.month : CalendarFormat.week;
                      }),
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                        decoration: BoxDecoration(color: cs.primary.withAlpha(18), borderRadius: BorderRadius.circular(8)),
                        child: Text(
                          _calendarFormat == CalendarFormat.week ? 'Minggu' : 'Bulan',
                          style: TextStyle(fontSize: 11, fontWeight: FontWeight.w700, color: cs.primary),
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 4),
                TableCalendar(
                  firstDay: DateTime.utc(2020),
                  lastDay: DateTime.utc(2035),
                  focusedDay: _focusedDay,
                  calendarFormat: _calendarFormat,
                  availableCalendarFormats: const {CalendarFormat.week: 'Minggu', CalendarFormat.month: 'Bulan'},
                  locale: 'id_ID',
                  startingDayOfWeek: StartingDayOfWeek.sunday,
                  headerVisible: false,
                  selectedDayPredicate: (day) => isSameDay(_selectedDay, day),
                  holidayPredicate: (day) => holidayProvider.isHoliday(day),
                  onDaySelected: (selected, focused) => setState(() {
                    _selectedDay = _dayOnly(selected);
                    _focusedDay = focused;
                  }),
                  onFormatChanged: (format) => setState(() => _calendarFormat = format),
                  onPageChanged: (focused) {
                    _focusedDay = focused;
                    context.read<HolidayProvider>().ensureYear(focused.year);
                  },
                  eventLoader: (day) {
                    final key = _dayOnly(day);
                    final events = eventMap[key] ?? const [];
                    // Encode holiday presence as a synthetic marker via calendarBuilders; keep events here.
                    return events;
                  },
                  calendarBuilders: CalendarBuilders(
                    markerBuilder: (context, day, events) {
                      final hasHoliday = holidayProvider.isHoliday(day);
                      final hasEvent = events.isNotEmpty;
                      if (!hasHoliday && !hasEvent) return const SizedBox.shrink();
                      return Padding(
                        padding: const EdgeInsets.only(top: 2),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            if (hasEvent) _dot(cs.primary),
                            if (hasEvent && hasHoliday) const SizedBox(width: 3),
                            if (hasHoliday) _dot(Colors.red.shade500),
                          ],
                        ),
                      );
                    },
                  ),
                  calendarStyle: CalendarStyle(
                    todayDecoration: BoxDecoration(color: cs.primary.withAlpha(40), shape: BoxShape.circle),
                    todayTextStyle: TextStyle(color: cs.primary, fontWeight: FontWeight.w700),
                    selectedDecoration: BoxDecoration(color: cs.primary, shape: BoxShape.circle),
                    selectedTextStyle: TextStyle(color: cs.onPrimary, fontWeight: FontWeight.w700),
                    markersMaxCount: 0, // rendered by markerBuilder
                    holidayTextStyle: TextStyle(color: Colors.red.shade700, fontWeight: FontWeight.w600),
                    holidayDecoration: const BoxDecoration(shape: BoxShape.circle),
                    defaultTextStyle: TextStyle(color: cs.onSurface),
                    weekendTextStyle: TextStyle(color: Colors.red.shade400),
                    outsideTextStyle: TextStyle(color: cs.outlineVariant),
                    cellMargin: const EdgeInsets.all(4),
                  ),
                  daysOfWeekStyle: DaysOfWeekStyle(
                    weekdayStyle: TextStyle(fontSize: 11, fontWeight: FontWeight.w700, color: cs.onSurfaceVariant),
                    weekendStyle: TextStyle(fontSize: 11, fontWeight: FontWeight.w700, color: Colors.red.shade300),
                  ),
                ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 10, 20, 6),
            child: Row(
              children: [
                _legendDot(Colors.red.shade500, 'Libur/Cuti'),
                const SizedBox(width: 12),
                _legendDot(cs.primary, 'Acara'),
                const Spacer(),
                Text(
                  DateFormat('dd MMM', 'id').format(selected),
                  style: TextStyle(fontSize: 11, fontWeight: FontWeight.w600, color: cs.onSurfaceVariant),
                ),
              ],
            ),
          ),
          Expanded(
            child: (selectedHolidays.isEmpty && selectedEvents.isEmpty)
                ? Center(
                    child: Column(mainAxisSize: MainAxisSize.min, children: [
                      Icon(Icons.event_available_outlined, size: 40, color: cs.outlineVariant),
                      const SizedBox(height: 10),
                      Text('Tidak ada acara/libur', style: TextStyle(color: cs.onSurfaceVariant)),
                      const SizedBox(height: 4),
                      Text(dateFormat.format(selected), style: TextStyle(fontSize: 12, color: cs.outline)),
                    ]),
                  )
                : ListView(
                    padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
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
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Container(
                                    width: 4, height: 38,
                                    decoration: BoxDecoration(color: Colors.red.shade500, borderRadius: BorderRadius.circular(2)),
                                  ),
                                  const SizedBox(width: 10),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment: CrossAxisAlignment.start,
                                      children: [
                                        Text(h.name, style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600, color: Colors.red.shade800)),
                                        const SizedBox(height: 4),
                                        Container(
                                          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                                          decoration: BoxDecoration(color: Colors.red.shade100, borderRadius: BorderRadius.circular(8)),
                                          child: Text(
                                            h.isCutiBersama ? 'Cuti bersama' : 'Hari libur nasional',
                                            style: TextStyle(fontSize: 10, fontWeight: FontWeight.w700, color: Colors.red.shade700),
                                          ),
                                        ),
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
                              padding: const EdgeInsets.all(14),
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
                                          note.isMultiDay && note.eventEndDate != null
                                              ? '${DateFormat('dd MMM', 'id').format(note.eventDate)} - ${DateFormat('dd MMM', 'id').format(note.eventEndDate!)}'
                                              : DateFormat('dd MMM yyyy', 'id').format(note.eventDate),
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

  Widget _navBtn(ColorScheme cs, IconData icon, VoidCallback onTap) {
    return InkWell(
      borderRadius: BorderRadius.circular(8),
      onTap: onTap,
      child: Padding(padding: const EdgeInsets.all(4), child: Icon(icon, size: 22, color: cs.onSurfaceVariant)),
    );
  }

  static Widget _dot(Color color) => Container(
        width: 5,
        height: 5,
        decoration: BoxDecoration(color: color, shape: BoxShape.circle),
      );

  Widget _legendDot(Color color, String label) {
    return Row(mainAxisSize: MainAxisSize.min, children: [
      _dot(color),
      const SizedBox(width: 6),
      Text(label, style: TextStyle(fontSize: 11, color: Theme.of(context).colorScheme.onSurfaceVariant)),
    ]);
  }
}
