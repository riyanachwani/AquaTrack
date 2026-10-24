import 'package:aquatrack/dashboard/history.dart';
import 'package:aquatrack/dashboard/home.dart';
import 'package:aquatrack/dashboard/settings/settings.dart';
import 'package:flutter/material.dart';

class DashboardPage extends StatefulWidget {
  const DashboardPage({super.key, this.initialPage = 0});

  /// 0 Today, 1 History, 2 Settings.
  final int initialPage;

  @override
  State<DashboardPage> createState() => _DashboardPageState();
}

class _DashboardPageState extends State<DashboardPage> {
  late int _page = widget.initialPage;

  static const _tabs = [
    (
      icon: Icons.water_drop_outlined,
      selected: Icons.water_drop_rounded,
      label: 'Today'
    ),
    (
      icon: Icons.insights_outlined,
      selected: Icons.insights_rounded,
      label: 'History'
    ),
    (
      icon: Icons.tune_outlined,
      selected: Icons.tune_rounded,
      label: 'Settings'
    ),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        bottom: false,
        child: IndexedStack(
          index: _page,
          children: const [
            HomePage(),
            HistoryPage(),
            SettingsPage(),
          ],
        ),
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _page,
        onDestinationSelected: (i) => setState(() => _page = i),
        destinations: [
          for (final t in _tabs)
            NavigationDestination(
              icon: Icon(t.icon),
              selectedIcon: Icon(t.selected),
              label: t.label,
            ),
        ],
      ),
    );
  }
}
