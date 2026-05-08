import 'package:hive/hive.dart';

part 'catatan_model.g.dart';

/// Catatan (sub-note) entity linked to an event (NoteModel).
/// Each event can have multiple catatan items for tracking needs.
@HiveType(typeId: 3)
class CatatanModel extends HiveObject {
  @HiveField(0)
  final String id;

  @HiveField(1)
  String noteId; // FK → NoteModel (event)

  @HiveField(2)
  String content;

  @HiveField(3)
  bool isDone;

  @HiveField(4)
  DateTime createdAt;

  @HiveField(5)
  String category; // e.g. "Logistik", "Dekorasi", "Catering"

  CatatanModel({
    required this.id,
    required this.noteId,
    required this.content,
    this.isDone = false,
    required this.createdAt,
    this.category = 'Lainnya',
  });

  CatatanModel copyWith({
    String? id,
    String? noteId,
    String? content,
    bool? isDone,
    DateTime? createdAt,
    String? category,
  }) {
    return CatatanModel(
      id: id ?? this.id,
      noteId: noteId ?? this.noteId,
      content: content ?? this.content,
      isDone: isDone ?? this.isDone,
      createdAt: createdAt ?? this.createdAt,
      category: category ?? this.category,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'noteId': noteId,
        'content': content,
        'isDone': isDone,
        'createdAt': createdAt.toIso8601String(),
        'category': category,
      };

  factory CatatanModel.fromJson(Map<String, dynamic> json) => CatatanModel(
        id: json['id'] as String,
        noteId: json['noteId'] as String,
        content: json['content'] as String,
        isDone: json['isDone'] as bool? ?? false,
        createdAt: DateTime.parse(json['createdAt'] as String),
        category: json['category'] as String? ?? 'Lainnya',
      );
}
