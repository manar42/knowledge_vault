import 'package:flutter/material.dart' hide Category;
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:equatable/equatable.dart';
import 'package:flutter/foundation.dart' hide Category; // for kIsWeb
import 'package:image_picker/image_picker.dart';
import 'package:path_provider/path_provider.dart';
import 'package:path/path.dart' as p;
import 'package:universal_io/io.dart';
import 'dart:convert';
import '../models/knowledge.dart';
import '../models/category.dart';
import '../services/database_service.dart';

/// Knowledge Form State
abstract class KnowledgeFormState extends Equatable {
  @override
  List<Object?> get props => [];
}

class KnowledgeFormInitial extends KnowledgeFormState {}

class KnowledgeFormLoading extends KnowledgeFormState {}

class KnowledgeFormEditing extends KnowledgeFormState {
  final Knowledge? knowledge;
  final KnowledgeType? selectedType;
  final String? selectedCategoryId;
  final List<Category> allCategories;
  final String content;
  final List<String> tags;
  final List<Knowledge> availableRelated;
  final List<String> selectedRelatedIds;
  final List<String> allTags;
  final String? imageUrl;

  KnowledgeFormEditing({
    this.knowledge,
    this.selectedType,
    this.selectedCategoryId,
    this.allCategories = const [],
    this.content = '',
    this.tags = const [],
    this.availableRelated = const [],
    this.selectedRelatedIds = const [],
    this.allTags = const [],
    this.imageUrl,
  });

  @override
  List<Object?> get props => [
        knowledge,
        selectedType,
        selectedCategoryId,
        allCategories,
        content,
        tags,
        availableRelated,
        selectedRelatedIds,
        allTags,
        imageUrl,
      ];

  KnowledgeFormEditing copyWith({
    Knowledge? knowledge,
    KnowledgeType? selectedType,
    bool clearType = false,
    String? selectedCategoryId,
    List<Category>? allCategories,
    String? content,
    List<String>? tags,
    List<Knowledge>? availableRelated,
    List<String>? selectedRelatedIds,
    List<String>? allTags,
    String? imageUrl,
    bool clearImage = false,
  }) {
    return KnowledgeFormEditing(
      knowledge: knowledge ?? this.knowledge,
      selectedType: clearType ? null : (selectedType ?? this.selectedType),
      selectedCategoryId: selectedCategoryId ?? this.selectedCategoryId,
      allCategories: allCategories ?? this.allCategories,
      content: content ?? this.content,
      tags: tags ?? this.tags,
      availableRelated: availableRelated ?? this.availableRelated,
      selectedRelatedIds: selectedRelatedIds ?? this.selectedRelatedIds,
      allTags: allTags ?? this.allTags,
      imageUrl: clearImage ? null : (imageUrl ?? this.imageUrl),
    );
  }
}

class KnowledgeFormSuccess extends KnowledgeFormState {
  final String message;

  KnowledgeFormSuccess(this.message);

  @override
  List<Object?> get props => [message];
}

class KnowledgeFormError extends KnowledgeFormState {
  final String message;

  KnowledgeFormError(this.message);

  @override
  List<Object?> get props => [message];
}

/// Knowledge Form ViewModel
class KnowledgeFormViewModel extends Cubit<KnowledgeFormState> {
  final ImagePicker _picker = ImagePicker();

  KnowledgeFormViewModel() : super(KnowledgeFormInitial());

  /// تهيئة النموذج للإضافة
  void initForAdd() {
    final allKnowledge = DatabaseService.getAllKnowledge();
    final allTags = DatabaseService.getAllTags();
    final allCategories = DatabaseService.getAllCategories();
    
    // Default to 'General' category if available, otherwise first one
    String? defaultCatId;
    try {
        final general = allCategories.firstWhere((c) => c.name == 'General');
        defaultCatId = general.id;
    } catch (_) {
        if (allCategories.isNotEmpty) defaultCatId = allCategories.first.id;
    }

    emit(KnowledgeFormEditing(
      availableRelated: allKnowledge,
      allTags: allTags,
      allCategories: allCategories,
      selectedCategoryId: defaultCatId,
    ));
  }

  /// تهيئة النموذج للتعديل
  void initForEdit(Knowledge knowledge) {
    final allKnowledge = DatabaseService.getAllKnowledge()
        .where((k) => k.id != knowledge.id)
        .toList();
    final allTags = DatabaseService.getAllTags();
    final allCategories = DatabaseService.getAllCategories();

    emit(KnowledgeFormEditing(
      knowledge: knowledge,
      selectedType: knowledge.type,
      selectedCategoryId: knowledge.categoryId,
      allCategories: allCategories,
      content: knowledge.content,
      tags: knowledge.tags,
      selectedRelatedIds: knowledge.relatedIds,
      availableRelated: allKnowledge,
      allTags: allTags,
      imageUrl: knowledge.imageUrl,
    ));
  }

  /// إضافة تصنيف جديد وتحديده مباشرة
  Future<void> addAndSelectCategory(String name, IconData icon, Color color) async {
    final currentState = state;
    if (currentState is! KnowledgeFormEditing) return;

    try {
      final newCategory = await DatabaseService.addCategory(
        name: name,
        iconCode: icon.codePoint,
        colorValue: color.value,
      );
      final updatedCategories = DatabaseService.getAllCategories();
      emit(currentState.copyWith(
        allCategories: updatedCategories,
        selectedCategoryId: newCategory.id,
      ));
    } catch (e) {
      debugPrint('Error adding category from form: $e');
    }
  }

  /// تحديد نوع المعرفة
  void selectType(KnowledgeType type) {
    final currentState = state;
    if (currentState is! KnowledgeFormEditing) return;

    emit(currentState.copyWith(selectedType: type));
  }

  /// تحديد التصنيف
  void selectCategory(String categoryId) {
    final currentState = state;
    if (currentState is! KnowledgeFormEditing) return;

    emit(currentState.copyWith(selectedCategoryId: categoryId));
  }

  /// تحديث المحتوى
  void updateContent(String content) {
    final currentState = state;
    if (currentState is! KnowledgeFormEditing) return;

    emit(currentState.copyWith(content: content));
  }

  /// تحديث الوسوم
  void updateTags(String tagsString) {
    final currentState = state;
    if (currentState is! KnowledgeFormEditing) return;

    final tags = tagsString
        .split(',')
        .map((tag) => tag.trim())
        .where((tag) => tag.isNotEmpty)
        .toList();

    emit(currentState.copyWith(tags: tags));
  }

  /// إضافة/إزالة معرفة مرتبطة
  void toggleRelatedKnowledge(String id) {
    final currentState = state;
    if (currentState is! KnowledgeFormEditing) return;

    final selectedIds = List<String>.from(currentState.selectedRelatedIds);
    
    if (selectedIds.contains(id)) {
      selectedIds.remove(id);
    } else {
      selectedIds.add(id);
    }

    emit(currentState.copyWith(selectedRelatedIds: selectedIds));
  }

  /// اختيار صورة
  Future<void> pickImage(ImageSource source) async {
    final currentState = state;
    if (currentState is! KnowledgeFormEditing) return;

    try {
      final XFile? image = await _picker.pickImage(source: source);
      if (image == null) return;

      String finalImagePath;

      if (kIsWeb) {
        // Web: تحويل إلى Base64 لتخزينها
        final bytes = await image.readAsBytes();
        final base64Image = base64Encode(bytes);
        finalImagePath = 'data:image/${p.extension(image.name).replaceAll('.', '')};base64,$base64Image';
      } else {
        // Mobile/Desktop: نسخ الملف لمجلد التطبيق
        final appDir = await getApplicationDocumentsDirectory();
        final fileName = '${DateTime.now().millisecondsSinceEpoch}${p.extension(image.path)}';
        final savedImage = await File(image.path).copy('${appDir.path}/$fileName');
        finalImagePath = savedImage.path;
      }

      emit(currentState.copyWith(imageUrl: finalImagePath));
    } catch (e) {
      // ignore: avoid_print
      debugPrint('Error picking image: $e');
    }
  }

  /// إزالة الصورة
  void removeImage() {
    final currentState = state;
    if (currentState is! KnowledgeFormEditing) return;
    emit(currentState.copyWith(clearImage: true));
  }

  /// حفظ المعرفة
  Future<void> saveKnowledge() async {
    final currentState = state;
    if (currentState is! KnowledgeFormEditing) return;

    // Use Note (Idea) as default if no type selected
    final finalType = currentState.selectedType ?? KnowledgeType.idea;

    if (currentState.content.trim().isEmpty) {
      emit(KnowledgeFormError('Content is required'));
      emit(currentState);
      return;
    }

    try {
      emit(KnowledgeFormLoading());

      if (currentState.knowledge == null) {
        // إضافة معرفة جديدة
        await DatabaseService.addKnowledge(
          type: finalType,
          content: currentState.content.trim(),
          tags: currentState.tags,
          relatedIds: currentState.selectedRelatedIds,
          imageUrl: currentState.imageUrl,
          categoryId: currentState.selectedCategoryId, // Add CategoryID
        );
        emit(KnowledgeFormSuccess('Knowledge added successfully'));
      } else {
        // تحديث معرفة موجودة
        final updated = currentState.knowledge!.copyWith(
          type: finalType,
          content: currentState.content.trim(),
          tags: currentState.tags,
          relatedIds: currentState.selectedRelatedIds,
          imageUrl: currentState.imageUrl,
          categoryId: currentState.selectedCategoryId, // Update CategoryID
        );
        await DatabaseService.updateKnowledge(updated);
        emit(KnowledgeFormSuccess('Knowledge updated successfully'));
      }
    } catch (e) {
      emit(KnowledgeFormError('Error saving knowledge: $e'));
      emit(currentState);
    }
  }

  /// إلغاء التعديل
  void cancel() {
    emit(KnowledgeFormInitial());
  }
}
