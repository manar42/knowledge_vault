import 'package:flutter/material.dart';
import '../../utils/app_localizations.dart';

/// مربع حوار حديث ومرن لإضافة تصنيف جديد
class AddCategoryDialog extends StatefulWidget {
  final AppLocalizations localizations;
  final Function(String name, IconData icon, Color color) onAdd;

  const AddCategoryDialog({
    super.key,
    required this.localizations,
    required this.onAdd,
  });

  @override
  State<AddCategoryDialog> createState() => _AddCategoryDialogState();
}

class _AddCategoryDialogState extends State<AddCategoryDialog> {
  late final TextEditingController _nameController;
  IconData _selectedIcon = Icons.folder_rounded;
  Color _selectedColor = const Color(0xFF2563EB); // Modern Blue
  int _selectedCategoryTab = 0;

  // لوحة ألوان عصرية وجميلة تناسب الثيم الفاتح والداكن
  static const List<Color> _paletteColors = [
    Color(0xFF2563EB), // Blue
    Color(0xFF0284C7), // Sky
    Color(0xFF0D9488), // Teal
    Color(0xFF10B981), // Emerald
    Color(0xFF16A34A), // Green
    Color(0xFF65A30D), // Lime
    Color(0xFFCA8A04), // Yellow
    Color(0xFFEA580C), // Orange
    Color(0xFFE11D48), // Rose
    Color(0xFFDC2626), // Red
    Color(0xFF9333EA), // Purple
    Color(0xFF7C3AED), // Violet
    Color(0xFF4F46E5), // Indigo
    Color(0xFFDB2777), // Pink
    Color(0xFF059669), // Mint
    Color(0xFF0891B2), // Cyan
    Color(0xFF475569), // Slate
    Color(0xFF78350F), // Warm Brown
  ];

  // أيقونات مصنفة حسب الاستخدام لسهولة الاختيار
  static final List<({String labelAr, String labelEn, List<IconData> icons})> _iconSections = [
    (
      labelAr: 'الأكثر استخداماً',
      labelEn: 'Popular',
      icons: [
        Icons.folder_rounded,
        Icons.star_rounded,
        Icons.bookmark_rounded,
        Icons.lightbulb_rounded,
        Icons.favorite_rounded,
        Icons.flag_rounded,
        Icons.label_rounded,
        Icons.checklist_rounded,
      ],
    ),
    (
      labelAr: 'دراسة وتعلّم',
      labelEn: 'Study & Work',
      icons: [
        Icons.menu_book_rounded,
        Icons.school_rounded,
        Icons.work_rounded,
        Icons.laptop_chromebook_rounded,
        Icons.code_rounded,
        Icons.terminal_rounded,
        Icons.architecture_rounded,
        Icons.science_rounded,
        Icons.psychology_rounded,
        Icons.calculate_rounded,
        Icons.history_edu_rounded,
        Icons.draw_rounded,
      ],
    ),
    (
      labelAr: 'دين وروحانيات',
      labelEn: 'Faith & Soul',
      icons: [
        Icons.auto_stories_rounded,
        Icons.mosque_rounded,
        Icons.nights_stay_rounded,
        Icons.volunteer_activism_rounded,
        Icons.wb_sunny_rounded,
        Icons.spa_rounded,
        Icons.self_improvement_rounded,
        Icons.clean_hands_rounded,
      ],
    ),
    (
      labelAr: 'حياة ويوميات',
      labelEn: 'Lifestyle',
      icons: [
        Icons.home_rounded,
        Icons.family_restroom_rounded,
        Icons.fitness_center_rounded,
        Icons.directions_run_rounded,
        Icons.restaurant_rounded,
        Icons.coffee_rounded,
        Icons.shopping_bag_rounded,
        Icons.account_balance_wallet_rounded,
        Icons.payments_rounded,
        Icons.savings_rounded,
        Icons.health_and_safety_rounded,
        Icons.medical_services_rounded,
        Icons.flight_takeoff_rounded,
        Icons.explore_rounded,
        Icons.pets_rounded,
        Icons.palette_rounded,
        Icons.music_note_rounded,
        Icons.sports_esports_rounded,
        Icons.camera_alt_rounded,
        Icons.videocam_rounded,
      ],
    ),
  ];

  @override
  void initState() {
    super.initState();
    _nameController = TextEditingController();
  }

  @override
  void dispose() {
    _nameController.dispose();
    super.dispose();
  }

  void _submit() {
    final text = _nameController.text.trim();
    if (text.isEmpty) return;
    widget.onAdd(text, _selectedIcon, _selectedColor);
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final isAr = widget.localizations.languageCode == 'ar';

    return Dialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      insetPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 24),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 440, maxHeight: 650),
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // العنوان
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: _selectedColor.withAlpha(isDark ? 50 : 30),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Icon(_selectedIcon, color: _selectedColor, size: 22),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      widget.localizations.addCategory,
                      style: theme.textTheme.titleLarge?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                  IconButton(
                    icon: const Icon(Icons.close, size: 20),
                    onPressed: () => Navigator.pop(context),
                  ),
                ],
              ),
              const SizedBox(height: 16),

              // كارت المعاينة الحية
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                decoration: BoxDecoration(
                  color: isDark ? Colors.grey.shade900 : Colors.grey.shade100,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(
                    color: _selectedColor.withAlpha(80),
                    width: 1.5,
                  ),
                ),
                child: Row(
                  children: [
                    Text(
                      '${widget.localizations.preview}:',
                      style: theme.textTheme.bodySmall?.copyWith(color: Colors.grey),
                    ),
                    const SizedBox(width: 12),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                      decoration: BoxDecoration(
                        color: _selectedColor.withAlpha(isDark ? 60 : 35),
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(color: _selectedColor, width: 1.5),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(_selectedIcon, size: 16, color: _selectedColor),
                          const SizedBox(width: 6),
                          ValueListenableBuilder<TextEditingValue>(
                            valueListenable: _nameController,
                            builder: (context, val, _) {
                              final text = val.text.trim();
                              return Text(
                                text.isEmpty ? widget.localizations.name : text,
                                style: TextStyle(
                                  color: _selectedColor,
                                  fontWeight: FontWeight.bold,
                                  fontSize: 13,
                                ),
                              );
                            },
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),

              // حقل اسم التصنيف
              TextField(
                controller: _nameController,
                autofocus: true,
                textInputAction: TextInputAction.done,
                onSubmitted: (_) => _submit(),
                decoration: InputDecoration(
                  labelText: widget.localizations.name,
                  hintText: widget.localizations.categoryNameHint,
                  prefixIcon: Icon(Icons.title_rounded, color: _selectedColor),
                  filled: true,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                  contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                ),
              ),
              const SizedBox(height: 16),

              // محتوى التمرير لاختيار اللون والأيقونة
              Expanded(
                child: SingleChildScrollView(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // قسم الألوان
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            widget.localizations.chooseColor,
                            style: theme.textTheme.titleSmall?.copyWith(fontWeight: FontWeight.bold),
                          ),
                          Container(
                            width: 20,
                            height: 20,
                            decoration: BoxDecoration(
                              color: _selectedColor,
                              shape: BoxShape.circle,
                              boxShadow: [
                                BoxShadow(
                                  color: _selectedColor.withAlpha(100),
                                  blurRadius: 4,
                                  spreadRadius: 1,
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),

                      // شبكة دوائر الألوان
                      Wrap(
                        spacing: 8,
                        runSpacing: 8,
                        children: _paletteColors.map((color) {
                          final isSelected = _selectedColor.value == color.value;
                          return InkWell(
                            onTap: () => setState(() => _selectedColor = color),
                            borderRadius: BorderRadius.circular(20),
                            child: AnimatedContainer(
                              duration: const Duration(milliseconds: 150),
                              width: 34,
                              height: 34,
                              decoration: BoxDecoration(
                                color: color,
                                shape: BoxShape.circle,
                                border: Border.all(
                                  color: isSelected ? Colors.white : Colors.transparent,
                                  width: 2.5,
                                ),
                                boxShadow: isSelected
                                    ? [
                                        BoxShadow(
                                          color: color.withAlpha(160),
                                          blurRadius: 6,
                                          spreadRadius: 2,
                                        ),
                                      ]
                                    : null,
                              ),
                              child: isSelected
                                  ? const Icon(Icons.check, size: 18, color: Colors.white)
                                  : null,
                            ),
                          );
                        }).toList(),
                      ),
                      const SizedBox(height: 20),

                      // قسم الأيقونات
                      Text(
                        widget.localizations.chooseIcon,
                        style: theme.textTheme.titleSmall?.copyWith(fontWeight: FontWeight.bold),
                      ),
                      const SizedBox(height: 8),

                      // أزرار تصفية أقسام الأيقونات
                      SingleChildScrollView(
                        scrollDirection: Axis.horizontal,
                        child: Row(
                          children: List.generate(_iconSections.length, (index) {
                            final isTabSelected = _selectedCategoryTab == index;
                            final section = _iconSections[index];
                            final title = isAr ? section.labelAr : section.labelEn;
                            return Padding(
                              padding: const EdgeInsets.only(left: 6, right: 6),
                              child: ChoiceChip(
                                label: Text(title, style: const TextStyle(fontSize: 12)),
                                selected: isTabSelected,
                                selectedColor: _selectedColor.withAlpha(isDark ? 80 : 40),
                                onSelected: (val) {
                                  if (val) setState(() => _selectedCategoryTab = index);
                                },
                              ),
                            );
                          }),
                        ),
                      ),
                      const SizedBox(height: 12),

                      // شبكة أيقونات القسم الحالي
                      GridView.builder(
                        shrinkWrap: true,
                        physics: const NeverScrollableScrollPhysics(),
                        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                          crossAxisCount: 6,
                          mainAxisSpacing: 8,
                          crossAxisSpacing: 8,
                        ),
                        itemCount: _iconSections[_selectedCategoryTab].icons.length,
                        itemBuilder: (context, index) {
                          final icon = _iconSections[_selectedCategoryTab].icons[index];
                          final isSelected = _selectedIcon.codePoint == icon.codePoint;

                          return InkWell(
                            onTap: () => setState(() => _selectedIcon = icon),
                            borderRadius: BorderRadius.circular(10),
                            child: AnimatedContainer(
                              duration: const Duration(milliseconds: 150),
                              decoration: BoxDecoration(
                                color: isSelected
                                    ? _selectedColor
                                    : (isDark ? Colors.grey.shade800 : Colors.grey.shade200),
                                borderRadius: BorderRadius.circular(10),
                                border: isSelected
                                    ? Border.all(color: Colors.white, width: 2)
                                    : null,
                              ),
                              child: Icon(
                                icon,
                                size: 22,
                                color: isSelected
                                    ? Colors.white
                                    : (isDark ? Colors.grey.shade300 : Colors.grey.shade800),
                              ),
                            ),
                          );
                        },
                      ),
                    ],
                  ),
                ),
              ),

              const SizedBox(height: 16),

              // أزرار الحفظ والإلغاء
              Row(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  TextButton(
                    onPressed: () => Navigator.pop(context),
                    child: Text(widget.localizations.cancel),
                  ),
                  const SizedBox(width: 8),
                  ElevatedButton.icon(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: _selectedColor,
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(10),
                      ),
                    ),
                    onPressed: _submit,
                    icon: const Icon(Icons.add, size: 18),
                    label: Text(widget.localizations.add),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
