// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'catatan_model.dart';

class CatatanModelAdapter extends TypeAdapter<CatatanModel> {
  @override
  final int typeId = 3;

  @override
  CatatanModel read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{
      for (int i = 0; i < numOfFields; i++) reader.readByte(): reader.read(),
    };
    return CatatanModel(
      id: fields[0] as String,
      noteId: (fields[1] as String?) ?? '',
      content: (fields[2] as String?) ?? '',
      isDone: (fields[3] as bool?) ?? false,
      createdAt: fields[4] as DateTime,
      category: (fields[5] as String?) ?? 'Lainnya',
      linkedNoteId: fields[6] as String?,
      title: (fields[7] as String?) ?? '',
      updatedAt: fields[8] as DateTime?,
      isPinned: (fields[9] as bool?) ?? false,
      pinnedAt: fields[10] as DateTime?,
      isArchived: (fields[11] as bool?) ?? false,
      sortOrder: (fields[12] as int?) ?? 0,
      tags: (fields[13] as List?)?.cast<String>(),
      imagePaths: (fields[14] as List?)?.cast<String>(),
      audioPaths: (fields[15] as List?)?.cast<String>(),
      reminderAt: fields[16] as DateTime?,
      reminderRepeat: (fields[17] as String?) ?? 'none',
      reminderIntervalDays: (fields[18] as int?) ?? 1,
    );
  }

  @override
  void write(BinaryWriter writer, CatatanModel obj) {
    writer
      ..writeByte(19)
      ..writeByte(0)
      ..write(obj.id)
      ..writeByte(1)
      ..write(obj.noteId)
      ..writeByte(2)
      ..write(obj.content)
      ..writeByte(3)
      ..write(obj.isDone)
      ..writeByte(4)
      ..write(obj.createdAt)
      ..writeByte(5)
      ..write(obj.category)
      ..writeByte(6)
      ..write(obj.linkedNoteId)
      ..writeByte(7)
      ..write(obj.title)
      ..writeByte(8)
      ..write(obj.updatedAt)
      ..writeByte(9)
      ..write(obj.isPinned)
      ..writeByte(10)
      ..write(obj.pinnedAt)
      ..writeByte(11)
      ..write(obj.isArchived)
      ..writeByte(12)
      ..write(obj.sortOrder)
      ..writeByte(13)
      ..write(obj.tags)
      ..writeByte(14)
      ..write(obj.imagePaths)
      ..writeByte(15)
      ..write(obj.audioPaths)
      ..writeByte(16)
      ..write(obj.reminderAt)
      ..writeByte(17)
      ..write(obj.reminderRepeat)
      ..writeByte(18)
      ..write(obj.reminderIntervalDays);
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is CatatanModelAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}
