import 'package:flutter/material.dart';
import '../models/knowledge.dart';
import 'app_colors.dart';
import 'app_localizations.dart';

/// Helper للحصول على معلومات وترجمة التصنيفات
class CategoryHelper {
  /// الحصول على الاسم المترجم للتصنيف
  static String getLocalizedName(String name, AppLocalizations localizations) {
    switch (name) {
      case 'General':
        return localizations.catGeneral;
      case 'Worship':
        return localizations.catWorship;
      case 'Work':
        return localizations.catWork;
      case 'Learning':
        return localizations.catLearning;
      case 'Ideas':
        return localizations.catIdeas;
      default:
        return name;
    }
  }
}

/// Helper للحصول على معلومات الأيقونات والألوان حسب النوع
class KnowledgeTypeHelper {
  /// الحصول على لون النوع
  static Color getColor(KnowledgeType type) {
    switch (type) {
      case KnowledgeType.idea:
        return AppColors.ideaColor;
      case KnowledgeType.quote:
        return AppColors.quoteColor;
      case KnowledgeType.link:
        return AppColors.linkColor;
      case KnowledgeType.learn:
        return AppColors.learnColor;
    }
  }

  /// الحصول على gradient النوع
  static LinearGradient getGradient(KnowledgeType type) {
    switch (type) {
      case KnowledgeType.idea:
        return AppColors.ideaGradient;
      case KnowledgeType.quote:
        return AppColors.quoteGradient;
      case KnowledgeType.link:
        return AppColors.linkGradient;
      case KnowledgeType.learn:
        return AppColors.learnGradient;
    }
  }

  /// الحصول على أيقونة النوع
  static IconData getIcon(KnowledgeType type) {
    switch (type) {
      case KnowledgeType.idea:
        return Icons.lightbulb_outline;
      case KnowledgeType.quote:
        return Icons.format_quote;
      case KnowledgeType.link:
        return Icons.link;
      case KnowledgeType.learn:
        return Icons.menu_book;
    }
  }

  /// الحصول على اسم النوع بالعربية
  static String getNameAr(KnowledgeType type) {
    switch (type) {
      case KnowledgeType.idea:
        return 'فكرة';
      case KnowledgeType.quote:
        return 'اقتباس';
      case KnowledgeType.link:
        return 'رابط';
      case KnowledgeType.learn:
        return 'تعلم';
    }
  }

  /// الحصول على اسم النوع بالإنجليزية
  static String getNameEn(KnowledgeType type) {
    switch (type) {
      case KnowledgeType.idea:
        return 'Idea';
      case KnowledgeType.quote:
        return 'Quote';
      case KnowledgeType.link:
        return 'Link';
      case KnowledgeType.learn:
        return 'Learn';
    }
  }

  /// الحصول على اسم النوع حسب اللغة
  static String getName(KnowledgeType type, String languageCode) {
    return languageCode == 'ar' ? getNameAr(type) : getNameEn(type);
  }

  /// الحصول على لون فاتح للخلفية
  static Color getLightColor(KnowledgeType type) {
    return getColor(type).withAlpha(26);
  }
}

/// Helper لتنسيق التاريخ
class DateHelper {
  /// تنسيق التاريخ بالعربية
  static String formatDateAr(DateTime date) {
    final now = DateTime.now();
    final difference = now.difference(date);

    if (difference.inDays == 0) {
      if (difference.inHours == 0) {
        if (difference.inMinutes == 0) {
          return 'الآن';
        }
        return 'منذ ${difference.inMinutes} دقيقة';
      }
      return 'منذ ${difference.inHours} ساعة';
    } else if (difference.inDays == 1) {
      return 'أمس';
    } else if (difference.inDays < 7) {
      return 'منذ ${difference.inDays} يوم';
    } else if (difference.inDays < 30) {
      final weeks = (difference.inDays / 7).floor();
      return 'منذ $weeks أسبوع';
    } else if (difference.inDays < 365) {
      final months = (difference.inDays / 30).floor();
      return 'منذ $months شهر';
    } else {
      final years = (difference.inDays / 365).floor();
      return 'منذ $years سنة';
    }
  }

  /// تنسيق التاريخ بالإنجليزية
  static String formatDateEn(DateTime date) {
    final now = DateTime.now();
    final difference = now.difference(date);

    if (difference.inDays == 0) {
      if (difference.inHours == 0) {
        if (difference.inMinutes == 0) {
          return 'Now';
        }
        return '${difference.inMinutes}m ago';
      }
      return '${difference.inHours}h ago';
    } else if (difference.inDays == 1) {
      return 'Yesterday';
    } else if (difference.inDays < 7) {
      return '${difference.inDays}d ago';
    } else if (difference.inDays < 30) {
      final weeks = (difference.inDays / 7).floor();
      return '${weeks}w ago';
    } else if (difference.inDays < 365) {
      final months = (difference.inDays / 30).floor();
      return '${months}mo ago';
    } else {
      final years = (difference.inDays / 365).floor();
      return '${years}y ago';
    }
  }

  /// تنسيق التاريخ حسب اللغة
  static String formatDate(DateTime date, String languageCode) {
    return languageCode == 'ar' ? formatDateAr(date) : formatDateEn(date);
  }
}
