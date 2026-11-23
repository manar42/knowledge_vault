import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'dart:convert';
import 'package:flutter/foundation.dart' hide Category;
import 'package:image_picker/image_picker.dart';
import '../../models/category.dart';
import 'package:universal_io/io.dart';
import '../../viewmodels/knowledge_form_viewmodel.dart';
import '../../viewmodels/settings_viewmodel.dart';
import '../../models/knowledge.dart';
import '../../utils/app_localizations.dart';
import '../../utils/helpers.dart';
import '../widgets/add_category_dialog.dart';

/// شاشة إضافة/تعديل المعرفة
class KnowledgeFormScreen extends StatefulWidget {
  final Knowledge? knowledge;

  const KnowledgeFormScreen({super.key, this.knowledge});

  @override
  State<KnowledgeFormScreen> createState() => _KnowledgeFormScreenState();
}

class _KnowledgeFormScreenState extends State<KnowledgeFormScreen> {
  final _contentController = TextEditingController();
  final _tagsController = TextEditingController();

  @override
  void initState() {
    super.initState();
    
    // تهيئة ViewModel
    if (widget.knowledge != null) {
      context.read<KnowledgeFormViewModel>().initForEdit(widget.knowledge!);
      _contentController.text = widget.knowledge!.content;
      _tagsController.text = widget.knowledge!.tags.join(', ');
    } else {
      context.read<KnowledgeFormViewModel>().initForAdd();
    }
  }

  @override
  void dispose() {
    _contentController.dispose();
    _tagsController.dispose();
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
          child: BlocConsumer<KnowledgeFormViewModel, KnowledgeFormState>(
            listener: (context, state) {
              if (state is KnowledgeFormSuccess) {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text(state.message),
                    backgroundColor: Colors.green,
                  ),
                );
                Navigator.pop(context, true);
              } else if (state is KnowledgeFormError) {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text(state.message),
                    backgroundColor: Colors.red,
                  ),
                );
              }
            },
            builder: (context, state) {
              final isLoading = state is KnowledgeFormLoading;

              return Scaffold(
                appBar: AppBar(
                  title: Text(
                    widget.knowledge != null
                        ? (isRTL ? 'تعديل المعرفة' : 'Edit Knowledge')
                        : localizations.addKnowledge,
                  ),
                ),
                body: SingleChildScrollView(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      // اختيار التصنيف
                      Text(
                         isRTL ? 'التصنيف' : 'Category', // Use localized string if available
                        style: Theme.of(context).textTheme.titleMedium,
                      ),
                      const SizedBox(height: 12),
                      _buildCategorySelector(state, localizations),

                      const SizedBox(height: 24),

                      // اختيار النوع
                      Text(
                        localizations.selectType,
                        style: Theme.of(context).textTheme.titleMedium,
                      ),
                      const SizedBox(height: 12),
                      _buildTypeSelector(state, settingsState.languageCode),
                      
                      const SizedBox(height: 24),

                      // الصورة
                      if (state is KnowledgeFormEditing) ...[
                        Text(
                          isRTL ? 'صورة مرفقة' : 'Attached Image',
                          style: Theme.of(context).textTheme.titleMedium,
                        ),
                        const SizedBox(height: 12),
                        _buildImagePicker(context, state, isRTL),
                      ],
                      
                      const SizedBox(height: 24),

                      // المحتوى
                      Text(
                        localizations.content,
                        style: Theme.of(context).textTheme.titleMedium,
                      ),
                      const SizedBox(height: 12),
                      TextField(
                        controller: _contentController,
                        maxLines: 6,
                        decoration: InputDecoration(
                          hintText: localizations.contentHint,
                        ),
                        onChanged: (value) {
                          context
                              .read<KnowledgeFormViewModel>()
                              .updateContent(value);
                        },
                      ),

                      const SizedBox(height: 24),

                      // الوسوم
                      Text(
                        localizations.tags,
                        style: Theme.of(context).textTheme.titleMedium,
                      ),
                      const SizedBox(height: 12),
                      TextField(
                        controller: _tagsController,
                        decoration: InputDecoration(
                          hintText: localizations.tagsHint,
                          prefixIcon: const Icon(Icons.tag),
                        ),
                        onChanged: (value) {
                          context
                              .read<KnowledgeFormViewModel>()
                              .updateTags(value);
                        },
                      ),

                      const SizedBox(height: 24),

                      // المعارف المرتبطة
                      if (state is KnowledgeFormEditing &&
                          state.availableRelated.isNotEmpty) ...[
                        Text(
                          localizations.relatedKnowledge,
                          style: Theme.of(context).textTheme.titleMedium,
                        ),
                        const SizedBox(height: 12),
                        _buildRelatedKnowledgeList(state, settingsState.languageCode),
                      ],

                      const SizedBox(height: 32),

                      // زر الحفظ
                      ElevatedButton(
                        onPressed: isLoading
                            ? null
                            : () {
                                context
                                    .read<KnowledgeFormViewModel>()
                                    .saveKnowledge();
                              },
                        style: ElevatedButton.styleFrom(
                          padding: const EdgeInsets.symmetric(vertical: 16),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                        child: isLoading
                            ? const SizedBox(
                                height: 20,
                                width: 20,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2,
                                  color: Colors.white,
                                ),
                              )
                            : Text(
                                localizations.save,
                                style: const TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                      ),
                    ],
                  ),
                ),
              );
            },
          ),
        );
      },
    );
  }

  Widget _buildCategorySelector(KnowledgeFormState state, AppLocalizations localizations) {
    if (state is! KnowledgeFormEditing) {
      return const SizedBox();
    }

    return Wrap(
      spacing: 12,
      runSpacing: 12,
      children: [
        ...state.allCategories.map((category) {
          final isSelected = state.selectedCategoryId == category.id;
          final color = category.color;

          // الترجمة للتصنيفات
          final displayName = CategoryHelper.getLocalizedName(category.name, localizations);

          return InkWell(
            onTap: () {
              context.read<KnowledgeFormViewModel>().selectCategory(category.id);
            },
            borderRadius: BorderRadius.circular(12),
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 200),
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              decoration: BoxDecoration(
                color: isSelected ? color : color.withAlpha(26),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(
                  color: isSelected ? color : color.withAlpha(77),
                  width: isSelected ? 2 : 1,
                ),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    category.icon,
                    color: isSelected ? Colors.white : color,
                    size: 20,
                  ),
                  const SizedBox(width: 8),
                  Text(
                    displayName,
                    style: TextStyle(
                      color: isSelected ? Colors.white : color,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
            ),
          );
        }),
        // زر إضافة تصنيف جديد مباشرة من شاشة كتابة المعرفة
        InkWell(
          onTap: () {
            showDialog(
              context: context,
              builder: (dialogCtx) => AddCategoryDialog(
                localizations: localizations,
                onAdd: (name, icon, color) {
                  context.read<KnowledgeFormViewModel>().addAndSelectCategory(name, icon, color);
                },
              ),
            );
          },
          borderRadius: BorderRadius.circular(12),
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(12),
              border: Border.all(
                color: Theme.of(context).dividerColor,
                style: BorderStyle.solid,
              ),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  Icons.add_circle_outline_rounded,
                  size: 20,
                  color: Theme.of(context).colorScheme.primary,
                ),
                const SizedBox(width: 6),
                Text(
                  localizations.addCategory,
                  style: TextStyle(
                    color: Theme.of(context).colorScheme.primary,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildTypeSelector(KnowledgeFormState state, String languageCode) {
    // ... existing implementation
    if (state is! KnowledgeFormEditing) {
      return const SizedBox();
    }
    // ... rest of type selector
    return Wrap(
      spacing: 12,
      runSpacing: 12,
      children: KnowledgeType.values.map((type) {
        final isSelected = state.selectedType == type;
        final color = KnowledgeTypeHelper.getColor(type);
        final icon = KnowledgeTypeHelper.getIcon(type);
        final name = KnowledgeTypeHelper.getName(type, languageCode);

        return InkWell(
          onTap: () {
            context.read<KnowledgeFormViewModel>().selectType(type);
          },
          borderRadius: BorderRadius.circular(12),
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 200),
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            decoration: BoxDecoration(
              color: isSelected ? color : color.withAlpha(26),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(
                color: isSelected ? color : color.withAlpha(77),
                width: isSelected ? 2 : 1,
              ),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  icon,
                  color: isSelected ? Colors.white : color,
                  size: 20,
                ),
                const SizedBox(width: 8),
                Text(
                  name,
                  style: TextStyle(
                    color: isSelected ? Colors.white : color,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
          ),
        );
      }).toList(),
    );
  }

  Widget _buildImagePicker(BuildContext context, KnowledgeFormEditing state, bool isRTL) {
    final hasImage = state.imageUrl != null && state.imageUrl!.isNotEmpty;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (hasImage)
          Stack(
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(12),
                child: Container(
                  height: 200,
                  width: double.infinity,
                  decoration: BoxDecoration(
                    color: Colors.grey[200],
                    border: Border.all(color: Colors.grey[300]!),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: _buildImagePreview(state.imageUrl!),
                ),
              ),
              Positioned(
                top: 8,
                right: isRTL ? null : 8,
                left: isRTL ? 8 : null,
                child: CircleAvatar(
                  backgroundColor: Colors.white,
                  child: IconButton(
                    icon: const Icon(Icons.close, color: Colors.red),
                    onPressed: () {
                      context.read<KnowledgeFormViewModel>().removeImage();
                    },
                  ),
                ),
              ),
            ],
          )
        else
          Container(
            height: 120,
            decoration: BoxDecoration(
              color: Theme.of(context).cardColor,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(
                color: Theme.of(context).dividerColor,
                style: BorderStyle.solid,
              ),
            ),
            child: InkWell(
              onTap: () {
                _showImageSourceDialog(context, isRTL);
              },
              borderRadius: BorderRadius.circular(12),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    Icons.add_photo_alternate_outlined,
                    size: 40,
                    color: Theme.of(context).primaryColor,
                  ),
                  const SizedBox(height: 8),
                  Text(
                    isRTL ? 'إضافة صورة' : 'Add Image',
                    style: TextStyle(
                      color: Theme.of(context).primaryColor,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
            ),
          ),
      ],
    );
  }

  Widget _buildImagePreview(String path) {
    if (kIsWeb) {
      // الويب: المتوقع أن يكون Base64 data URI
      if (path.startsWith('data:image')) {
        return Image.memory(
          base64Decode(path.split(',').last),
          fit: BoxFit.cover,
          errorBuilder: (context, error, stackTrace) =>
             const Center(child: Icon(Icons.broken_image)),
        );
      } else {
         return const Center(child: Icon(Icons.image_not_supported));
      }
    } else {
      // موبايل/ديسكتوب: مسار ملف
      return Image.file(
        File(path),
        fit: BoxFit.cover,
        errorBuilder: (context, error, stackTrace) =>
             const Center(child: Icon(Icons.broken_image)),
      );
    }
  }

  void _showImageSourceDialog(BuildContext context, bool isRTL) {
    showModalBottomSheet(
      context: context,
      builder: (context) {
        return SafeArea(
          child: Wrap(
            children: [
              ListTile(
                leading: const Icon(Icons.photo_library),
                title: Text(isRTL ? 'المعرض' : 'Gallery'),
                onTap: () {
                  Navigator.pop(context);
                  context.read<KnowledgeFormViewModel>().pickImage(ImageSource.gallery);
                },
              ),
               ListTile(
                leading: const Icon(Icons.camera_alt),
                title: Text(isRTL ? 'الكاميرا' : 'Camera'),
                onTap: () {
                  Navigator.pop(context);
                  context.read<KnowledgeFormViewModel>().pickImage(ImageSource.camera);
                },
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildRelatedKnowledgeList(
    KnowledgeFormEditing state,
    String languageCode,
  ) {
    return Container(
      constraints: const BoxConstraints(maxHeight: 200),
      decoration: BoxDecoration(
        border: Border.all(
          color: Theme.of(context).colorScheme.outline.withAlpha(77),
        ),
        borderRadius: BorderRadius.circular(12),
      ),
      child: ListView.builder(
        shrinkWrap: true,
        itemCount: state.availableRelated.length,
        itemBuilder: (context, index) {
          final relatedKnowledge = state.availableRelated[index];
          final isSelected =
              state.selectedRelatedIds.contains(relatedKnowledge.id);
          final color = KnowledgeTypeHelper.getColor(relatedKnowledge.type);
          final icon = KnowledgeTypeHelper.getIcon(relatedKnowledge.type);

          return CheckboxListTile(
            value: isSelected,
            onChanged: (value) {
              context
                  .read<KnowledgeFormViewModel>()
                  .toggleRelatedKnowledge(relatedKnowledge.id);
            },
            title: Text(
              relatedKnowledge.content,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
            ),
            subtitle: Row(
              children: [
                Icon(icon, size: 14, color: color),
                const SizedBox(width: 4),
                Text(
                  KnowledgeTypeHelper.getName(
                    relatedKnowledge.type,
                    languageCode,
                  ),
                  style: TextStyle(color: color),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}
