// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'knowledge.dart';

// **************************************************************************
// TypeAdapterGenerator
// **************************************************************************

class KnowledgeAdapter extends TypeAdapter<Knowledge> {
  @override
  final int typeId = 0;

  @override
  Knowledge read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{
      for (int i = 0; i < numOfFields; i++) reader.readByte(): reader.read(),
    };
    return Knowledge(
      id: fields[0] as String,
      type: fields[1] as KnowledgeType,
      content: fields[2] as String,
      tags: (fields[3] as List?)?.cast<String>() ?? const [],
      relatedIds: (fields[4] as List?)?.cast<String>() ?? const [],
      createdAt: fields[5] as DateTime,
      updatedAt: fields[6] as DateTime,
      imageUrl: fields[7] as String?,
      categoryId: fields[8] as String?,
    );
  }

  @override
  void write(BinaryWriter writer, Knowledge obj) {
    writer
      ..writeByte(9)
      ..writeByte(0)
      ..write(obj.id)
      ..writeByte(1)
      ..write(obj.type)
      ..writeByte(2)
      ..write(obj.content)
      ..writeByte(3)
      ..write(obj.tags)
      ..writeByte(4)
      ..write(obj.relatedIds)
      ..writeByte(5)
      ..write(obj.createdAt)
      ..writeByte(6)
      ..write(obj.updatedAt)
      ..writeByte(7)
      ..write(obj.imageUrl)
      ..writeByte(8)
      ..write(obj.categoryId);
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is KnowledgeAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}
