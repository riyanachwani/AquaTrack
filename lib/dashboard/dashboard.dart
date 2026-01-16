import 'package:aquatrack/dashboard/history.dart';
import 'package:aquatrack/dashboard/home.dart';
import 'package:aquatrack/dashboard/settings/settings.dart';
import 'package:aquatrack/widgets/app_colors.dart';
import 'package:flutter/material.dart';

class DashboardPage extends StatefulWidget {
  const DashboardPage({super.key, this.initialPage = 0});

  /// 0 Today, 1 Week, 2 You (settings).
  final int initialPage;

  @override
  State<DashboardPage> createState() => _DashboardPageState();
}

class _DashboardPageState extends State<DashboardPage> {
  late int _page = widget.initialPage;

  static const _tabs = ['Today', 'Week', 'You'];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        bottom: false,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            _TabStrip(
              tabs: _tabs,
              selected: _page,
              onSelected: (i) => setState(() => _page = i),
            ),
            Expanded(
              child: IndexedStack(
                index: _page,
                children: const [
                  HomePage(),
                  HistoryPage(),
                  SettingsPage(),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// The screens named in condensed capitals along the top, like labels on
/// a set of measuring jugs, with a water line under the one that is open.
class _TabStrip extends StatelessWidget {
  const _TabStrip(
      {required this.tabs, required this.selected, required this.onSelected});

  final List<String> tabs;
  final int selected;
  final ValueChanged<int> onSelected;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final scheme = Theme.of(context).colorScheme;
    return Padding(
      padding: const EdgeInsets.fromLTRB(12, 6, 12, 0),
      child: Row(
        children: [
          for (var i = 0; i < tabs.length; i++)
            Semantics(
              selected: i == selected,
              button: true,
              child: InkWell(
                onTap: () => onSelected(i),
                borderRadius: BorderRadius.circular(4),
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(10, 8, 10, 0),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        tabs[i].toUpperCase(),
                        style: text.headlineSmall?.copyWith(
                          fontWeight: FontWeight.w700,
                          letterSpacing: 1.5,
                          color: i == selected
                              ? scheme.onSurface
                              : scheme.onSurfaceVariant.withValues(alpha: 0.6),
                        ),
                      ),
                      const SizedBox(height: 6),
                      AnimatedContainer(
                        duration: const Duration(milliseconds: 220),
                        height: 4,
                        width: i == selected ? 28 : 0,
                        decoration: BoxDecoration(
                          color: AppColors.turquoise,
                          borderRadius: BorderRadius.circular(2),
                        ),
                      ),
                      const SizedBox(height: 6),
                    ],
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}
