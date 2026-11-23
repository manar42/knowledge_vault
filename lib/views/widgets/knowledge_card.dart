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
    final category = DatabaseService.getCategoryById(knowledge.categoryId);
    final localizations = AppLocalizations.of(languageCode);
    final categoryName = CategoryHelper.getLocalizedName(category.name, localizations);

    // 2. Clear Visual Differentiation between Type and Category
    final typeColor = KnowledgeTypeHelper.getColor(knowledge.type);
    final typeIcon = KnowledgeTypeHelper.getIcon(knowledge.type);
    final typeName = KnowledgeTypeHelper.getName(knowledge.type, languageCode);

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
                  // Type Icon
                  Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: typeColor.withAlpha(26),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Icon(
                      typeIcon,
                      color: typeColor,
                      size: 20,
                    ),
                  ),
                  const SizedBox(width: 12),
                  // Title and Category Badge
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Flexible(
                              child: Text(
                                typeName,
                                style: Theme.of(context).textTheme.titleSmall?.copyWith(
                                      color: typeColor,
                                      fontWeight: FontWeight.bold,
                                    ),
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                            const SizedBox(width: 8),
                            // Category Badge
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                              decoration: BoxDecoration(
                                color: category.color.withAlpha(26),
                                borderRadius: BorderRadius.circular(12),
                                border: Border.all(
                                  color: category.color.withAlpha(77),
                                  width: 1,
                                ),
                              ),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Icon(
                                    category.icon,
                                    size: 12,
                                    color: category.color,
                                  ),
                                  const SizedBox(width: 4),
                                  Text(
                                    categoryName,
                                    style: TextStyle(
                                      color: category.color,
                                      fontSize: 11,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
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
                      color: typeColor,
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
                        color: typeColor.withAlpha(26),
                        borderRadius: BorderRadius.circular(6),
                        border: Border.all(
                          color: typeColor.withAlpha(77),
                          width: 1,
                        ),
                      ),
                      child: Text(
                        '#$tag',
                        style: Theme.of(context).textTheme.bodySmall?.copyWith(
                              color: typeColor,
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
