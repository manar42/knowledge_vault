import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'services/database_service.dart';
import 'services/settings_service.dart';
import 'viewmodels/home_viewmodel.dart';
import 'viewmodels/knowledge_form_viewmodel.dart';
import 'viewmodels/knowledge_details_viewmodel.dart';
import 'viewmodels/settings_viewmodel.dart';
import 'views/screens/splash_screen.dart';
import 'utils/app_themes.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // تهيئة قواعد البيانات
  await DatabaseService.init();
  await SettingsService.init();

  // تهيئة بيانات التواريخ
  await initializeDateFormatting();

  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        // Settings ViewModel
        BlocProvider(
          create: (context) => SettingsViewModel(),
        ),
        // Home ViewModel
        BlocProvider(
          create: (context) => HomeViewModel(),
        ),
        // Knowledge Form ViewModel
        BlocProvider(
          create: (context) => KnowledgeFormViewModel(),
        ),
        // Knowledge Details ViewModel
        BlocProvider(
          create: (context) => KnowledgeDetailsViewModel(),
        ),
      ],
      child: BlocBuilder<SettingsViewModel, SettingsState>(
        builder: (context, state) {
          return MaterialApp(
            title: 'مخزن المعرفة',
            debugShowCheckedModeBanner: false,
            
            // الثيم
            theme: AppThemes.lightTheme,
            darkTheme: AppThemes.darkTheme,
            themeMode: state.isDarkTheme ? ThemeMode.dark : ThemeMode.light,
            
            // الشاشة الأولى
            home: const SplashScreen(),
          );
        },
      ),
    );
  }
}
