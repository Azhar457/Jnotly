import 'package:hive/hive.dart';

part 'note_model.g.dart';

/// Note entity model for Hive storage.
/// Schema from SDD §3.1.1 — updated with multi-day event support.
@HiveType(typeId: 0)
class NoteModel extends HiveObject {
  @HiveField(0)
  final String id;

  @HiveField(1)
  String title;

  @HiveField(2)
  String description;

  @HiveField(3)
  DateTime eventDate;

  @HiveField(4)
  String statusId;

  @HiveField(5)
  DateTime createdAt;

  @HiveField(6)
  DateTime updatedAt;

  @HiveField(7)
  bool isArchived;

  @HiveField(8)
  DateTime? eventEndDate; // Multi-day event support (nullable)

  NoteModel({
    required this.id,
    required this.title,
    this.description = '',
    required this.eventDate,
    required this.statusId,
    required this.createdAt,
    required this.updatedAt,
    this.isArchived = false,
    this.eventEndDate,
  });

  /// Whether this is a multi-day event.
  bool get isMultiDay => eventEndDate != null && eventEndDate!.isAfter(eventDate);

  /// Duration of the event in days.
  int get eventDurationDays {
    if (!isMultiDay) return 1;
    final start = DateTime(eventDate.year, eventDate.month, eventDate.day);
    final end = DateTime(eventEndDate!.year, eventEndDate!.month, eventEndDate!.day);
    return end.difference(start).inDays + 1;
  }

  /// Check if a given date falls within this event's range.
  bool containsDate(DateTime date) {
    final d = DateTime(date.year, date.month, date.day);
    final start = DateTime(eventDate.year, eventDate.month, eventDate.day);
    if (!isMultiDay) return d == start;
    final end = DateTime(eventEndDate!.year, eventEndDate!.month, eventEndDate!.day);
    return !d.isBefore(start) && !d.isAfter(end);
  }

  NoteModel copyWith({
    String? id,
    String? title,
    String? description,
    DateTime? eventDate,
    String? statusId,
    DateTime? createdAt,
    DateTime? updatedAt,
    bool? isArchived,
    DateTime? eventEndDate,
    bool clearEndDate = false,
  }) {
    return NoteModel(
      id: id ?? this.id,
      title: title ?? this.title,
      description: description ?? this.description,
      eventDate: eventDate ?? this.eventDate,
      statusId: statusId ?? this.statusId,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? DateTime.now(),
      isArchived: isArchived ?? this.isArchived,
      eventEndDate: clearEndDate ? null : (eventEndDate ?? this.eventEndDate),
    );
  }

  /// Serialize to JSON map for export/backup.
  Map<String, dynamic> toJson() => {
        'id': id,
        'title': title,
        'description': description,
        'eventDate': eventDate.toIso8601String(),
        'eventEndDate': eventEndDate?.toIso8601String(),
        'statusId': statusId,
        'createdAt': createdAt.toIso8601String(),
        'updatedAt': updatedAt.toIso8601String(),
        'isArchived': isArchived,
      };

  /// Deserialize from JSON map for restore.
  factory NoteModel.fromJson(Map<String, dynamic> json) => NoteModel(
        id: json['id'] as String,
        title: json['title'] as String,
        description: json['description'] as String? ?? '',
        eventDate: DateTime.parse(json['eventDate'] as String),
        eventEndDate: json['eventEndDate'] != null
            ? DateTime.parse(json['eventEndDate'] as String)
            : null,
        statusId: json['statusId'] as String,
        createdAt: DateTime.parse(json['createdAt'] as String),
        updatedAt: DateTime.parse(json['updatedAt'] as String),
        isArchived: json['isArchived'] as bool? ?? false,
      );
}
