import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'theme/app_theme.dart';
import 'services/app_provider.dart';
import 'screens/splash_screen.dart';
import 'screens/home_screen.dart';
import 'screens/ai_tools_screen.dart';
import 'screens/analytics_screen.dart';
import 'screens/settings_screen.dart';
import 'screens/chatbot_screen.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(
    ChangeNotifierProvider(
      create: (_) => AppProvider()..init(),
      child: const ResumeBuilderApp(),
    ),
  );
}

class ResumeBuilderApp extends StatelessWidget {
  const ResumeBuilderApp({super.key});

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<AppProvider>();

    return MaterialApp(
      title: 'AI Resume & CV Builder Pro',
      debugShowCheckedModeBanner: false,
      themeMode: provider.isDarkMode ? ThemeMode.dark : ThemeMode.light,
      theme: AppTheme.lightTheme,
      darkTheme: AppTheme.darkTheme,
      home: const SplashScreen(),
    );
  }
}

/// Main shell with bottom navigation
class MainShell extends StatelessWidget {
  const MainShell({super.key});

  static const _screens = [
    HomeScreen(),
    AiToolsScreen(),
    AnalyticsScreen(),
    SettingsScreen(),
  ];

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<AppProvider>();
    final index = provider.currentNavIndex;

    return Scaffold(
      body: IndexedStack(
        index: index,
        children: _screens,
      ),
      bottomNavigationBar: Container(
        decoration: BoxDecoration(
          border: Border(
            top: BorderSide(
              color: Theme.of(context).dividerTheme.color ?? Colors.grey.withAlpha(50),
            ),
          ),
        ),
        child: NavigationBar(
          selectedIndex: index,
          onDestinationSelected: provider.setNavIndex,
          backgroundColor: Theme.of(context).cardTheme.color,
          indicatorColor: AppTheme.accent.withAlpha(30),
          labelBehavior: NavigationDestinationLabelBehavior.alwaysShow,
          height: 65,
          destinations: const [
            NavigationDestination(
              icon: Icon(Icons.home_rounded),
              selectedIcon: Icon(Icons.home_rounded, color: AppTheme.accent),
              label: 'Home',
            ),
            NavigationDestination(
              icon: Icon(Icons.auto_awesome_rounded),
              selectedIcon: Icon(Icons.auto_awesome_rounded, color: AppTheme.accent),
              label: 'AI Tools',
            ),
            NavigationDestination(
              icon: Icon(Icons.analytics_rounded),
              selectedIcon: Icon(Icons.analytics_rounded, color: AppTheme.accent),
              label: 'Analytics',
            ),
            NavigationDestination(
              icon: Icon(Icons.settings_rounded),
              selectedIcon: Icon(Icons.settings_rounded, color: AppTheme.accent),
              label: 'Settings',
            ),
          ],
        ),
      ),
      // Floating AI chatbot button
      floatingActionButton: index == 0
          ? null // Home has its own FAB
          : FloatingActionButton(
              heroTag: 'chatbot',
              mini: true,
              backgroundColor: AppTheme.accent,
              foregroundColor: Colors.white,
              onPressed: () {
                Navigator.of(context).push(
                  MaterialPageRoute(
                    builder: (_) => const ChatbotScreen(),
                  ),
                );
              },
              child: const Icon(Icons.smart_toy_rounded, size: 20),
            ),
    );
  }
}
