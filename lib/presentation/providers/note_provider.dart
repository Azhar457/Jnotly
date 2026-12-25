import 'package:flutter/material.dart';
import 'package:uuid/uuid.dart';
import '../../data/models/note_model.dart';
import '../../data/models/status_model.dart';
import '../../data/models/reminder_model.dart';
import '../../data/repositories/note_repository_impl.dart';
import '../../data/repositories/status_repository_impl.dart';
import '../../core/utils/status_calculator.dart';
import '../../core/services/notification_service.dart';
import '../../core/services/widget_service.dart';
import '../../data/database/database_service.dart';

/// Provider for managing notes/events state.
/// Handles CRUD operations and auto-status calculation.
class NoteProvider extends ChangeNotifier {
  final NoteRepositoryImpl _noteRepo = NoteRepositoryImpl();
  final StatusRepositoryImpl _statusRepo = StatusRepositoryImpl();
  final Uuid _uuid = const Uuid();

  List<NoteModel> _notes = [];
  String _activeFilter = 'all';
  String _searchQuery = '';

  List<NoteModel> get notes => _getFilteredNotes();
  List<NoteModel> get allNotes => _notes;
  String get activeFilter => _activeFilter;
  String get searchQuery => _searchQuery;

  // ── Dashboard stats ────────────────────────────────────────
  int get totalNotes => _notes.length;

  int get completedCount => _notes.where((n) {
        final status = _getAutoStatus(n);
        return status?.name == 'Completed';
      }).length;

  int get activeCount => _notes.length - completedCount;

  int get onTrackCount => _notes.where((n) {
        final status = _getAutoStatus(n);
        return status?.name == 'On Track';
      }).length;

  int get urgentCount => _notes.where((n) {
        final status = _getAutoStatus(n);
        return status?.name == 'Urgent' || status?.name == 'Critical';
      }).length;

  /// Load all notes from database.
  void loadNotes() {
    _notes = _noteRepo.getAllNotes();
    notifyListeners();
    WidgetService.update();
  }

  /// Create a new note with optional multi-day support.
  Future<void> createNote({
    required String title,
    String description = '',
    required DateTime eventDate,
    DateTime? eventEndDate,
    bool hasReminder = false,
    TimeOfDay? reminderTime,
  }) async {
    final now = DateTime.now();
    final statuses = _statusRepo.getAllStatuses().where((s) => s.name != 'Completed').toList();
    final autoStatus = StatusCalculator.calculateStatus(
      eventDate: eventDate,
      currentDate: now,
      statusRules: statuses,
    );

    final note = NoteModel(
      id: _uuid.v4(),
      title: title,
      description: description,
      eventDate: eventDate,
      eventEndDate: eventEndDate,
      statusId: autoStatus.id,
      createdAt: now,
      updatedAt: now,
    );

    await _noteRepo.addNote(note);
    if (hasReminder && reminderTime != null) {
      final now = DateTime.now();
      
      // Hitung selisih hari dari sekarang ke acara
      final startDay = DateTime(now.year, now.month, now.day);
      final eventDay = DateTime(eventDate.year, eventDate.month, eventDate.day);
      int daysDifference = eventDay.difference(startDay).inDays;
      
      // Jika acara masih di masa depan, jadwalkan pengingat setiap hari hingga hari H (maksimal 30 hari)
      if (daysDifference >= 0) {
        int maxDays = daysDifference > 30 ? 30 : daysDifference; // Batasi maksimal 30 alarm per acara
        
        for (int i = 0; i <= maxDays; i++) {
          final scheduleDay = eventDay.subtract(Duration(days: i));
          final scheduledDate = DateTime(
            scheduleDay.year,
            scheduleDay.month,
            scheduleDay.day,
            reminderTime.hour,
            reminderTime.minute,
          );

          if (scheduledDate.isAfter(now)) {
            // ID unik untuk setiap hari pada acara ini
            final notificationId = (note.id.hashCode + i).abs().remainder(100000);
            
            String bodyText;
            if (i == 0) {
              bodyText = 'Acara Anda berlangsung hari ini!';
            } else if (i == 1) {
              bodyText = 'H-1: Besok adalah hari acara Anda!';
            } else {
              bodyText = 'H-$i Hari Lagi menjelang acara Anda.';
            }

            await NotificationService.instance.scheduleAlarm(
              id: notificationId,
              title: 'Pengingat Acara: ${note.title}',
              body: bodyText,
              scheduledDate: scheduledDate,
            );
          }
        }
        
        // Simpan referensi reminder (opsional, bisa digunakan untuk membatalkan nanti)
        final reminderId = _uuid.v4();
        final reminder = ReminderModel(
          id: reminderId,
          noteId: note.id,
          reminderTime: DateTime(eventDate.year, eventDate.month, eventDate.day, reminderTime.hour, reminderTime.minute),
          type: 'alarm',
        );
        await DatabaseService.remindersBox.put(reminderId, reminder);
      }
    }
    
    loadNotes();
  }

  /// Update an existing note.
  Future<void> updateNote(NoteModel note) async {
    // Recalculate status unless manually set to Completed
    final currentStatus = _statusRepo.getStatusById(note.statusId);
    if (currentStatus?.name != 'Completed') {
      final statuses = _statusRepo.getAllStatuses().where((s) => s.name != 'Completed').toList();
      final autoStatus = StatusCalculator.calculateStatus(
        eventDate: note.eventDate,
        currentDate: DateTime.now(),
        statusRules: statuses,
      );
      note = note.copyWith(statusId: autoStatus.id);
    }

    await _noteRepo.updateNote(note.copyWith(updatedAt: DateTime.now()));
    loadNotes();
  }

  /// Delete a note.
  Future<void> deleteNote(String id) async {
    await _noteRepo.deleteNote(id);
    loadNotes();
  }

  /// Archive a note.
  Future<void> archiveNote(String id) async {
    final note = _noteRepo.getNoteById(id);
    if (note != null) {
      await _noteRepo.updateNote(note.copyWith(isArchived: true));
      loadNotes();
    }
  }

  /// Mark note as Completed.
  Future<void> markCompleted(String id) async {
    final note = _noteRepo.getNoteById(id);
    if (note != null) {
      await _noteRepo.updateNote(
        note.copyWith(statusId: 'status_completed', updatedAt: DateTime.now()),
      );
      loadNotes();
    }
  }

  /// Set the active filter.
  void setFilter(String filter) {
    _activeFilter = filter;
    notifyListeners();
  }

  /// Set search query.
  void setSearchQuery(String query) {
    _searchQuery = query;
    notifyListeners();
  }

  /// Get a note by ID.
  NoteModel? getNoteById(String id) => _noteRepo.getNoteById(id);

  /// Get notes for a specific date — supports multi-day events.
  List<NoteModel> getNotesForDate(DateTime date) {
    return _notes.where((note) => note.containsDate(date)).toList();
  }

  /// Get the auto-calculated status for a note.
  StatusModel? getStatusForNote(NoteModel note) {
    final currentStatus = _statusRepo.getStatusById(note.statusId);
    if (currentStatus?.name == 'Completed') return currentStatus;

    final statuses = _statusRepo.getAllStatuses().where((s) => s.name != 'Completed').toList();
    if (statuses.isEmpty) return currentStatus;

    return StatusCalculator.calculateStatus(
      eventDate: note.eventDate,
      currentDate: DateTime.now(),
      statusRules: statuses,
    );
  }

  /// Get all dates that have events (for calendar markers) — supports multi-day.
  Map<DateTime, List<NoteModel>> getEventMap() {
    final map = <DateTime, List<NoteModel>>{};
    for (final note in _notes) {
      if (note.isMultiDay) {
        // Add to every day in the range
        final start = DateTime(note.eventDate.year, note.eventDate.month, note.eventDate.day);
        final end = DateTime(note.eventEndDate!.year, note.eventEndDate!.month, note.eventEndDate!.day);
        var current = start;
        while (!current.isAfter(end)) {
          map.putIfAbsent(current, () => []).add(note);
          current = current.add(const Duration(days: 1));
        }
      } else {
        final key = DateTime(note.eventDate.year, note.eventDate.month, note.eventDate.day);
        map.putIfAbsent(key, () => []).add(note);
      }
    }
    return map;
  }

  // ── Private helpers ────────────────────────────────────────

  StatusModel? _getAutoStatus(NoteModel note) {
    final currentStatus = _statusRepo.getStatusById(note.statusId);
    if (currentStatus?.name == 'Completed') return currentStatus;
    final statuses = _statusRepo.getAllStatuses().where((s) => s.name != 'Completed').toList();
    if (statuses.isEmpty) return currentStatus;
    return StatusCalculator.calculateStatus(
      eventDate: note.eventDate,
      currentDate: DateTime.now(),
      statusRules: statuses,
    );
  }

  List<NoteModel> _getFilteredNotes() {
    var filtered = List<NoteModel>.from(_notes);

    if (_searchQuery.isNotEmpty) {
      final q = _searchQuery.toLowerCase();
      filtered = filtered
          .where((n) =>
              n.title.toLowerCase().contains(q) ||
              n.description.toLowerCase().contains(q))
          .toList();
    }

    if (_activeFilter != 'all') {
      filtered = filtered.where((n) {
        final status = _getAutoStatus(n);
        if (status == null) return false;
        return status.name.toLowerCase() == _activeFilter.toLowerCase();
      }).toList();
    }

    return filtered;
  }
}
