/// الترجمات الإنجليزية والعربية
class AppLocalizations {
  final String languageCode;

  AppLocalizations(this.languageCode);

  static AppLocalizations of(String languageCode) {
    return AppLocalizations(languageCode);
  }

  // Navigation
  String get home => languageCode == 'ar' ? 'الرئيسية' : 'Home';
  String get search => languageCode == 'ar' ? 'بحث' : 'Search';
  String get add => languageCode == 'ar' ? 'إضافة' : 'Add';
  String get edit => languageCode == 'ar' ? 'تعديل' : 'Edit';
  String get delete => languageCode == 'ar' ? 'حذف' : 'Delete';
  String get save => languageCode == 'ar' ? 'حفظ' : 'Save';
  String get cancel => languageCode == 'ar' ? 'إلغاء' : 'Cancel';
  String get back => languageCode == 'ar' ? 'رجوع' : 'Back';

  // Drawer
  String get settings => languageCode == 'ar' ? 'الإعدادات' : 'Settings';
  String get changeTheme => languageCode == 'ar' ? 'تغيير الثيم' : 'Change Theme';
  String get changeLanguage => languageCode == 'ar' ? 'تغيير اللغة' : 'Change Language';
  String get lightMode => languageCode == 'ar' ? 'الوضع الفاتح' : 'Light Mode';
  String get darkMode => languageCode == 'ar' ? 'الوضع الداكن' : 'Dark Mode';
  String get arabic => languageCode == 'ar' ? 'العربية' : 'Arabic';
  String get english => languageCode == 'ar' ? 'الإنجليزية' : 'English';

  // Categories
  String get categories => languageCode == 'ar' ? 'التصنيفات' : 'Categories';
  String get category => languageCode == 'ar' ? 'التصنيف' : 'Category';
  String get all => languageCode == 'ar' ? 'الكل' : 'All';
  String get addCategory => languageCode == 'ar' ? 'إضافة تصنيف' : 'Add Category';
  String get deleteCategoryConfirm => languageCode == 'ar' ? 'هل أنت متأكد من حذف هذا التصنيف؟' : 'Are you sure you want to delete this category?';
  String get deleteCategoryNote => languageCode == 'ar' ? 'المعارف المرتبطة بهذا التصنيف ستبقى ولكن ستصبح غير مصنفة.' : 'Knowledge entries in this category will remain but become uncategorized.';
  String get name => languageCode == 'ar' ? 'الاسم' : 'Name';
  String get categoryNameHint => languageCode == 'ar' ? 'اسم التصنيف (مثال: قراءة، رياضة...)' : 'Category name (e.g. Reading, Sports...)';
  String get chooseColor => languageCode == 'ar' ? 'اختر لوناً' : 'Choose Color';
  String get chooseIcon => languageCode == 'ar' ? 'اختر أيقونة' : 'Choose Icon';
  String get preview => languageCode == 'ar' ? 'معاينة' : 'Preview';
  String get customColor => languageCode == 'ar' ? 'تخصيص اللون' : 'Custom Color';

  // Default Categories
  String get catGeneral => languageCode == 'ar' ? 'عام' : 'General';
  String get catWorship => languageCode == 'ar' ? 'عبادة' : 'Worship';
  String get catWork => languageCode == 'ar' ? 'عمل' : 'Work';
  String get catLearning => languageCode == 'ar' ? 'تعلم' : 'Learning';
  String get catIdeas => languageCode == 'ar' ? 'أفكار' : 'Ideas';

  // Home Screen
  String get appName => languageCode == 'ar' ? 'مخزن المعرفة' : 'Knowledge Vault';
  String get welcomeMessage =>
      languageCode == 'ar' ? 'مرحباً بك في مخزن المعرفة' : 'Welcome to Knowledge Vault';
  String get searchHint =>
      languageCode == 'ar' ? 'ابحث في معارفك...' : 'Search your knowledge...';
  String get filterByType =>
      languageCode == 'ar' ? 'تصفية حسب النوع' : 'Filter by Type';
  String get filterByTags =>
      languageCode == 'ar' ? 'تصفية حسب الوسوم' : 'Filter by Tags';
  String get allTypes => languageCode == 'ar' ? 'الكل' : 'All';
  String get noKnowledge =>
      languageCode == 'ar' ? 'لا توجد معارف بعد' : 'No knowledge yet';
  String get addFirstKnowledge =>
      languageCode == 'ar' ? 'أضف أول معرفة لك' : 'Add your first knowledge';

  // Knowledge Types
  String get idea => languageCode == 'ar' ? 'ملاحظة' : 'Note';
  String get quote => languageCode == 'ar' ? 'اقتباس' : 'Quote';
  String get link => languageCode == 'ar' ? 'رابط' : 'Link';
  String get learn => languageCode == 'ar' ? 'تعلم' : 'Learn';
  String get ideas => languageCode == 'ar' ? 'ملاحظات' : 'Notes';
  String get quotes => languageCode == 'ar' ? 'اقتباسات' : 'Quotes';
  String get links => languageCode == 'ar' ? 'روابط' : 'Links';
  String get learnings => languageCode == 'ar' ? 'تعلمات' : 'Learnings';

  // Add/Edit Knowledge
  String get addKnowledge =>
      languageCode == 'ar' ? 'إضافة معرفة' : 'Add Knowledge';
  String get editKnowledge =>
      languageCode == 'ar' ? 'تعديل معرفة' : 'Edit Knowledge';
  String get selectType =>
      languageCode == 'ar' ? 'اختر نوع المعرفة' : 'Select Knowledge Type';
  String get content => languageCode == 'ar' ? 'المحتوى' : 'Content';
  String get contentHint =>
      languageCode == 'ar' ? 'أدخل محتوى المعرفة...' : 'Enter knowledge content...';
  String get tags => languageCode == 'ar' ? 'الوسوم' : 'Tags';
  String get tagsHint =>
      languageCode == 'ar' ? 'أضف وسوماً (افصل بفواصل)' : 'Add tags (separate with commas)';
  String get relatedKnowledge =>
      languageCode == 'ar' ? 'معارف مرتبطة' : 'Related Knowledge';
  String get selectRelated =>
      languageCode == 'ar' ? 'اختر معارف مرتبطة' : 'Select Related Knowledge';
  String get knowledgeAdded =>
      languageCode == 'ar' ? 'تم إضافة المعرفة بنجاح' : 'Knowledge added successfully';
  String get knowledgeUpdated =>
      languageCode == 'ar' ? 'تم تحديث المعرفة بنجاح' : 'Knowledge updated successfully';
  String get knowledgeDeleted =>
      languageCode == 'ar' ? 'تم حذف المعرفة بنجاح' : 'Knowledge deleted successfully';
  String get errorAddingKnowledge =>
      languageCode == 'ar' ? 'خطأ في إضافة المعرفة' : 'Error adding knowledge';
  String get errorUpdatingKnowledge =>
      languageCode == 'ar' ? 'خطأ في تحديث المعرفة' : 'Error updating knowledge';
  String get contentRequired =>
      languageCode == 'ar' ? 'المحتوى مطلوب' : 'Content is required';
  String get typeRequired =>
      languageCode == 'ar' ? 'النوع مطلوب' : 'Type is required';

  // Knowledge Details
  String get details => languageCode == 'ar' ? 'التفاصيل' : 'Details';
  String get createdAt => languageCode == 'ar' ? 'تاريخ الإنشاء' : 'Created At';
  String get updatedAt => languageCode == 'ar' ? 'آخر تحديث' : 'Updated At';
  String get deleteConfirmation =>
      languageCode == 'ar' ? 'هل تريد حذف هذه المعرفة؟' : 'Delete this knowledge?';
  String get deleteConfirmationMessage =>
      languageCode == 'ar'
          ? 'لن تتمكن من استرجاعها بعد الحذف'
          : 'You won\'t be able to recover it after deletion';

  // Stats
  String get totalKnowledge =>
      languageCode == 'ar' ? 'إجمالي المعارف' : 'Total Knowledge';
  String get totalIdeas => languageCode == 'ar' ? 'إجمالي الأفكار' : 'Total Ideas';
  String get totalQuotes =>
      languageCode == 'ar' ? 'إجمالي الاقتباسات' : 'Total Quotes';
  String get totalLinks => languageCode == 'ar' ? 'إجمالي الروابط' : 'Total Links';
  String get totalLearnings =>
      languageCode == 'ar' ? 'إجمالي التعلمات' : 'Total Learnings';
}
