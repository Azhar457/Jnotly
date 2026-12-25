import 'package:hive/hive.dart';

part 'reminder_model.g.dart';

/// Reminder entity model for Hive storage.
/// Schema from SDD §3.1.3
@HiveType(typeId: 2)
class ReminderModel extends HiveObject {
  @HiveField(0)
  final String id;

  @HiveField(1)
  String noteId;

  @HiveField(2)
  DateTime reminderTime;

  @HiveField(3)
  String type; // 'notification' or 'alarm'

  @HiveField(4)
  bool isEnabled;

  @HiveField(5)
  bool repeatDaily;

  ReminderModel({
    required this.id,
    required this.noteId,
    required this.reminderTime,
    this.type = 'notification',
    this.isEnabled = true,
    this.repeatDaily = false,
  });

  ReminderModel copyWith({
    String? id,
    String? noteId,
    DateTime? reminderTime,
    String? type,
    bool? isEnabled,
    bool? repeatDaily,
  }) {
    return ReminderModel(
      id: id ?? this.id,
      noteId: noteId ?? this.noteId,
      reminderTime: reminderTime ?? this.reminderTime,
      type: type ?? this.type,
      isEnabled: isEnabled ?? this.isEnabled,
      repeatDaily: repeatDaily ?? this.repeatDaily,
    );
  }
}
