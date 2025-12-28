import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../viewmodels/settings_viewmodel.dart';
import '../../viewmodels/home_viewmodel.dart';
import '../../utils/app_localizations.dart';

/// شاشة الإعدادات
class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<SettingsViewModel, SettingsState>(
      builder: (context, state) {
        final localizations = AppLocalizations.of(state.languageCode);
        final isRTL = state.languageCode == 'ar';

        return Directionality(
          textDirection: isRTL ? TextDirection.rtl : TextDirection.ltr,
          child: Scaffold(
            appBar: AppBar(
              title: Text(localizations.settings),
            ),
            body: ListView(
              padding: const EdgeInsets.all(16),
              children: [
                // القسم الأول: المظهر واللغة
                _buildSectionTitle(context, 'General', isRTL),
                Card(
                  child: Column(
                    children: [
                      // الثيم
                      ListTile(
                        leading: Icon(
                          state.isDarkTheme ? Icons.dark_mode : Icons.light_mode,
                          color: Theme.of(context).primaryColor,
                        ),
                        title: Text(localizations.changeTheme),
                        subtitle: Text(
                          state.isDarkTheme
                              ? localizations.darkMode
                              : localizations.lightMode,
                        ),
                        trailing: Switch(
                          value: state.isDarkTheme,
                          onChanged: (_) {
                            context.read<SettingsViewModel>().toggleTheme();
                          },
                        ),
                      ),
                      const Divider(height: 1),
                      // اللغة
                      ListTile(
                        leading: Icon(
                          Icons.language,
                          color: Theme.of(context).primaryColor,
                        ),
                        title: Text(localizations.changeLanguage),
                        subtitle: Text(
                          state.languageCode == 'ar'
                              ? localizations.arabic
                              : localizations.english,
                        ),
                        onTap: () => _showLanguageDialog(context, state, localizations),
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 24),

                // القسم الثاني: البيانات
                _buildSectionTitle(context, 'Data & Backup', isRTL),
                Card(
                  child: Column(
                    children: [
                      // نسخ احتياطي
                      ListTile(
                        leading: const Icon(Icons.cloud_upload_outlined, color: Colors.blue),
                        title: Text(isRTL ? 'نسخ احتياطي' : 'Backup Data'),
                        subtitle: Text(isRTL
                            ? 'تصدير بياناتك لحفظها'
                            : 'Export your data to save it'),
                        onTap: () async {
                          try {
                            // إظهار Loading
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(
                                content: Text(isRTL
                                    ? 'جاري إنشاء النسخة الاحتياطية...'
                                    : 'Creating backup...'),
                              ),
                            );
                            
                            await context.read<SettingsViewModel>().createBackup();
                          } catch (e) {
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(
                                content: Text(isRTL
                                    ? 'فشل النسخ الاحتياطي: $e'
                                    : 'Backup failed: $e'),
                                backgroundColor: Colors.red,
                              ),
                            );
                          }
                        },
                      ),
                      const Divider(height: 1),
                      // استعادة
                      ListTile(
                        leading: const Icon(Icons.cloud_download_outlined, color: Colors.green),
                        title: Text(isRTL ? 'استعادة بيانات' : 'Restore Data'),
                        subtitle: Text(isRTL
                            ? 'استيراد بيانات من ملف'
                            : 'Import data from a file'),
                        onTap: () async {
                          _showRestoreConfirmation(context, isRTL);
                        },
                      ),
                    ],
                  ),
                ),
                

              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildSectionTitle(BuildContext context, String title, bool isRTL) {
    // ترجمة بسيطة للعناوين
    String translatedTitle = title;
    if (isRTL) {
      if (title == 'General') translatedTitle = 'عام';
      if (title == 'Data & Backup') translatedTitle = 'البيانات والنسخ الاحتياطي';
      if (title == 'About') translatedTitle = 'حـول';
    }

    return Padding(
      padding: const EdgeInsets.fromLTRB(8, 0, 8, 8),
      child: Text(
        translatedTitle,
        style: Theme.of(context).textTheme.titleSmall?.copyWith(
              color: Theme.of(context).primaryColor,
              fontWeight: FontWeight.bold,
            ),
      ),
    );
  }

  void _showLanguageDialog(
      BuildContext context, SettingsState state, AppLocalizations localizations) {
    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: Text(localizations.changeLanguage),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              RadioListTile<String>(
                title: Text(localizations.arabic),
                value: 'ar',
                groupValue: state.languageCode,
                onChanged: (value) {
                  context.read<SettingsViewModel>().setLanguage(value!);
                  Navigator.pop(context);
                },
              ),
              RadioListTile<String>(
                title: Text(localizations.english),
                value: 'en',
                groupValue: state.languageCode,
                onChanged: (value) {
                  context.read<SettingsViewModel>().setLanguage(value!);
                  Navigator.pop(context);
                },
              ),
            ],
          ),
        );
      },
    );
  }

  void _showRestoreConfirmation(BuildContext context, bool isRTL) {
    showDialog(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: Text(isRTL ? 'تنبيه هام' : 'Warning'),
          content: Text(isRTL
              ? 'استعادة البيانات ستقوم بدمج البيانات الجديدة مع الحالية. هل أنت متأكد؟'
              : 'Restoring data will merge new data with existing ones. Are you sure?'),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext),
              child: Text(isRTL ? 'إلغاء' : 'Cancel'),
            ),
            TextButton(
              onPressed: () async {
                Navigator.pop(dialogContext); // Close dialog
                try {
                  await context.read<SettingsViewModel>().restoreBackup();
                  
                  // تحديث الشاشة الرئيسية بالبيانات الجديدة
                  if (context.mounted) {
                    context.read<HomeViewModel>().loadData();
                    
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text(isRTL
                            ? 'تمت استعادة البيانات بنجاح'
                            : 'Data restored successfully'),
                        backgroundColor: Colors.green,
                      ),
                    );
                  }
                } catch (e) {
                  if (context.mounted) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text(isRTL
                            ? 'فشل الاستعادة: $e'
                            : 'Restore failed: $e'),
                        backgroundColor: Colors.red,
                      ),
                    );
                  }
                }
              },
              child: Text(isRTL ? 'استعادة' : 'Restore'),
            ),
          ],
        );
      },
    );
  }
}
