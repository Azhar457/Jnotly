import 'package:hive/hive.dart';

part 'status_model.g.dart';

/// Status entity model for Hive storage.
/// Schema from SDD §3.1.2
@HiveType(typeId: 1)
class StatusModel extends HiveObject {
  @HiveField(0)
  final String id;

  @HiveField(1)
  String name;

  @HiveField(2)
  String color; // HEX string e.g. "#3B82F6"

  @HiveField(3)
  int triggerDays;

  @HiveField(4)
  bool isDefault;

  @HiveField(5)
  int priority;

  StatusModel({
    required this.id,
    required this.name,
    required this.color,
    required this.triggerDays,
    this.isDefault = false,
    this.priority = 0,
  });

  StatusModel copyWith({
    String? id,
    String? name,
    String? color,
    int? triggerDays,
    bool? isDefault,
    int? priority,
  }) {
    return StatusModel(
      id: id ?? this.id,
      name: name ?? this.name,
      color: color ?? this.color,
      triggerDays: triggerDays ?? this.triggerDays,
      isDefault: isDefault ?? this.isDefault,
      priority: priority ?? this.priority,
    );
  }

  /// Parse HEX color string to Flutter Color int value.
  int get colorValue {
    final hex = color.replaceAll('#', '');
    return int.parse('FF$hex', radix: 16);
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'color': color,
        'triggerDays': triggerDays,
        'isDefault': isDefault,
        'priority': priority,
      };

  factory StatusModel.fromJson(Map<String, dynamic> json) => StatusModel(
        id: json['id'] as String,
        name: json['name'] as String,
        color: json['color'] as String,
        triggerDays: json['triggerDays'] as int,
        isDefault: json['isDefault'] as bool? ?? false,
        priority: json['priority'] as int? ?? 0,
      );
}
