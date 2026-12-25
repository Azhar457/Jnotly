import 'package:hive/hive.dart';

part 'catatan_model.g.dart';

/// Catatan (rich note) model.
/// Supports general notes (noteId='') and optional link to an event.
@HiveType(typeId: 3)
class CatatanModel extends HiveObject {
  @HiveField(0)
  final String id;

  @HiveField(1)
  String noteId; // legacy FK / grouping ('' = general)

  @HiveField(2)
  String content;

  @HiveField(3)
  bool isDone;

  @HiveField(4)
  DateTime createdAt;

  @HiveField(5)
  String category;

  @HiveField(6)
  String? linkedNoteId; // optional FK -> NoteModel (event)

  @HiveField(7)
  String title;

  @HiveField(8)
  DateTime updatedAt;

  @HiveField(9)
  bool isPinned;

  @HiveField(10)
  DateTime? pinnedAt;

  @HiveField(11)
  bool isArchived;

  @HiveField(12)
  int sortOrder;

  @HiveField(13)
  List<String> tags;

  @HiveField(14)
  List<String> imagePaths;

  @HiveField(15)
  List<String> audioPaths;

  @HiveField(16)
  DateTime? reminderAt;

  @HiveField(17)
  String reminderRepeat; // none|daily|weekly|custom

  @HiveField(18)
  int reminderIntervalDays; // for custom

  CatatanModel({
    required this.id,
    required this.noteId,
    required this.content,
    this.isDone = false,
    required this.createdAt,
    this.category = 'Lainnya',
    this.linkedNoteId,
    this.title = '',
    DateTime? updatedAt,
    this.isPinned = false,
    this.pinnedAt,
    this.isArchived = false,
    this.sortOrder = 0,
    List<String>? tags,
    List<String>? imagePaths,
    List<String>? audioPaths,
    this.reminderAt,
    this.reminderRepeat = 'none',
    this.reminderIntervalDays = 1,
  })  : updatedAt = updatedAt ?? createdAt,
        tags = tags ?? <String>[],
        imagePaths = imagePaths ?? <String>[],
        audioPaths = audioPaths ?? <String>[];

  CatatanModel copyWith({
    String? id,
    String? noteId,
    String? content,
    bool? isDone,
    DateTime? createdAt,
    String? category,
    String? linkedNoteId,
    bool clearLinkedNoteId = false,
    String? title,
    DateTime? updatedAt,
    bool? isPinned,
    DateTime? pinnedAt,
    bool clearPinnedAt = false,
    bool? isArchived,
    int? sortOrder,
    List<String>? tags,
    List<String>? imagePaths,
    List<String>? audioPaths,
    DateTime? reminderAt,
    bool clearReminderAt = false,
    String? reminderRepeat,
    int? reminderIntervalDays,
  }) {
    return CatatanModel(
      id: id ?? this.id,
      noteId: noteId ?? this.noteId,
      content: content ?? this.content,
      isDone: isDone ?? this.isDone,
      createdAt: createdAt ?? this.createdAt,
      category: category ?? this.category,
      linkedNoteId: clearLinkedNoteId ? null : (linkedNoteId ?? this.linkedNoteId),
      title: title ?? this.title,
      updatedAt: updatedAt ?? this.updatedAt,
      isPinned: isPinned ?? this.isPinned,
      pinnedAt: clearPinnedAt ? null : (pinnedAt ?? this.pinnedAt),
      isArchived: isArchived ?? this.isArchived,
      sortOrder: sortOrder ?? this.sortOrder,
      tags: tags ?? List<String>.from(this.tags),
      imagePaths: imagePaths ?? List<String>.from(this.imagePaths),
      audioPaths: audioPaths ?? List<String>.from(this.audioPaths),
      reminderAt: clearReminderAt ? null : (reminderAt ?? this.reminderAt),
      reminderRepeat: reminderRepeat ?? this.reminderRepeat,
      reminderIntervalDays: reminderIntervalDays ?? this.reminderIntervalDays,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'noteId': noteId,
        'content': content,
        'isDone': isDone,
        'createdAt': createdAt.toIso8601String(),
        'category': category,
        'linkedNoteId': linkedNoteId,
        'title': title,
        'updatedAt': updatedAt.toIso8601String(),
        'isPinned': isPinned,
        'pinnedAt': pinnedAt?.toIso8601String(),
        'isArchived': isArchived,
        'sortOrder': sortOrder,
        'tags': tags,
        'imagePaths': imagePaths,
        'audioPaths': audioPaths,
        'reminderAt': reminderAt?.toIso8601String(),
        'reminderRepeat': reminderRepeat,
        'reminderIntervalDays': reminderIntervalDays,
      };

  factory CatatanModel.fromJson(Map<String, dynamic> json) {
    return CatatanModel(
      id: json['id'],
      noteId: json['noteId'] ?? '',
      content: json['content'] ?? '',
      isDone: json['isDone'] ?? false,
      createdAt: DateTime.parse(json['createdAt']),
      category: json['category'] ?? 'Lainnya',
      linkedNoteId: json['linkedNoteId'],
      title: json['title'] ?? '',
      updatedAt: json['updatedAt'] != null ? DateTime.parse(json['updatedAt']) : DateTime.parse(json['createdAt']),
      isPinned: json['isPinned'] ?? false,
      pinnedAt: json['pinnedAt'] != null ? DateTime.parse(json['pinnedAt']) : null,
      isArchived: json['isArchived'] ?? false,
      sortOrder: json['sortOrder'] ?? 0,
      tags: (json['tags'] as List?)?.map((e) => e.toString()).toList() ?? <String>[],
      imagePaths: (json['imagePaths'] as List?)?.map((e) => e.toString()).toList() ?? <String>[],
      audioPaths: (json['audioPaths'] as List?)?.map((e) => e.toString()).toList() ?? <String>[],
      reminderAt: json['reminderAt'] != null ? DateTime.parse(json['reminderAt']) : null,
      reminderRepeat: json['reminderRepeat'] ?? 'none',
      reminderIntervalDays: json['reminderIntervalDays'] ?? 1,
    );
  }
}
