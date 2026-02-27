import 'package:flutter/material.dart';
import 'package:aquatrack/dashboard/home.dart';
import 'package:aquatrack/dashboard/settings/settings.dart';
import 'package:aquatrack/dashboard/history.dart';

class DashboardPage extends StatefulWidget {
  const DashboardPage({super.key});

  @override
  State<DashboardPage> createState() => _DashboardPageState();
}

class _DashboardPageState extends State<DashboardPage> {
  int _page = 0; // 0 Home, 1 History, 2 Settings

  static const _tabs = [
    (icon: Icons.water_drop, label: 'Today'),
    (icon: Icons.bar_chart_rounded, label: 'History'),
    (icon: Icons.settings, label: 'Settings'),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: Theme.of(context).brightness == Brightness.dark
                ? [Colors.lightBlueAccent, Colors.white]
                : [Colors.black, Colors.grey[800]!],
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
          ),
        ),
        child: IndexedStack(
          index: _page, // Dynamically update the page view
          children: const [
            HomePage(),
            HistoryPage(),
            SettingsPage(),
          ],
        ),
      ),
      bottomNavigationBar: Padding(
        padding: const EdgeInsets.only(bottom: 0),
        child: BottomAppBar(
          color: Theme.of(context).brightness == Brightness.dark
              ? Colors.white
              : Colors.black,
          elevation: 0,
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: [
              for (var i = 0; i < _tabs.length; i++)
                IconButton(
                  tooltip: _tabs[i].label,
                  onPressed: () => setState(() => _page = i),
                  icon: Container(
                    width: 80,
                    height: 90,
                    decoration: BoxDecoration(
                      color: _page == i ? Colors.blue[800] : Colors.transparent,
                      borderRadius: BorderRadius.circular(50),
                    ),
                    child: Center(
                      child: Icon(
                        _tabs[i].icon,
                        size: 30,
                        color: _page == i ? Colors.white : Colors.grey,
                      ),
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
