import 'package:hive_flutter/hive_flutter.dart';
import 'package:uuid/uuid.dart';
import 'package:flutter/material.dart' show Colors, Icons;
import 'dart:convert';
import '../models/knowledge.dart';
import '../models/category.dart';

/// خدمة قاعدة البيانات المحلية باستخدام Hive
class DatabaseService {
  static const String _knowledgeBoxName = 'knowledge_box';
  static const String _categoryBoxName = 'category_box';
  
  static Box<Knowledge>? _knowledgeBox;
  static Box<Category>? _categoryBox;
  
  static const _uuid = Uuid();

  /// تهيئة قاعدة البيانات
  static Future<void> init() async {
    await Hive.initFlutter();
    
    // تسجيل الـ Adapters
    if (!Hive.isAdapterRegistered(0)) {
      Hive.registerAdapter(KnowledgeAdapter());
    }
    if (!Hive.isAdapterRegistered(1)) {
      Hive.registerAdapter(KnowledgeTypeAdapter());
    }
    if (!Hive.isAdapterRegistered(2)) {
      Hive.registerAdapter(CategoryAdapter());
    }

    // فتح الـ Box
    _knowledgeBox = await Hive.openBox<Knowledge>(_knowledgeBoxName);
    _categoryBox = await Hive.openBox<Category>(_categoryBoxName);

    // Seed Categories if empty
    if (_categoryBox!.isEmpty) {
      await _seedDefaultCategories();
    }
  }

  static const String defaultGeneralCategoryId = 'default_general';
  static const String defaultWorshipCategoryId = 'default_worship';
  static const String defaultWorkCategoryId = 'default_work';
  static const String defaultLearningCategoryId = 'default_learning';
  static const String defaultIdeasCategoryId = 'default_ideas';

  static Future<void> _seedDefaultCategories() async {
    final defaults = [
      Category(
        id: defaultGeneralCategoryId,
        name: 'General', 
        iconCode: Icons.folder.codePoint, 
        colorValue: Colors.blue.value
      ),
      Category(
        id: defaultWorshipCategoryId,
        name: 'Worship', // العبادة
        iconCode: Icons.mosque.codePoint, 
        colorValue: Colors.teal.value
      ),
      Category(
        id: defaultWorkCategoryId,
        name: 'Work', // العمل
        iconCode: Icons.work.codePoint, 
        colorValue: Colors.orange.value
      ),
      Category(
        id: defaultLearningCategoryId,
        name: 'Learning', // التعلم
        iconCode: Icons.school.codePoint, 
        colorValue: Colors.purple.value
      ),
      Category(
        id: defaultIdeasCategoryId,
        name: 'Ideas', // أفكار
        iconCode: Icons.lightbulb.codePoint, 
        colorValue: Colors.amber.value
      ),
    ];

    for (var cat in defaults) {
      await _categoryBox!.put(cat.id, cat);
    }
  }

  /// الحصول على knowledge Box
  static Box<Knowledge> get knowledgeBox {
    if (_knowledgeBox == null) {
      throw Exception('Database not initialized. Call init() first.');
    }
    return _knowledgeBox!;
  }

  /// الحصول على category Box
  static Box<Category> get categoryBox {
    if (_categoryBox == null) {
      throw Exception('Database not initialized. Call init() first.');
    }
    return _categoryBox!;
  }

  // --- Knowledge Operations ---

  /// إضافة معرفة جديدة
  static Future<Knowledge> addKnowledge({
    required KnowledgeType type,
    required String content,
    List<String>? tags,
    List<String>? relatedIds,
    String? imageUrl,
    String? categoryId,
  }) async {
    final now = DateTime.now();
    final knowledge = Knowledge(
      id: _uuid.v4(),
      type: type,
      content: content,
      tags: tags ?? [],
      relatedIds: relatedIds ?? [],
      createdAt: now,
      updatedAt: now,
      imageUrl: imageUrl,
      categoryId: categoryId,
    );

    await knowledgeBox.put(knowledge.id, knowledge);
    return knowledge;
  }

  /// تحديث معرفة موجودة
  static Future<Knowledge> updateKnowledge(Knowledge knowledge) async {
    final updated = knowledge.copyWith(updatedAt: DateTime.now());
    await knowledgeBox.put(updated.id, updated);
    return updated;
  }

  /// حذف معرفة
  static Future<void> deleteKnowledge(String id) async {
    await knowledgeBox.delete(id);
  }

  /// الحصول على معرفة معينة بالـ ID
  static Knowledge? getKnowledgeById(String id) {
    return knowledgeBox.get(id);
  }

  /// الحصول على جميع المعارف
  static List<Knowledge> getAllKnowledge() {
    return knowledgeBox.values.toList()
      ..sort((a, b) => b.updatedAt.compareTo(a.updatedAt));
  }

  /// الحصول على المعارف حسب النوع
  static List<Knowledge> getKnowledgeByType(KnowledgeType type) {
    return knowledgeBox.values
        .where((k) => k.type == type)
        .toList()
      ..sort((a, b) => b.updatedAt.compareTo(a.updatedAt));
  }

  /// الحصول على المعارف حسب التصنيف
  static List<Knowledge> getKnowledgeByCategory(String categoryId) {
    return knowledgeBox.values
        .where((k) => k.categoryId == categoryId)
        .toList()
      ..sort((a, b) => b.updatedAt.compareTo(a.updatedAt));
  }

  /// البحث في المعارف
  static List<Knowledge> searchKnowledge(String query) {
    if (query.isEmpty) return getAllKnowledge();

    final lowerQuery = query.toLowerCase();
    return knowledgeBox.values.where((k) {
      return k.content.toLowerCase().contains(lowerQuery) ||
          k.tags.any((tag) => tag.toLowerCase().contains(lowerQuery));
    }).toList()
      ..sort((a, b) => b.updatedAt.compareTo(a.updatedAt));
  }

  /// الحصول على جميع الوسوم المستخدمة
  static List<String> getAllTags() {
    final Set<String> tags = {};
    for (var knowledge in knowledgeBox.values) {
      tags.addAll(knowledge.tags);
    }
    return tags.toList()..sort();
  }

  /// تصفية المعارف حسب الوسوم
  static List<Knowledge> filterByTags(List<String> tags) {
    if (tags.isEmpty) return getAllKnowledge();

    return knowledgeBox.values.where((k) {
      return tags.any((tag) => k.tags.contains(tag));
    }).toList()
      ..sort((a, b) => b.updatedAt.compareTo(a.updatedAt));
  }

  /// الحصول على المعارف المرتبطة
  static List<Knowledge> getRelatedKnowledge(String id) {
    final knowledge = getKnowledgeById(id);
    if (knowledge == null) return [];

    return knowledge.relatedIds
        .map((relatedId) => getKnowledgeById(relatedId))
        .whereType<Knowledge>()
        .toList();
  }

  /// مسح جميع البيانات
  static Future<void> clearAll() async {
    await knowledgeBox.clear();
    await categoryBox.clear();
    await _seedDefaultCategories();
  }

  // --- Category Operations ---

  static Future<Category> addCategory({
    required String name,
    required int iconCode,
    required int colorValue,
  }) async {
    final category = Category(
      id: _uuid.v4(),
      name: name,
      iconCode: iconCode,
      colorValue: colorValue,
    );
    await categoryBox.put(category.id, category);
    return category;
  }

  static Future<void> updateCategory(Category category) async {
    await categoryBox.put(category.id, category);
  }

  static Future<void> deleteCategory(String id) async {
    // 1. Find all knowledge with this categoryId
    final affectedKnowledge = knowledgeBox.values.where((k) => k.categoryId == id).toList();
    
    // 2. Update them to have null categoryId
    for (var k in affectedKnowledge) {
      final updated = k.copyWith(clearCategory: true);
      await knowledgeBox.put(updated.id, updated);
    }

    // 3. Delete the category
    await categoryBox.delete(id);
  }

  static List<Category> getAllCategories() {
    return categoryBox.values.toList();
  }

  /// الحصول على التصنيف بواسطة المعرف مع توفير خيار افتراضي ذكي (غير قابل لأن يكون null)
  static Category getCategoryById(String? id) {
    if (id != null && id.isNotEmpty) {
      final cat = categoryBox.get(id);
      if (cat != null) return cat;
      // في حال كان المعرف يشير إلى 'general' أو لم يطابق مفتاح الصندوق ولكن يطابق كائناً فيه
      try {
        return categoryBox.values.firstWhere((c) => c.id == id || (id.contains('general') && c.name == 'General'));
      } catch (_) {}
    }

    // إذا كان المعرف null أو لم يتم العثور عليه (مثلاً معارف قديمة)
    // نعيد تصنيف General الافتراضي
    try {
      return categoryBox.values.firstWhere((c) => c.name == 'General');
    } catch (_) {
      if (categoryBox.values.isNotEmpty) {
        return categoryBox.values.first;
      }
      return Category(
        id: defaultGeneralCategoryId,
        name: 'General',
        iconCode: Icons.folder.codePoint,
        colorValue: Colors.blue.value,
      );
    }
  }


  // --- Import/Export ---

  /// تصدير البيانات كـ JSON String
  static String exportDatabaseToJson() {
    final allData = knowledgeBox.values.map((k) => k.toJson()).toList();
    // TODO: include categories in backup? Ideally yes.
    // For now, let's keep backups focused on Knowledge or update format.
    // We SHOULD include categories.
    // However, the current import/export logic is strictly for Knowledge list.
    // Let's stick to Knowledge for now to avoid breaking existing backups, or update logic.
    // Given the prompt, let's just export Knowledge. Categories will be auto-seeded or user-created.
    // Actually, if user creates a category "Worship", and backs up, and restores on new phone, category is missing!
    // We MUST include categories.
    
    // Updated Export Format
    final exportData = {
      'version': 2,
      'timestamp': DateTime.now().toIso8601String(),
      'knowledge': allData,
      'categories': categoryBox.values.map((c) => {
        'id': c.id,
        'name': c.name,
        'iconCode': c.iconCode,
        'colorValue': c.colorValue,
      }).toList(),
    };
    return _jsonEncoder.convert(exportData);
  }

  /// استيراد البيانات من JSON String
  static Future<void> importDatabaseFromJson(String jsonString) async {
    try {
      final Map<String, dynamic> decoded = _jsonDecoder.convert(jsonString);
      
      // Handle Version 2 (with categories)
      if (decoded.containsKey('categories')) {
          final List<dynamic> catList = decoded['categories'];
          for (var item in catList) {
            final category = Category(
              id: item['id'],
              name: item['name'],
              iconCode: item['iconCode'],
              colorValue: item['colorValue'],
            );
            await categoryBox.put(category.id, category);
          }
      }

      // Handle Knowledge Data
      // Support old format 'data' or new format 'knowledge'
      final List<dynamic> dataList = decoded.containsKey('knowledge') 
          ? decoded['knowledge'] 
          : (decoded.containsKey('data') ? decoded['data'] : []);
      
      for (var item in dataList) {
        final knowledge = Knowledge.fromJson(item);
        await knowledgeBox.put(knowledge.id, knowledge);
      }
    } catch (e) {
      throw Exception('Error importing data: $e');
    }
  }

  static const _jsonEncoder = JsonEncoder.withIndent('  ');
  static const _jsonDecoder = JsonDecoder();
}
