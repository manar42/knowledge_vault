import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../viewmodels/home_viewmodel.dart';
import '../../viewmodels/settings_viewmodel.dart';
import '../../models/knowledge.dart';
import '../../models/category.dart';
import '../../services/database_service.dart';
import '../../utils/app_localizations.dart';
import '../../utils/helpers.dart';
import '../widgets/app_drawer.dart';
import '../widgets/knowledge_type_card.dart';
import '../widgets/knowledge_card.dart';
import 'knowledge_form_screen.dart';
import 'knowledge_details_screen.dart';

/// الشاشة الرئيسية
class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final TextEditingController _searchController = TextEditingController();

  @override
  void initState() {
    super.initState();
    // تحميل المعارف عند بدء الشاشة
    context.read<HomeViewModel>().loadData();
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<SettingsViewModel, SettingsState>(
      builder: (context, settingsState) {
        final localizations = AppLocalizations.of(settingsState.languageCode);
        final isRTL = settingsState.languageCode == 'ar';

        return Directionality(
          textDirection: isRTL ? TextDirection.rtl : TextDirection.ltr,
          child: Scaffold(
            appBar: AppBar(
              title: Text(localizations.appName),
              actions: [
                // زر البحث
                IconButton(
                  icon: const Icon(Icons.search),
                  onPressed: () {
                    _showSearchSheet(context, localizations, settingsState.languageCode);
                  },
                ),
              ],
            ),
            drawer: const AppDrawer(),
            body: BlocBuilder<HomeViewModel, HomeState>(
              builder: (context, state) {
                if (state is HomeLoading) {
                  return const Center(child: CircularProgressIndicator());
                }

                if (state is HomeError) {
                  return Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const Icon(Icons.error_outline, size: 64, color: Colors.red),
                        const SizedBox(height: 16),
                        Text(state.message),
                      ],
                    ),
                  );
                }

                if (state is HomeLoaded) {
                  return RefreshIndicator(
                    onRefresh: () async {
                      await context.read<HomeViewModel>().loadData();
                    },
                    child: _buildHomeContent(context, state, localizations, settingsState.languageCode),
                  );
                }

                return const SizedBox();
              },
            ),
            floatingActionButton: FloatingActionButton.extended(
              onPressed: () {
                _navigateToAddKnowledge(context);
              },
              icon: const Icon(Icons.add),
              label: Text(localizations.add),
            ),
          ),
        );
      },
    );
  }

  Widget _buildHomeContent(
    BuildContext context,
    HomeLoaded state,
    AppLocalizations localizations,
    String languageCode,
  ) {
    return CustomScrollView(
      physics: const AlwaysScrollableScrollPhysics(),
      slivers: [
        // التصنيفات (Categories)
        SliverPadding(
          padding: const EdgeInsets.all(16),
          sliver: SliverToBoxAdapter(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      localizations.categories ?? 'Categories', // fallback if key missing
                      style: Theme.of(context).textTheme.titleLarge,
                    ),
                    IconButton(
                        onPressed: () => _showAddCategoryDialog(context, localizations),
                        icon: const Icon(Icons.add_circle_outline)
                    )
                  ],
                ),
                const SizedBox(height: 16),
                SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: Row(
                    children: [
                      // زر "الكل"
                       _buildCategoryChip(
                          context, 
                          label: localizations.all, 
                          count: state.allKnowledge.length,
                          isSelected: state.selectedCategoryId == null,
                          onTap: () => context.read<HomeViewModel>().filterByCategory(null),
                        ),
                      const SizedBox(width: 8),
                      // باقي التصنيفات
                      ...state.categories.map((category) {
                        final count = _getCategoryCount(category, state.allKnowledge);
                        return Padding(
                            padding: const EdgeInsetsDirectional.only(end: 8),
                            child: _buildCategoryChip(
                            context,
                            label: CategoryHelper.getLocalizedName(category.name, localizations),
                            icon: category.icon,
                            color: category.color,
                            count: count,
                            isSelected: state.selectedCategoryId == category.id,
                            onTap: () {
                              context.read<HomeViewModel>().filterByCategory(category.id);
                            },
                            onLongPress: category.name == 'General' ? null : () {
                                _showDeleteCategoryDialog(context, category.id, localizations);
                            },
                          )
                        );
                      }),
                    ],
                  ),
                )
              ],
            ),
          ),
        ),

        // قائمة المعارف
        SliverPadding(
          padding: const EdgeInsets.all(16),
          sliver: SliverToBoxAdapter(
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: Text(
                    _buildListTitle(state, localizations, languageCode),
                    style: Theme.of(context).textTheme.titleLarge,
                  ),
                ),
                if (state.selectedCategoryId != null || state.selectedType != null || state.searchQuery.isNotEmpty)
                  TextButton.icon(
                    onPressed: () {
                      context.read<HomeViewModel>().clearFilters();
                    },
                    icon: const Icon(Icons.clear),
                    label: Text(localizations.cancel),
                  ),
              ],
            ),
          ),
        ),

        // المحتوى
        if (state.filteredKnowledge.isEmpty)
          SliverFillRemaining(
            child: Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    Icons.inbox_outlined,
                    size: 80,
                    color: Theme.of(context).colorScheme.outline,
                  ),
                  const SizedBox(height: 16),
                  Text(
                    localizations.noKnowledge,
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                  const SizedBox(height: 8),
                  Text(
                    localizations.addFirstKnowledge,
                    style: Theme.of(context).textTheme.bodyMedium,
                  ),
                ],
              ),
            ),
          )
        else
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 80),
            sliver: SliverList(
              delegate: SliverChildBuilderDelegate(
                (context, index) {
                  final knowledge = state.filteredKnowledge[index];
                  return KnowledgeCard(
                    knowledge: knowledge,
                    languageCode: languageCode,
                    onTap: () {
                      _navigateToDetails(context, knowledge.id);
                    },
                    onDelete: () {
                      _showDeleteConfirmation(context, knowledge, localizations);
                    },
                  );
                },
                childCount: state.filteredKnowledge.length,
              ),
            ),
          ),
      ],
    );
  }

  void _showSearchSheet(BuildContext context, AppLocalizations localizations, String languageCode) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (sheetContext) {
        return Padding(
          padding: EdgeInsets.only(
            bottom: MediaQuery.of(sheetContext).viewInsets.bottom,
            top: 16,
            left: 16,
            right: 16,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: _searchController,
                autofocus: true,
                decoration: InputDecoration(
                  hintText: localizations.searchHint,
                  prefixIcon: const Icon(Icons.search),
                  suffixIcon: IconButton(
                    icon: const Icon(Icons.clear),
                    onPressed: () {
                      _searchController.clear();
                      context.read<HomeViewModel>().searchKnowledge('');
                    },
                  ),
                ),
                onChanged: (value) {
                  context.read<HomeViewModel>().searchKnowledge(value);
                },
              ),
              const SizedBox(height: 16),
            ],
          ),
        );
      },
    );
  }

  void _showDeleteConfirmation(
    BuildContext context,
    Knowledge knowledge,
    AppLocalizations localizations,
  ) {
    showDialog(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: Text(localizations.deleteConfirmation),
          content: Text(localizations.deleteConfirmationMessage),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext),
              child: Text(localizations.cancel),
            ),
            TextButton(
              onPressed: () {
                context.read<HomeViewModel>().deleteKnowledge(knowledge.id);
                Navigator.pop(dialogContext);
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(content: Text(localizations.knowledgeDeleted)),
                );
              },
              style: TextButton.styleFrom(
                foregroundColor: Theme.of(context).colorScheme.error,
              ),
              child: Text(localizations.delete),
            ),
          ],
        );
      },
    );
  }

  void _navigateToAddKnowledge(BuildContext context) async {
    final result = await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => const KnowledgeFormScreen(),
      ),
    );

    if (result == true && mounted) {
      context.read<HomeViewModel>().loadData();
    }
  }

  Widget _buildCategoryChip(
      BuildContext context, {
      required String label,
      IconData? icon,
      Color? color,
      int? count,
      required bool isSelected,
      required VoidCallback onTap,
      VoidCallback? onLongPress,
  }) {
    final theme = Theme.of(context);
    final effectiveColor = color ?? theme.colorScheme.primary;
    
    return InkWell(
      onTap: onTap,
      onLongPress: onLongPress,
      borderRadius: BorderRadius.circular(20),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
        decoration: BoxDecoration(
          color: isSelected ? effectiveColor : effectiveColor.withAlpha(26),
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: isSelected ? effectiveColor : effectiveColor.withAlpha(77),
            width: 1,
          ),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (icon != null) ...[
              Icon(
                icon,
                size: 18,
                color: isSelected ? Colors.white : effectiveColor,
              ),
              const SizedBox(width: 6),
            ],
            Text(
              label,
              style: TextStyle(
                color: isSelected ? Colors.white : effectiveColor,
                fontWeight: FontWeight.bold,
              ),
            ),
            if (count != null) ...[
              const SizedBox(width: 6),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                decoration: BoxDecoration(
                  color: isSelected 
                      ? Colors.white.withAlpha(51) 
                      : effectiveColor.withAlpha(35),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Text(
                  '$count',
                  style: TextStyle(
                    color: isSelected ? Colors.white : effectiveColor,
                    fontSize: 11,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  void _showAddCategoryDialog(BuildContext context, AppLocalizations localizations) {
    final nameController = TextEditingController();
    // Default values
    IconData selectedIcon = Icons.folder;
    Color selectedColor = Colors.blue;

    showDialog(
      context: context,
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setState) {
            return AlertDialog(
              title: Text(localizations.addCategory ?? 'Add Category'),
              content: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  TextField(
                    controller: nameController,
                    decoration: InputDecoration(
                      labelText: localizations.name ?? 'Name',
                      border: const OutlineInputBorder(),
                    ),
                  ),
                  const SizedBox(height: 16),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceAround,
                    children: [
                      _buildIconSelector(context, selectedIcon, (icon) {
                        setState(() => selectedIcon = icon);
                      }),
                      _buildColorSelector(context, selectedColor, (color) {
                        setState(() => selectedColor = color);
                      }),
                    ],
                  ),
                ],
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(context),
                  child: Text(localizations.cancel),
                ),
                ElevatedButton(
                  onPressed: () {
                    if (nameController.text.isNotEmpty) {
                      // Access ViewModel via context provided to showDialog? 
                      // No, need parent context.
                      // Actually, read from parent context since showDialog inherits? 
                      // Safer to pass viewModel or read using correct context.
                      Navigator.pop(context);
                      // Use the outer context
                      this.context.read<HomeViewModel>().addCategory(
                        nameController.text.trim(),
                        selectedIcon,
                        selectedColor,
                      );
                    }
                  },
                  child: Text(localizations.add),
                ),
              ],
            );
          },
        );
      },
    );
  }

  Widget _buildIconSelector(BuildContext context, IconData current, Function(IconData) onSelect) {
    final icons = [Icons.work, Icons.school, Icons.home, Icons.star, Icons.person, Icons.book, Icons.monitor_heart, Icons.lightbulb, Icons.shopping_cart, Icons.flight];
    return DropdownButton<IconData>(
      value: icons.contains(current) ? current : icons.first,
      items: icons.map((icon) => DropdownMenuItem(
        value: icon,
        child: Icon(icon),
      )).toList(),
      onChanged: (val) {
        if (val != null) onSelect(val);
      },
    );
  }

  Widget _buildColorSelector(BuildContext context, Color current, Function(Color) onSelect) {
    final colors = [Colors.blue, Colors.red, Colors.green, Colors.orange, Colors.purple, Colors.teal, Colors.pink, Colors.brown];
     return DropdownButton<int>(
      value: colors.map((c) => c.value).contains(current.value) ? current.value : colors.first.value,
      items: colors.map((color) => DropdownMenuItem(
        value: color.value,
        child: Container(width: 24, height: 24, color: color),
      )).toList(),
      onChanged: (val) {
        if (val != null) onSelect(Color(val));
      },
    );
  }

  void _showDeleteCategoryDialog(BuildContext context, String categoryId, AppLocalizations localizations) {
    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: Text(localizations.deleteConfirmation),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
                Text(localizations.deleteCategoryConfirm),
                const SizedBox(height: 8),
                Text(
                    localizations.deleteCategoryNote,
                    style: TextStyle(fontSize: 12, color: Colors.grey),
                ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: Text(localizations.cancel),
            ),
            TextButton(
              onPressed: () {
                Navigator.pop(context);
                this.context.read<HomeViewModel>().deleteCategory(categoryId);
              },
              style: TextButton.styleFrom(foregroundColor: Colors.red),
              child: Text(localizations.delete),
            ),
          ],
        );
      },
    );
  }

  int _getCategoryCount(Category category, List<Knowledge> allKnowledge) {
    return allKnowledge.where((k) {
      final itemCategory = DatabaseService.getCategoryById(k.categoryId);
      return itemCategory.id == category.id;
    }).length;
  }

  String _buildListTitle(HomeLoaded state, AppLocalizations localizations, String languageCode) {
    if (state.selectedCategoryId != null) {
      final selectedCat = state.categories.firstWhere(
        (c) => c.id == state.selectedCategoryId,
        orElse: () => DatabaseService.getCategoryById(state.selectedCategoryId),
      );
      final catName = CategoryHelper.getLocalizedName(selectedCat.name, localizations);
      if (state.selectedType != null) {
        final typeName = KnowledgeTypeHelper.getName(state.selectedType!, languageCode);
        return '$catName • $typeName (${state.filteredKnowledge.length})';
      }
      return '$catName (${state.filteredKnowledge.length})';
    } else if (state.selectedType != null) {
      final typeName = KnowledgeTypeHelper.getName(state.selectedType!, languageCode);
      return '$typeName (${state.filteredKnowledge.length})';
    } else if (state.searchQuery.isNotEmpty) {
      return '${localizations.search} (${state.filteredKnowledge.length})';
    } else {
      return '${localizations.allTypes} (${state.filteredKnowledge.length})';
    }
  }

  String _getLocalizedCategoryName(String name, AppLocalizations localizations) {
    return CategoryHelper.getLocalizedName(name, localizations);
  }

  void _navigateToDetails(BuildContext context, String id) async {
    final result = await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => KnowledgeDetailsScreen(knowledgeId: id),
      ),
    );

    if (result == true && mounted) {
      context.read<HomeViewModel>().loadData();
    }
  }
}
