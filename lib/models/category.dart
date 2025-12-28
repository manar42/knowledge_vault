import 'package:hive/hive.dart';
import 'package:equatable/equatable.dart';
import 'package:flutter/material.dart';



@HiveType(typeId: 2)
class Category extends Equatable {
  @HiveField(0)
  final String id;

  @HiveField(1)
  final String name;

  @HiveField(2)
  final int iconCode; // Store IconData.codePoint

  @HiveField(3)
  final int colorValue; // Store Color.value

  const Category({
    required this.id,
    required this.name,
    required this.iconCode,
    required this.colorValue,
  });

  @override
  List<Object?> get props => [id, name, iconCode, colorValue];

  // Helper getters
  IconData get icon => IconData(iconCode, fontFamily: 'MaterialIcons');
  Color get color => Color(colorValue);
}

// Hive Adapter (Manual Implementation to avoid build_runner wait)
class CategoryAdapter extends TypeAdapter<Category> {
  @override
  final int typeId = 2;

  @override
  Category read(BinaryReader reader) {
    return Category(
      id: reader.readString(),
      name: reader.readString(),
      iconCode: reader.readInt(),
      colorValue: reader.readInt(),
    );
  }

  @override
  void write(BinaryWriter writer, Category obj) {
    writer
      ..writeString(obj.id)
      ..writeString(obj.name)
      ..writeInt(obj.iconCode)
      ..writeInt(obj.colorValue);
  }
}
