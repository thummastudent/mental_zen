import 'package:firebase_analytics/firebase_analytics.dart';
import 'package:flutter/material.dart';
import '../services/messaging_service.dart';
import '../theme/app_theme.dart';
import 'home/home_screen.dart';
import 'history/history_screen.dart';
import 'trends/trends_screen.dart';
import 'settings/settings_screen.dart';

class MainShell extends StatefulWidget {
  const MainShell({super.key});

  @override
  State<MainShell> createState() => _MainShellState();
}

class _MainShellState extends State<MainShell> {
  int _currentIndex = 0;

  @override
  void initState() {
    super.initState();
    MessagingService().setUp();
  }

  static const List<String> _labels = [
    'Home',
    'History',
    'Trends',
    'Settings',
  ];

  final List<Widget> _tabs = const [
    HomeScreen(),
    HistoryScreen(),
    TrendsScreen(),
    SettingsScreen(),
  ];

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Scaffold(
      body: IndexedStack(
        index: _currentIndex,
        children: _tabs,
      ),
      bottomNavigationBar: Container(
        decoration: BoxDecoration(
          color: isDark ? const Color(0xFF1A202C) : Colors.white,
          border: Border(
            top: BorderSide(
              color: isDark ? AppTheme.borderDark : AppTheme.borderLight,
              width: 1,
            ),
          ),
        ),
        child: SafeArea(
          top: false,
          child: SizedBox(
            height: 52,
            child: Row(
              children: List.generate(_labels.length, (index) {
                final selected = _currentIndex == index;
                return Expanded(
                  child: InkWell(
                    onTap: () {
                      setState(() => _currentIndex = index);
                      FirebaseAnalytics.instance
                          .logScreenView(screenName: _labels[index]);
                    },
                    child: Center(
                      child: Text(
                        _labels[index],
                        style: TextStyle(
                          fontSize: 14,
                          fontWeight:
                              selected ? FontWeight.w700 : FontWeight.w500,
                          color: selected
                              ? AppTheme.primaryBlue
                              : (isDark
                                  ? Colors.grey.shade400
                                  : const Color(0xFF475569)),
                        ),
                      ),
                    ),
                  ),
                );
              }),
            ),
          ),
        ),
      ),
    );
  }
}
