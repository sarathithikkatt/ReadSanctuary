import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'core/theme/app_theme.dart';
import 'data/services/revenuecat_service.dart';
import 'presentation/screens/bookshelf/bookshelf_screen.dart';
import 'presentation/screens/settings_backup/settings_backup_screen.dart';
import 'presentation/screens/stats/stats_screen.dart';

/// Root application widget configuring navigation tabs, state persistence, and Material 3 theme.
class ReadSanctuaryApp extends ConsumerStatefulWidget {
  const ReadSanctuaryApp({super.key});

  @override
  ConsumerState<ReadSanctuaryApp> createState() => _ReadSanctuaryAppState();
}

class _ReadSanctuaryAppState extends ConsumerState<ReadSanctuaryApp> {
  int _currentIndex = 0;

  @override
  void initState() {
    super.initState();
    Future.microtask(
      () => ref.read(isProUserProvider.notifier).initializeFromEnvironment(),
    );
  }

  static const _screens = [
    BookshelfScreen(),
    StatsScreen(),
    SettingsBackupScreen(),
  ];

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'ReadSanctuary',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.lightTheme,
      home: Scaffold(
        body: IndexedStack(
          index: _currentIndex,
          children: _screens,
        ),
        bottomNavigationBar: NavigationBar(
          selectedIndex: _currentIndex,
          onDestinationSelected: (index) =>
              setState(() => _currentIndex = index),
          destinations: const [
            NavigationDestination(
              icon: Icon(Icons.shelves),
              label: 'Bookshelf',
            ),
            NavigationDestination(
              icon: Icon(Icons.bar_chart),
              label: 'Stats',
            ),
            NavigationDestination(
              icon: Icon(Icons.settings),
              label: 'Backup & Pro',
            ),
          ],
        ),
      ),
    );
  }
}
