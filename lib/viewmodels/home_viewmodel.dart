import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:equatable/equatable.dart';
import '../models/knowledge.dart';
import '../models/category.dart';
import '../services/database_service.dart';

/// Home ViewModel State
abstract class HomeState extends Equatable {
  @override
  List<Object?> get props => [];
}

class HomeInitial extends HomeState {}

class HomeLoading extends HomeState {}

class HomeLoaded extends HomeState {
  final List<Knowledge> allKnowledge;
  final List<Knowledge> filteredKnowledge;
  final List<Category> categories;
  final List<String> availableTags;
  final String searchQuery;
  final String? selectedCategoryId;
  final KnowledgeType? selectedType;
  final List<String> selectedTags;

  HomeLoaded({
    required this.allKnowledge,
    required this.filteredKnowledge,
    required this.categories,
    required this.availableTags,
    this.searchQuery = '',
    this.selectedCategoryId,
    this.selectedType,
    this.selectedTags = const [],
  });

  @override
  List<Object?> get props => [
        allKnowledge,
        filteredKnowledge,
        categories,
        availableTags,
        searchQuery,
        selectedCategoryId,
        selectedType,
        selectedTags,
      ];

  HomeLoaded copyWith({
    List<Knowledge>? allKnowledge,
    List<Knowledge>? filteredKnowledge,
    List<Category>? categories,
    List<String>? availableTags,
    String? searchQuery,
    String? selectedCategoryId,
    bool clearCategory = false,
    KnowledgeType? selectedType,
    bool clearType = false,
    List<String>? selectedTags,
  }) {
    return HomeLoaded(
      allKnowledge: allKnowledge ?? this.allKnowledge,
      filteredKnowledge: filteredKnowledge ?? this.filteredKnowledge,
      categories: categories ?? this.categories,
      availableTags: availableTags ?? this.availableTags,
      searchQuery: searchQuery ?? this.searchQuery,
      selectedCategoryId: clearCategory ? null : (selectedCategoryId ?? this.selectedCategoryId),
      selectedType: clearType ? null : (selectedType ?? this.selectedType),
      selectedTags: selectedTags ?? this.selectedTags,
    );
  }
}

class HomeError extends HomeState {
  final String message;

  HomeError(this.message);

  @override
  List<Object?> get props => [message];
}

/// Home ViewModel (Cubit)
class HomeViewModel extends Cubit<HomeState> {
  HomeViewModel() : super(HomeInitial());

  /// تحميل جميع البيانات
  Future<void> loadData() async {
    try {
      emit(HomeLoading());
      
      final allKnowledge = DatabaseService.getAllKnowledge();
      final categories = DatabaseService.getAllCategories();
      final availableTags = DatabaseService.getAllTags();

      emit(HomeLoaded(
        allKnowledge: allKnowledge,
        filteredKnowledge: allKnowledge,
        categories: categories,
        availableTags: availableTags,
      ));
    } catch (e) {
      emit(HomeError('Error loading data: $e'));
    }
  }

  /// البحث
  void searchKnowledge(String query) {
    _applyFilters(searchQuery: query);
  }

  /// فلترة حسب التصنيف
  void filterByCategory(String? categoryId) {
    _applyFilters(selectedCategoryId: categoryId, clearCategory: categoryId == null);
  }

  /// فلترة حسب النوع
  void filterByType(KnowledgeType? type) {
    _applyFilters(selectedType: type, clearType: type == null);
  }

  /// فلترة حسب الوسوم
  void filterByTags(List<String> tags) {
    _applyFilters(selectedTags: tags);
  }

  /// تطبيق جميع الفلاتر
  void _applyFilters({
    String? searchQuery,
    String? selectedCategoryId,
    bool clearCategory = false,
    KnowledgeType? selectedType,
    bool clearType = false,
    List<String>? selectedTags,
  }) {
    final currentState = state;
    if (currentState is! HomeLoaded) return;

    final query = searchQuery ?? currentState.searchQuery;
    final categoryId = clearCategory ? null : (selectedCategoryId ?? currentState.selectedCategoryId);
    final type = clearType ? null : (selectedType ?? currentState.selectedType);
    final tags = selectedTags ?? currentState.selectedTags;

    List<Knowledge> filtered = currentState.allKnowledge.where((knowledge) {
      // 1. Search Query
      bool matchesSearch = query.isEmpty ||
          knowledge.content.toLowerCase().contains(query.toLowerCase()) ||
          knowledge.tags.any((tag) => tag.toLowerCase().contains(query.toLowerCase()));

      // 2. Category
      bool matchesCategory;
      if (categoryId == null) {
        matchesCategory = true;
      } else {
        final itemCategory = DatabaseService.getCategoryById(knowledge.categoryId);
        matchesCategory = itemCategory.id == categoryId;
      }

      // 3. Type
      bool matchesType = type == null || knowledge.type == type;

      // 4. Tags
      bool matchesTags = tags.isEmpty || tags.any((tag) => knowledge.tags.contains(tag));

      return matchesSearch && matchesCategory && matchesType && matchesTags;
    }).toList();

    emit(currentState.copyWith(
      searchQuery: query,
      selectedCategoryId: categoryId,
      clearCategory: clearCategory,
      selectedType: type,
      clearType: clearType,
      selectedTags: tags,
      filteredKnowledge: filtered,
    ));
  }

  /// مسح جميع الفلاتر
  void clearFilters() {
    final currentState = state;
    if (currentState is! HomeLoaded) return;

    emit(currentState.copyWith(
      searchQuery: '',
      selectedCategoryId: null,
      clearCategory: true,
      selectedType: null,
      clearType: true,
      selectedTags: [],
      filteredKnowledge: currentState.allKnowledge,
    ));
  }

  /// إضافة تصنيف جديد
  Future<void> addCategory(String name, IconData icon, Color color) async {
    try {
      await DatabaseService.addCategory(
        name: name,
        iconCode: icon.codePoint,
        colorValue: color.value,
      );
      await loadData(); // Reload to update categories list
    } catch (e) {
      emit(HomeError('Error adding category: $e'));
    }
  }

  /// حذف تصنيف
  Future<void> deleteCategory(String id) async {
    try {
      await DatabaseService.deleteCategory(id);
      
      // If the deleted category was selected, clear the filter
      final currentState = state;
      if (currentState is HomeLoaded && currentState.selectedCategoryId == id) {
          emit(currentState.copyWith(selectedCategoryId: null, clearCategory: true));
      }
      
      await loadData(); // Reload to update categories list
    } catch (e) {
      emit(HomeError('Error deleting category: $e'));
    }
  }

  /// حذف معرفة
  Future<void> deleteKnowledge(String id) async {
    try {
      await DatabaseService.deleteKnowledge(id);
      await loadData();
    } catch (e) {
      emit(HomeError('Error deleting knowledge: $e'));
    }
  }
}
