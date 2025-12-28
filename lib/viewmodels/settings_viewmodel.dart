import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:equatable/equatable.dart';
import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:file_picker/file_picker.dart';
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';
import 'package:universal_io/io.dart';
import 'package:universal_html/html.dart' as html;
import '../services/database_service.dart';
import '../services/settings_service.dart';

/// Settings State
class SettingsState extends Equatable {
  final bool isDarkTheme;
  final String languageCode;

  const SettingsState({
    required this.isDarkTheme,
    required this.languageCode,
  });

  @override
  List<Object?> get props => [isDarkTheme, languageCode];

  SettingsState copyWith({
    bool? isDarkTheme,
    String? languageCode,
  }) {
    return SettingsState(
      isDarkTheme: isDarkTheme ?? this.isDarkTheme,
      languageCode: languageCode ?? this.languageCode,
    );
  }
}

/// Settings ViewModel
class SettingsViewModel extends Cubit<SettingsState> {
  SettingsViewModel()
      : super(SettingsState(
          isDarkTheme: SettingsService.getThemeMode(),
          languageCode: SettingsService.getLanguage(),
        ));

  /// تغيير الثيم
  Future<void> toggleTheme() async {
    final newValue = !state.isDarkTheme;
    await SettingsService.setThemeMode(newValue);
    emit(state.copyWith(isDarkTheme: newValue));
  }

  /// تغيير اللغة
  Future<void> setLanguage(String languageCode) async {
    await SettingsService.setLanguage(languageCode);
    emit(state.copyWith(languageCode: languageCode));
  }

  /// إنشاء نسخة احتياطية
  Future<void> createBackup() async {
    try {
      final jsonString = DatabaseService.exportDatabaseToJson();
      final fileName = 'knowledge_vault_backup_${DateTime.now().millisecondsSinceEpoch}.json';
      
      if (kIsWeb) {
        // Web: تنزيل الملف مباشرة
        final bytes = utf8.encode(jsonString);
        final blob = html.Blob([bytes]);
        final url = html.Url.createObjectUrlFromBlob(blob);
        final anchor = html.AnchorElement(href: url)
          ..setAttribute("download", fileName)
          ..click();
        html.Url.revokeObjectUrl(url);
      } else {
        // Mobile/Desktop: حفظ ومشاركة
        final directory = await getTemporaryDirectory();
        final file = File('${directory.path}/$fileName');
        await file.writeAsString(jsonString);

        await Share.shareXFiles(
          [XFile(file.path)],
          text: 'Knowledge Vault Backup',
        );
      }
    } catch (e) {
      throw Exception('Failed to create backup: $e');
    }
  }

  /// استعادة نسخة احتياطية
  Future<void> restoreBackup() async {
    try {
      final result = await FilePicker.platform.pickFiles(
        type: FileType.custom,
        allowedExtensions: ['json'],
        withData: true, // مهم جداً للويب
      );

      if (result != null) {
        String jsonString;
        
        if (kIsWeb) {
          // Web: القراءة من bytes
          final bytes = result.files.single.bytes;
          if (bytes == null) throw Exception('No data found in file');
          jsonString = utf8.decode(bytes);
        } else {
          // Mobile/Desktop: القراءة من المسار
          if (result.files.single.path != null) {
            final file = File(result.files.single.path!);
            jsonString = await file.readAsString();
          } else {
             throw Exception('File path not found');
          }
        }
        
        await DatabaseService.importDatabaseFromJson(jsonString);
      }
    } catch (e) {
      throw Exception('Failed to restore backup: $e');
    }
  }

  /// تحميل الإعدادات
  void loadSettings() {
    emit(SettingsState(
      isDarkTheme: SettingsService.getThemeMode(),
      languageCode: SettingsService.getLanguage(),
    ));
  }
}
