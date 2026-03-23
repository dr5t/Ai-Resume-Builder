import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'widgets/glass_container.dart';
import 'theme/app_theme.dart';
import 'services/app_provider.dart';
import 'screens/splash_screen.dart';
import 'screens/home_screen.dart';
import 'screens/ai_tools_screen.dart';
import 'screens/analytics_screen.dart';
import 'screens/settings_screen.dart';
import 'screens/chatbot_screen.dart';
import 'screens/admin_screen.dart';
import 'package:firebase_core/firebase_core.dart';
import 'firebase_options.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );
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

class MainShell extends StatelessWidget {
  const MainShell({super.key});

  List<Widget> _getScreens(bool isAdmin) {
    var list = <Widget>[
      const HomeScreen(),
      const AiToolsScreen(),
      const AnalyticsScreen(),
    ];
    if (isAdmin) list.add(const AdminScreen());
    list.add(const SettingsScreen());
    return list;
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<AppProvider>();
    final index = provider.currentNavIndex;
    final isDark = Theme.of(context).brightness == Brightness.dark;

    final isAdmin = provider.currentUserRole != UserRole.user;
    final screens = _getScreens(isAdmin);

    return Scaffold(
      extendBody: true, // Content flows under the transparent bottom nav
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: isDark
                ? [
                    AppTheme.primaryDark,
                    AppTheme.primaryDark.withBlue(40),
                    const Color(0xFF0F0C29),
                  ]
                : [
                    AppTheme.primaryLight,
                    const Color(0xFFE8EBFA),
                    AppTheme.primaryLight,
                  ],
          ),
        ),
        child: IndexedStack(
          index: index,
          children: screens,
        ),
      ),
      bottomNavigationBar: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
          child: GlassContainer(
            borderRadius: BorderRadius.circular(24),
            blur: 20,
            opacity: isDark ? 0.15 : 0.4,
            child: NavigationBar(
              selectedIndex: index,
              onDestinationSelected: provider.setNavIndex,
              backgroundColor: Colors.transparent,
              indicatorColor: AppTheme.accent.withAlpha(isDark ? 50 : 30),
              labelBehavior: NavigationDestinationLabelBehavior.alwaysHide,
              height: 65,
              elevation: 0,
              destinations: [
                const NavigationDestination(
                  icon: Icon(Icons.home_rounded),
                  selectedIcon: Icon(Icons.home_rounded, color: AppTheme.accent),
                  label: 'Home',
                ),
                const NavigationDestination(
                  icon: Icon(Icons.auto_awesome_rounded),
                  selectedIcon: Icon(Icons.auto_awesome_rounded, color: AppTheme.accent),
                  label: 'AI Tools',
                ),
                const NavigationDestination(
                  icon: Icon(Icons.analytics_rounded),
                  selectedIcon: Icon(Icons.analytics_rounded, color: AppTheme.accent),
                  label: 'Analytics',
                ),
                if (isAdmin)
                  const NavigationDestination(
                    icon: Icon(Icons.admin_panel_settings_rounded),
                    selectedIcon: Icon(Icons.admin_panel_settings_rounded, color: AppTheme.accent),
                    label: 'Admin',
                  ),
                const NavigationDestination(
                  icon: Icon(Icons.settings_rounded),
                  selectedIcon: Icon(Icons.settings_rounded, color: AppTheme.accent),
                  label: 'Settings',
                ),
              ],
            ),
          ),
        ),
      ),
      // Floating AI chatbot button
      floatingActionButton: index == 0
          ? null // Home has its own FAB
          : Container(
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(30),
                boxShadow: [
                  BoxShadow(
                    color: AppTheme.accent.withAlpha(100),
                    blurRadius: 20,
                    spreadRadius: 2,
                  ),
                ],
              ),
              child: FloatingActionButton(
                heroTag: 'chatbot_global',
                mini: true,
                backgroundColor: AppTheme.accent,
                foregroundColor: Colors.white,
                onPressed: () {
                  Navigator.of(context).push(
                    PageRouteBuilder(
                      pageBuilder: (c, a1, a2) => const ChatbotScreen(),
                      transitionsBuilder: (c, animation, a2, child) {
                        return SlideTransition(
                          position: Tween<Offset>(
                            begin: const Offset(0, 1),
                            end: Offset.zero,
                          ).animate(CurvedAnimation(
                            parent: animation,
                            curve: Curves.easeOutExpo,
                          )),
                          child: FadeTransition(opacity: animation, child: child),
                        );
                      },
                      transitionDuration: const Duration(milliseconds: 300),
                    ),
                  );
                },
                child: const Icon(Icons.smart_toy_rounded, size: 20),
              ),
            ).animate(onPlay: (c) => c.repeat(reverse: true)).scale(
                begin: const Offset(1, 1),
                end: const Offset(1.05, 1.05),
                duration: 1500.ms,
                curve: Curves.easeInOut,
              ),
    );
  }
}
