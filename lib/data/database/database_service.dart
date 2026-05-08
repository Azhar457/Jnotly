import 'package:hive_flutter/hive_flutter.dart';
import '../models/note_model.dart';
import '../models/status_model.dart';
import '../models/reminder_model.dart';
import '../models/catatan_model.dart';
import '../../core/constants/app_constants.dart';

/// Manages all Hive boxes and provides initial seed data.
class DatabaseService {
  static late Box<NoteModel> _notesBox;
  static late Box<StatusModel> _statusBox;
  static late Box<ReminderModel> _remindersBox;
  static late Box<CatatanModel> _catatanBox;

  static Box<NoteModel> get notesBox => _notesBox;
  static Box<StatusModel> get statusBox => _statusBox;
  static Box<ReminderModel> get remindersBox => _remindersBox;
  static Box<CatatanModel> get catatanBox => _catatanBox;

  /// Initialize Hive and open all boxes.
  static Future<void> initialize() async {
    await Hive.initFlutter();

    // Register adapters
    Hive.registerAdapter(NoteModelAdapter());
    Hive.registerAdapter(StatusModelAdapter());
    Hive.registerAdapter(ReminderModelAdapter());
    Hive.registerAdapter(CatatanModelAdapter());

    // Open boxes
    _notesBox = await Hive.openBox<NoteModel>(AppConstants.notesBox);
    _statusBox = await Hive.openBox<StatusModel>(AppConstants.statusBox);
    _remindersBox = await Hive.openBox<ReminderModel>(AppConstants.remindersBox);
    _catatanBox = await Hive.openBox<CatatanModel>(AppConstants.catatanBox);

    // Seed default statuses if first launch
    if (_statusBox.isEmpty) {
      await _seedDefaultStatuses();
    }
  }

  /// Seed the default status rules from PRD §3.1.2
  static Future<void> _seedDefaultStatuses() async {
    final defaultStatuses = [
      StatusModel(
        id: 'status_planned',
        name: AppConstants.statusPlanned,
        color: AppConstants.colorPlanned,
        triggerDays: AppConstants.triggerPlanned,
        isDefault: true,
        priority: 0,
      ),
      StatusModel(
        id: 'status_on_track',
        name: AppConstants.statusOnTrack,
        color: AppConstants.colorOnTrack,
        triggerDays: AppConstants.triggerOnTrack,
        isDefault: true,
        priority: 1,
      ),
      StatusModel(
        id: 'status_urgent',
        name: AppConstants.statusUrgent,
        color: AppConstants.colorUrgent,
        triggerDays: AppConstants.triggerUrgent,
        isDefault: true,
        priority: 2,
      ),
      StatusModel(
        id: 'status_critical',
        name: AppConstants.statusCritical,
        color: AppConstants.colorCritical,
        triggerDays: AppConstants.triggerCritical,
        isDefault: true,
        priority: 3,
      ),
      StatusModel(
        id: 'status_completed',
        name: AppConstants.statusCompleted,
        color: AppConstants.colorCompleted,
        triggerDays: -1, // Manual trigger only
        isDefault: true,
        priority: 4,
      ),
    ];

    for (final status in defaultStatuses) {
      await _statusBox.put(status.id, status);
    }
  }

  /// Export all data to JSON map for backup.
  static Map<String, dynamic> exportAllData() {
    return {
      'version': AppConstants.appVersion,
      'exportedAt': DateTime.now().toIso8601String(),
      'notes': _notesBox.values.map((n) => n.toJson()).toList(),
      'statuses': _statusBox.values.map((s) => s.toJson()).toList(),
      'catatan': _catatanBox.values.map((c) => c.toJson()).toList(),
    };
  }

  /// Import data from JSON map (restore).
  static Future<void> importAllData(Map<String, dynamic> data) async {
    // Clear existing data
    await _notesBox.clear();
    await _statusBox.clear();
    await _catatanBox.clear();

    // Import statuses
    if (data['statuses'] != null) {
      for (final s in data['statuses'] as List) {
        final status = StatusModel.fromJson(s as Map<String, dynamic>);
        await _statusBox.put(status.id, status);
      }
    }

    // Seed defaults if no statuses imported
    if (_statusBox.isEmpty) {
      await _seedDefaultStatuses();
    }

    // Import notes
    if (data['notes'] != null) {
      for (final n in data['notes'] as List) {
        final note = NoteModel.fromJson(n as Map<String, dynamic>);
        await _notesBox.put(note.id, note);
      }
    }

    // Import catatan
    if (data['catatan'] != null) {
      for (final c in data['catatan'] as List) {
        final catatan = CatatanModel.fromJson(c as Map<String, dynamic>);
        await _catatanBox.put(catatan.id, catatan);
      }
    }
  }

  /// Export data as CSV string (events only).
  static String exportNotesToCsv() {
    final buffer = StringBuffer();
    buffer.writeln('ID,Judul,Deskripsi,Tanggal Mulai,Tanggal Selesai,Status ID,Dibuat,Diperbarui,Diarsipkan');
    for (final note in _notesBox.values) {
      final desc = note.description.replaceAll(',', ';').replaceAll('\n', ' ');
      buffer.writeln(
        '${note.id},"${note.title}","$desc",${note.eventDate.toIso8601String()},${note.eventEndDate?.toIso8601String() ?? ''},${note.statusId},${note.createdAt.toIso8601String()},${note.updatedAt.toIso8601String()},${note.isArchived}',
      );
    }
    return buffer.toString();
  }

  /// Clear all data (for debug/reset).
  static Future<void> clearAll() async {
    await _notesBox.clear();
    await _statusBox.clear();
    await _remindersBox.clear();
    await _catatanBox.clear();
    await _seedDefaultStatuses();
  }
}
