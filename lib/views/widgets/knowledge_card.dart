import 'package:flutter/material.dart';
import 'package:any_link_preview/any_link_preview.dart';
import 'package:url_launcher/url_launcher.dart';
import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:universal_io/io.dart';
import '../../models/knowledge.dart';
import '../../utils/helpers.dart';
import '../../services/database_service.dart'; // Import DatabaseService
import '../../utils/app_localizations.dart';   // Import Localizations

/// Knowledge Card Widget
class KnowledgeCard extends StatelessWidget {
  final Knowledge knowledge;
  final String languageCode;
  final VoidCallback onTap;
  final VoidCallback? onDelete;

  const KnowledgeCard({
    super.key,
    required this.knowledge,
    required this.languageCode,
    required this.onTap,
    this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    // 1. Get Category Info
    final category = knowledge.categoryId != null 
        ? DatabaseService.getCategoryById(knowledge.categoryId!) 
        : null;
        
    final localizations = AppLocalizations.of(languageCode);

    // 2. Smart Hybrid Logic
    String displayTitle;
    Color displayColor;
    IconData displayIcon;
    
    // الأيقونة دائماً تعبر عن النوع (وظيفية)
    displayIcon = KnowledgeTypeHelper.getIcon(knowledge.type);
    
    // اللون يعبر عن التصنيف (بصري) - أو لون النوع كاحتياطي
    if (category != null) {
       displayColor = category.color;
    } else {
       displayColor = KnowledgeTypeHelper.getColor(knowledge.type);
    }
    
    // العنوان يعتمد على السياق
    final typeName = KnowledgeTypeHelper.getName(knowledge.type, languageCode);
    
    if (category != null && category.name != 'General') {
      // لو تصنيف مميز -> اعرض اسم التصنيف
      String catName = category.name;
       switch (category.name) {
          case 'Worship': catName = localizations.catWorship; break;
          case 'Work': catName = localizations.catWork; break;
          case 'Learning': catName = localizations.catLearning; break;
          case 'Ideas': catName = localizations.catIdeas; break;
        }
      displayTitle = catName;
    } else {
      // لو عام أو بدون تصنيف -> اعرض اسم النوع (رابط، ملاحظة..) أهم
      displayTitle = typeName;
    }
    
    // We can still use Type Color for the background tint if we want consistency?
    // Or use Category Color. Let's use Category Color for consistency.

    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: InkWell(
        onTap: onTap, 
        borderRadius: BorderRadius.circular(16),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Header
              Row(
                children: [
                  // Icon
                  Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: displayColor.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Icon(
                      displayIcon,
                      color: displayColor,
                      size: 20,
                    ),
                  ),
                  const SizedBox(width: 12),
                  // Title
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          displayTitle,
                          style: Theme.of(context).textTheme.titleSmall?.copyWith(
                                color: displayColor,
                                fontWeight: FontWeight.bold,
                              ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          DateHelper.formatDate(knowledge.updatedAt, languageCode),
                          style: Theme.of(context).textTheme.bodySmall,
                        ),
                      ],
                    ),
                  ),
                  // زر فتح الرابط في المتصفح
                  if (knowledge.type == KnowledgeType.link)
                    IconButton(
                      icon: const Icon(Icons.open_in_new, size: 20),
                      onPressed: () => _launchURL(context, knowledge.content),
                      color: displayColor,
                      tooltip: 'Open Link',
                      padding: EdgeInsets.zero,
                      constraints: const BoxConstraints(minWidth: 40, minHeight: 40),
                    ),
                  // زر الحذف
                  if (onDelete != null)
                    IconButton(
                      icon: const Icon(Icons.delete_outline, size: 20),
                      onPressed: onDelete,
                      color: Theme.of(context).colorScheme.error,
                      padding: EdgeInsets.zero,
                      constraints: const BoxConstraints(minWidth: 40, minHeight: 40),
                    ),
                ],
              ),
              // صورة (Thumbnail)
              if (knowledge.imageUrl != null && knowledge.imageUrl!.isNotEmpty) ...[
                const SizedBox(height: 12),
                _buildThumbnail(context),
              ],
              
              const SizedBox(height: 12),
              
              // المحتوى أو معاينة الرابط
              if (knowledge.type == KnowledgeType.link && _isValidUrl(knowledge.content))
                ClipRRect(
                  borderRadius: BorderRadius.circular(12),
                  child: AnyLinkPreview(
                    link: knowledge.content,
                    displayDirection: UIDirection.uiDirectionHorizontal,
                    showMultimedia: true,
                    bodyMaxLines: 2,
                    bodyTextOverflow: TextOverflow.ellipsis,
                    titleStyle: Theme.of(context).textTheme.titleSmall?.copyWith(
                      fontWeight: FontWeight.bold,
                    ) ?? const TextStyle(fontWeight: FontWeight.bold),
                    bodyStyle: Theme.of(context).textTheme.bodySmall ?? const TextStyle(fontSize: 12),
                    errorWidget: _buildTextContent(context),
                    backgroundColor: Theme.of(context).cardTheme.color ?? Colors.white,
                    boxShadow: const [], // إزالة الظل لأنه داخل Card بالفعل
                  ),
                )
              else
                _buildTextContent(context),

              // الوسوم
              if (knowledge.tags.isNotEmpty) ...[
                const SizedBox(height: 12),
                Wrap(
                  spacing: 6,
                  runSpacing: 6,
                  children: knowledge.tags.take(3).map((tag) {
                    return Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: displayColor.withOpacity(0.1),
                        borderRadius: BorderRadius.circular(6),
                        border: Border.all(
                          color: displayColor.withOpacity(0.3),
                          width: 1,
                        ),
                      ),
                      child: Text(
                        '#$tag',
                        style: Theme.of(context).textTheme.bodySmall?.copyWith(
                              color: displayColor,
                              fontWeight: FontWeight.w600,
                            ),
                      ),
                    );
                  }).toList(),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildTextContent(BuildContext context) {
    return Text(
      knowledge.content,
      style: Theme.of(context).textTheme.bodyLarge,
      maxLines: 3,
      overflow: TextOverflow.ellipsis,
    );
  }

  Widget _buildThumbnail(BuildContext context) {
    if (kIsWeb) {
       if (knowledge.imageUrl!.startsWith('data:image')) {
         return ClipRRect(
           borderRadius: BorderRadius.circular(12),
           child: Image.memory(
             base64Decode(knowledge.imageUrl!.split(',').last),
             height: 150,
             width: double.infinity,
             fit: BoxFit.cover,
             errorBuilder: (_, __, ___) => const SizedBox(),
           ),
         );
       }
       return const SizedBox();
    } else {
      return ClipRRect(
        borderRadius: BorderRadius.circular(12),
        child: Image.file(
          File(knowledge.imageUrl!),
          height: 150,
          width: double.infinity,
          fit: BoxFit.cover,
            errorBuilder: (_, __, ___) => const SizedBox(),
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
      String finalUrl = urlString.trim();
      if (!finalUrl.startsWith('http://') && !finalUrl.startsWith('https://')) {
        finalUrl = 'https://$finalUrl';
      }
      
      final uri = Uri.parse(finalUrl);
      if (await canLaunchUrl(uri)) {
        await launchUrl(uri, mode: LaunchMode.externalApplication);
      } else {
        if (context.mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Could not launch link')),
          );
        }
      }
    } catch (e) {
      // Ignore errors
    }
  }
}
