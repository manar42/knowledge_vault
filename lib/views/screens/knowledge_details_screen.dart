import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:any_link_preview/any_link_preview.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';
import 'dart:ui' as ui;
import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:universal_io/io.dart';
import '../../viewmodels/knowledge_details_viewmodel.dart';
import '../../viewmodels/settings_viewmodel.dart';
import '../../utils/app_localizations.dart';
import '../../utils/helpers.dart';
import '../../services/database_service.dart';
import 'package:mudhakirati/models/knowledge.dart';
import 'knowledge_form_screen.dart';

/// شاشة تفاصيل المعرفة
class KnowledgeDetailsScreen extends StatefulWidget {
  final String knowledgeId;

  const KnowledgeDetailsScreen({super.key, required this.knowledgeId});

  @override
  State<KnowledgeDetailsScreen> createState() =>
      _KnowledgeDetailsScreenState();
}

class _KnowledgeDetailsScreenState extends State<KnowledgeDetailsScreen> {
  @override
  void initState() {
    super.initState();
    context.read<KnowledgeDetailsViewModel>().loadKnowledgeDetails(widget.knowledgeId);
  }

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<SettingsViewModel, SettingsState>(
      builder: (context, settingsState) {
        final localizations = AppLocalizations.of(settingsState.languageCode);
        final isRTL = settingsState.languageCode == 'ar';

        return Directionality(
          textDirection: isRTL ? ui.TextDirection.rtl : ui.TextDirection.ltr,
          child: BlocBuilder<KnowledgeDetailsViewModel, KnowledgeDetailsState>(
            builder: (context, state) {
              if (state is KnowledgeDetailsLoading) {
                return Scaffold(
                  appBar: AppBar(title: Text(localizations.details)),
                  body: const Center(child: CircularProgressIndicator()),
                );
              }

              if (state is KnowledgeDetailsError) {
                return Scaffold(
                  appBar: AppBar(title: Text(localizations.details)),
                  body: Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const Icon(Icons.error_outline,
                            size: 64, color: Colors.red),
                        const SizedBox(height: 16),
                        Text(state.message),
                      ],
                    ),
                  ),
                );
              }

              if (state is KnowledgeDetailsLoaded) {
                final knowledge = state.knowledge;
                final category = DatabaseService.getCategoryById(knowledge.categoryId);
                final categoryName = CategoryHelper.getLocalizedName(category.name, localizations);
                final color = KnowledgeTypeHelper.getColor(knowledge.type);
                final gradient = KnowledgeTypeHelper.getGradient(knowledge.type);
                final icon = KnowledgeTypeHelper.getIcon(knowledge.type);
                final typeName = KnowledgeTypeHelper.getName(
                  knowledge.type,
                  settingsState.languageCode,
                );

                return Scaffold(
                  body: CustomScrollView(
                    slivers: [
                      // AppBar بتصميم جميل
                      SliverAppBar(
                        expandedHeight: 200,
                        pinned: true,
                        flexibleSpace: FlexibleSpaceBar(
                          background: Container(
                            decoration: BoxDecoration(gradient: gradient),
                            child: SafeArea(
                              child: Padding(
                                padding: const EdgeInsets.all(24),
                                child: Column(
                                  mainAxisAlignment: MainAxisAlignment.end,
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Icon(icon, size: 48, color: Colors.white),
                                    const SizedBox(height: 12),
                                    Row(
                                      children: [
                                        Text(
                                          typeName,
                                          style: Theme.of(context)
                                              .textTheme
                                              .displaySmall
                                              ?.copyWith(
                                                color: Colors.white,
                                                fontWeight: FontWeight.bold,
                                              ),
                                        ),
                                        const SizedBox(width: 12),
                                        Container(
                                          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                                          decoration: BoxDecoration(
                                            color: Colors.white.withAlpha(51),
                                            borderRadius: BorderRadius.circular(16),
                                            border: Border.all(color: Colors.white.withAlpha(100)),
                                          ),
                                          child: Row(
                                            mainAxisSize: MainAxisSize.min,
                                            children: [
                                              Icon(category.icon, size: 14, color: Colors.white),
                                              const SizedBox(width: 6),
                                              Text(
                                                categoryName,
                                                style: const TextStyle(
                                                  color: Colors.white,
                                                  fontSize: 13,
                                                  fontWeight: FontWeight.bold,
                                                ),
                                              ),
                                            ],
                                          ),
                                        ),
                                      ],
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ),
                        ),
                        actions: [
                          // زر التعديل
                          IconButton(
                            icon: const Icon(Icons.edit),
                            onPressed: () {
                              _navigateToEdit(context, knowledge);
                            },
                          ),
                          // زر الحذف
                          IconButton(
                            icon: const Icon(Icons.delete),
                            onPressed: () {
                              _showDeleteConfirmation(context, localizations);
                            },
                          ),
                        ],
                      ),

                      // المحتوى
                      SliverPadding(
                        padding: const EdgeInsets.all(16),
                        sliver: SliverList(
                          delegate: SliverChildListDelegate([
                            // الصورة
                            if (knowledge.imageUrl != null && knowledge.imageUrl!.isNotEmpty) ...[
                              _buildKnowledgeImage(knowledge.imageUrl!),
                              const SizedBox(height: 16),
                            ],

                            // المحتوى الرئيسي
                            Card(
                              child: Padding(
                                padding: const EdgeInsets.all(20),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Row(
                                      mainAxisAlignment:
                                          MainAxisAlignment.spaceBetween,
                                      children: [
                                        Text(
                                          localizations.content,
                                          style: Theme.of(context)
                                              .textTheme
                                              .titleMedium
                                              ?.copyWith(color: color),
                                        ),
                                        Row(
                                          children: [
                                            if (knowledge.type == KnowledgeType.link)
                                              IconButton(
                                                icon: const Icon(Icons.open_in_new, size: 20),
                                                onPressed: () => _launchURL(context, knowledge.content),
                                                tooltip: 'Open Link',
                                              ),
                                            IconButton(
                                              icon: const Icon(Icons.copy, size: 20),
                                              onPressed: () {
                                                Clipboard.setData(ClipboardData(
                                                    text: knowledge.content));
                                                ScaffoldMessenger.of(context)
                                                    .showSnackBar(
                                                  SnackBar(
                                                    content: Text(settingsState
                                                                .languageCode ==
                                                            'ar'
                                                        ? 'تم النسخ'
                                                        : 'Copied'),
                                                    duration:
                                                        const Duration(seconds: 1),
                                                  ),
                                                );
                                              },
                                            ),
                                          ],
                                        ),
                                      ],
                                    ),
                                    const SizedBox(height: 12),
                                    
                                    // عرض المحتوى أو المعاينة
                                    if (knowledge.type == KnowledgeType.link && _isValidUrl(knowledge.content))
                                      Column(
                                        crossAxisAlignment: CrossAxisAlignment.stretch,
                                        children: [
                                          InkWell(
                                            onTap: () => _launchURL(context, knowledge.content),
                                            child: Text(
                                              knowledge.content,
                                              style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                                                color: Colors.blue,
                                                decoration: TextDecoration.underline,
                                              ),
                                            ),
                                          ),
                                          const SizedBox(height: 16),
                                          ClipRRect(
                                            borderRadius: BorderRadius.circular(12),
                                            child: AnyLinkPreview(
                                              link: knowledge.content,
                                              displayDirection: UIDirection.uiDirectionVertical, // عرض عمودي كبير
                                              showMultimedia: true,
                                              bodyMaxLines: 5,
                                              titleStyle: Theme.of(context).textTheme.titleMedium!.copyWith(
                                                fontWeight: FontWeight.bold,
                                              ),
                                              bodyStyle: Theme.of(context).textTheme.bodyMedium,
                                              errorWidget: const SizedBox(),
                                              backgroundColor: Theme.of(context).cardTheme.color ?? Colors.white,
                                              boxShadow: const [],
                                            ),
                                          ),
                                        ],
                                      )
                                    else
                                      Text(
                                        knowledge.content,
                                        style: Theme.of(context).textTheme.bodyLarge,
                                      ),
                                  ],
                                ),
                              ),
                            ),

                            const SizedBox(height: 16),

                            // الوسوم
                            if (knowledge.tags.isNotEmpty) ...[
                              Card(
                                child: Padding(
                                  padding: const EdgeInsets.all(20),
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        localizations.tags,
                                        style: Theme.of(context)
                                            .textTheme
                                            .titleMedium
                                            ?.copyWith(color: color),
                                      ),
                                      const SizedBox(height: 12),
                                      Wrap(
                                        spacing: 8,
                                        runSpacing: 8,
                                        children: knowledge.tags.map((tag) {
                                          return Container(
                                            padding: const EdgeInsets.symmetric(
                                              horizontal: 12,
                                              vertical: 8,
                                            ),
                                            decoration: BoxDecoration(
                                              color: color.withAlpha(26),
                                              borderRadius:
                                                  BorderRadius.circular(8),
                                              border: Border.all(
                                                color: color.withAlpha(77),
                                                width: 1,
                                              ),
                                            ),
                                            child: Text(
                                              '#$tag',
                                              style: TextStyle(
                                                color: color,
                                                fontWeight: FontWeight.w600,
                                              ),
                                            ),
                                          );
                                        }).toList(),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                              const SizedBox(height: 16),
                            ],

                            // المعارف المرتبطة
                            if (state.relatedKnowledge.isNotEmpty) ...[
                              Card(
                                child: Padding(
                                  padding: const EdgeInsets.all(20),
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        localizations.relatedKnowledge,
                                        style: Theme.of(context)
                                            .textTheme
                                            .titleMedium
                                            ?.copyWith(color: color),
                                      ),
                                      const SizedBox(height: 12),
                                      ...state.relatedKnowledge.map((related) {
                                        final relatedColor =
                                            KnowledgeTypeHelper.getColor(
                                                related.type);
                                        final relatedIcon =
                                            KnowledgeTypeHelper.getIcon(
                                                related.type);

                                        return Container(
                                          margin:
                                              const EdgeInsets.only(bottom: 8),
                                          padding: const EdgeInsets.all(12),
                                          decoration: BoxDecoration(
                                            color: relatedColor.withAlpha(26),
                                            borderRadius:
                                                BorderRadius.circular(8),
                                          ),
                                          child: Row(
                                            children: [
                                              Icon(relatedIcon,
                                                  size: 20,
                                                  color: relatedColor),
                                              const SizedBox(width: 12),
                                              Expanded(
                                                child: Text(
                                                  related.content,
                                                  maxLines: 2,
                                                  overflow:
                                                      TextOverflow.ellipsis,
                                                ),
                                              ),
                                            ],
                                          ),
                                        );
                                      }),
                                    ],
                                  ),
                                ),
                              ),
                              const SizedBox(height: 16),
                            ],

                            // معلومات التصنيف والتاريخ
                            Card(
                              child: Padding(
                                padding: const EdgeInsets.all(20),
                                child: Column(
                                  children: [
                                    _buildInfoRow(
                                      context,
                                      category.icon,
                                      localizations.category,
                                      categoryName,
                                      iconColor: category.color,
                                    ),
                                    const Divider(height: 24),
                                    _buildInfoRow(
                                      context,
                                      Icons.calendar_today,
                                      localizations.createdAt,
                                      _formatDateTime(knowledge.createdAt,
                                          settingsState.languageCode),
                                    ),
                                    const Divider(height: 24),
                                    _buildInfoRow(
                                      context,
                                      Icons.update,
                                      localizations.updatedAt,
                                      _formatDateTime(knowledge.updatedAt,
                                          settingsState.languageCode),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ]),
                        ),
                      ),
                    ],
                  ),
                );
              }

              return const SizedBox();
            },
          ),
        );
      },
    );
  }

  Widget _buildInfoRow(
      BuildContext context, IconData icon, String label, String value,
      {Color? iconColor}) {
    return Row(
      children: [
        Icon(icon, size: 20, color: iconColor),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                label,
                style: Theme.of(context).textTheme.bodySmall,
              ),
              const SizedBox(height: 4),
              Text(
                value,
                style: Theme.of(context).textTheme.bodyLarge,
              ),
            ],
          ),
        ),
      ],
    );
  }

  String _formatDateTime(DateTime dateTime, String languageCode) {
    final format = DateFormat('dd MMMM yyyy, HH:mm', languageCode);
    return format.format(dateTime);
  }

  void _showDeleteConfirmation(
      BuildContext context, AppLocalizations localizations) {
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
              onPressed: () async {
                final success = await context
                    .read<KnowledgeDetailsViewModel>()
                    .deleteKnowledge(widget.knowledgeId);

                if (success && mounted) {
                  Navigator.pop(dialogContext);
                  Navigator.pop(context, true);
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(content: Text(localizations.knowledgeDeleted)),
                  );
                }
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

  Widget _buildKnowledgeImage(String path) {
    if (kIsWeb) {
       if (path.startsWith('data:image')) {
         return ClipRRect(
           borderRadius: BorderRadius.circular(16),
           child: Image.memory(
             base64Decode(path.split(',').last),
             height: 250,
             width: double.infinity,
             fit: BoxFit.cover,
               errorBuilder: (_, __, ___) => const Center(child: Icon(Icons.broken_image)),
           ),
         );
       }
       return const SizedBox();
    } else {
      return ClipRRect(
        borderRadius: BorderRadius.circular(16),
        child: Image.file(
          File(path),
          height: 250,
          width: double.infinity,
          fit: BoxFit.cover,
            errorBuilder: (_, __, ___) => const Center(child: Icon(Icons.broken_image)),
        ),
      );
    }
  }

  bool _isValidUrl(String str) {
    try {
      final uri = Uri.parse(str);
      return uri.isAbsolute;
    } catch (e) {
      return false;
    }
  }

  Future<void> _launchURL(BuildContext context, String urlString) async {
    try {
      final uri = Uri.parse(urlString);
      if (await canLaunchUrl(uri)) {
        await launchUrl(uri, mode: LaunchMode.externalApplication);
      } else {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Could not launch link')),
          );
        }
      }
    } catch (e) {
      // Ignore errors
    }
  }

  void _navigateToEdit(BuildContext context, Knowledge knowledge) async {
    final result = await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => KnowledgeFormScreen(knowledge: knowledge),
      ),
    );

    if (result == true && mounted) {
      context
          .read<KnowledgeDetailsViewModel>()
          .loadKnowledgeDetails(widget.knowledgeId);
    }
  }
}
