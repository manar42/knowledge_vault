import 'package:hive/hive.dart';
import 'package:equatable/equatable.dart';

part 'knowledge.g.dart';

/// أنواع المعرفة المتاحة
enum KnowledgeType {
  idea,
  quote,
  link,
  learn,
}

/// Knowledge Model - يمثل المعرفة المخزنة
@HiveType(typeId: 0)
class Knowledge extends Equatable {
  @HiveField(0)
  final String id;

  @HiveField(1)
  final KnowledgeType type;

  @HiveField(2)
  final String content;

  @HiveField(3)
  final List<String> tags;

  @HiveField(4)
  final List<String> relatedIds;

  @HiveField(5)
  final DateTime createdAt;

  @HiveField(6)
  final DateTime updatedAt;

  @HiveField(7)
  final String? imageUrl;
  
  @HiveField(8)
  final String? categoryId;

  const Knowledge({
    required this.id,
    required this.type,
    required this.content,
    this.tags = const [],
    this.relatedIds = const [],
    required this.createdAt,
    required this.updatedAt,
    this.imageUrl,
    this.categoryId,
  });

  /// نسخ مع تعديلات
  Knowledge copyWith({
    String? id,
    KnowledgeType? type,
    String? content,
    List<String>? tags,
    List<String>? relatedIds,
    DateTime? createdAt,
    DateTime? updatedAt,
    String? imageUrl,
    String? categoryId,
    bool clearCategory = false,
  }) {
    return Knowledge(
      id: id ?? this.id,
      type: type ?? this.type,
      content: content ?? this.content,
      tags: tags ?? this.tags,
      relatedIds: relatedIds ?? this.relatedIds,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      imageUrl: imageUrl ?? this.imageUrl,
      categoryId: clearCategory ? null : (categoryId ?? this.categoryId),
    );
  }

  @override
  List<Object?> get props => [id, type, content, tags, relatedIds, createdAt, updatedAt, imageUrl, categoryId];

  // Convert to JSON
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'type': type.index, 
      'content': content,
      'tags': tags,
      'relatedIds': relatedIds,
      'createdAt': createdAt.toIso8601String(),
      'updatedAt': updatedAt.toIso8601String(),
      'imageUrl': imageUrl,
      'categoryId': categoryId,
    };
  }

  // Create from JSON
  factory Knowledge.fromJson(Map<String, dynamic> json) {
    return Knowledge(
      id: json['id'] as String,
      type: KnowledgeType.values[json['type'] as int],
      content: json['content'] as String,
      tags: List<String>.from(json['tags'] ?? []),
      relatedIds: List<String>.from(json['relatedIds'] ?? []),
      createdAt: DateTime.parse(json['createdAt'] as String),
      updatedAt: DateTime.parse(json['updatedAt'] as String),
      imageUrl: json['imageUrl'] as String?,
      categoryId: json['categoryId'] as String?,
    );
  }
}

/// Hive Adapter للـ KnowledgeType enum
class KnowledgeTypeAdapter extends TypeAdapter<KnowledgeType> {
  @override
  final int typeId = 1;

  @override
  KnowledgeType read(BinaryReader reader) {
    final index = reader.readByte();
    return KnowledgeType.values[index];
  }

  @override
  void write(BinaryWriter writer, KnowledgeType obj) {
    writer.writeByte(obj.index);
  }
}
