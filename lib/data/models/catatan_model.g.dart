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
      noteId: fields[1] as String,
      content: fields[2] as String,
      isDone: fields[3] as bool,
      createdAt: fields[4] as DateTime,
      category: fields[5] as String,
    );
  }

  @override
  void write(BinaryWriter writer, CatatanModel obj) {
    writer
      ..writeByte(6)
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
      ..write(obj.category);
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
