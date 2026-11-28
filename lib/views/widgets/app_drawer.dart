import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../viewmodels/settings_viewmodel.dart';
import '../../utils/app_localizations.dart';
import '../screens/settings_screen.dart';

class AppDrawer extends StatelessWidget {
  const AppDrawer({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<SettingsViewModel, SettingsState>(
      builder: (context, state) {
        final localizations = AppLocalizations.of(state.languageCode);
        final isRTL = state.languageCode == 'ar';

        return Drawer(
          child: Column(
            children: [
              // Header
              UserAccountsDrawerHeader(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [
                      Theme.of(context).primaryColor,
                      Theme.of(context).primaryColor.withAlpha(204),
                    ],
                    begin: isRTL ? Alignment.topRight : Alignment.topLeft,
                    end: isRTL ? Alignment.bottomLeft : Alignment.bottomRight,
                  ),
                ),
                accountName: Text(
                  localizations.appName,
                  style: const TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                accountEmail: Text(
                  isRTL ? 'مذكرتك ومعرفتك الشخصية' : 'Your personal notes & knowledge',
                  style: const TextStyle(color: Colors.white70),
                ),
                currentAccountPicture: const CircleAvatar(
                  backgroundColor: Colors.white,
                  child: Icon(Icons.auto_stories, size: 32, color: Colors.blue),
                ),
              ),

              // القائمة
              ListTile(
                leading: const Icon(Icons.home),
                title: Text(localizations.home),
                onTap: () {
                  Navigator.pop(context); // إغلاق الـ Drawer
                },
              ),
              
              const Divider(),
              
              ListTile(
                leading: const Icon(Icons.settings),
                title: Text(localizations.settings),
                onTap: () {
                  Navigator.pop(context); // إغلاق الـ Drawer
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => const SettingsScreen(),
                    ),
                  );
                },
              ),
              
              const Spacer(),
              
              Padding(
                padding: const EdgeInsets.all(16.0),
                child: Text(
                  'v1.0.0',
                  style: TextStyle(
                    color: Theme.of(context).disabledColor,
                    fontSize: 12,
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}
