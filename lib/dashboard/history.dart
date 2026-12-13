import 'dart:developer';

import 'package:aquatrack/models/daily_total.dart';
import 'package:aquatrack/services/hydration_repository.dart';
import 'package:aquatrack/utils/daily_progress.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';

/// The last seven days at a glance: a bar per day against the goal, plus the
/// weekly average, best day and current streak.
class HistoryPage extends StatefulWidget {
  const HistoryPage({super.key});

  @override
  State<HistoryPage> createState() => _HistoryPageState();
}

class _HistoryPageState extends State<HistoryPage> {
  List<DailyTotal> _days = [];
  double _target = 2000;
  bool _loading = true;
  bool _failed = false;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final repo = context.read<HydrationRepository>();
    setState(() {
      _loading = true;
      _failed = false;
    });
    try {
      final profile = await repo.loadProfile();
      final items = await repo.loadRecent(days: 7);
      if (!mounted) return;
      setState(() {
        _target = profile.targetIntake;
        _days = DailyProgress.groupByDay(items, now: DateTime.now());
        _loading = false;
      });
    } catch (e) {
      log('Error loading history: $e');
      if (mounted) {
        setState(() {
          _loading = false;
          _failed = true;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_loading) return const Center(child: CircularProgressIndicator());
    if (_failed) {
      return Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text("Couldn't load your history."),
            const SizedBox(height: 12),
            FilledButton(onPressed: _load, child: const Text('Try again')),
          ],
        ),
      );
    }

    final theme = Theme.of(context);
    final logged = _days.where((d) => d.totalMl > 0).toList();
    final double average = logged.isEmpty
        ? 0
        : logged.fold<double>(0, (sum, d) => sum + d.totalMl) / logged.length;
    final best = logged.isEmpty
        ? null
        : logged.reduce((a, b) => a.totalMl >= b.totalMl ? a : b);
    final goalDays = _days.where((d) => d.totalMl >= _target).length;
    final streak = DailyProgress.streak(_days, _target);

    return RefreshIndicator(
      onRefresh: _load,
      child: ListView(
        padding: const EdgeInsets.fromLTRB(20, 16, 20, 24),
        children: [
          Text('This week', style: theme.textTheme.headlineMedium),
          const SizedBox(height: 4),
          Text('Goal met on $goalDays of 7 days',
              style: theme.textTheme.bodyLarge
                  ?.copyWith(color: theme.colorScheme.onSurfaceVariant)),
          const SizedBox(height: 24),
          _WeekChart(days: _days, target: _target),
          const SizedBox(height: 24),
          Row(
            children: [
              _StatTile(
                  label: 'Daily average',
                  value:
                      '${NumberFormat.decimalPattern().format(average.round())} ml',
                  icon: Icons.water_drop_outlined,
                  color: theme.colorScheme.primary),
              const SizedBox(width: 12),
              _StatTile(
                  label: 'Streak',
                  value: '$streak ${streak == 1 ? 'day' : 'days'}',
                  icon: Icons.local_fire_department_outlined,
                  color: theme.colorScheme.secondary),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              _StatTile(
                  label: 'Best day',
                  value:
                      best == null ? '-' : DateFormat('EEE').format(best.day),
                  icon: Icons.emoji_events_outlined,
                  color: theme.colorScheme.tertiary),
              const SizedBox(width: 12),
              _StatTile(
                  label: 'Drinks logged',
                  value:
                      '${_days.fold<int>(0, (sum, d) => sum + d.drinkCount)}',
                  icon: Icons.local_drink_outlined,
                  color: theme.colorScheme.primary),
            ],
          ),
        ],
      ),
    );
  }
}

class _WeekChart extends StatelessWidget {
  final List<DailyTotal> days;
  final double target;

  const _WeekChart({required this.days, required this.target});

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final maxValue =
        days.fold<double>(target, (m, d) => d.totalMl > m ? d.totalMl : m);
    const chartHeight = 180.0;
    return Container(
      padding: const EdgeInsets.fromLTRB(16, 20, 16, 12),
      decoration: BoxDecoration(
        color: scheme.surfaceContainerLowest,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: scheme.outlineVariant),
      ),
      child: Column(
        children: [
          Row(
            children: [
              _Legend(color: scheme.primary, label: 'Goal met'),
              const SizedBox(width: 16),
              _Legend(
                  color: scheme.primary.withValues(alpha: 0.35),
                  label: 'Under goal'),
              const Spacer(),
              _Legend(color: scheme.tertiary, label: 'Goal', line: true),
            ],
          ),
          const SizedBox(height: 16),
          SizedBox(
            height: chartHeight,
            child: Stack(
              children: [
                // Goal line
                Positioned(
                  left: 0,
                  right: 0,
                  bottom: chartHeight * (target / maxValue) - 1,
                  child: Container(height: 2, color: scheme.tertiary),
                ),
                Row(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    for (final day in days)
                      Expanded(
                        child: Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 6),
                          child: AnimatedContainer(
                            duration: const Duration(milliseconds: 400),
                            height: day.totalMl <= 0
                                ? 6
                                : chartHeight * (day.totalMl / maxValue),
                            decoration: BoxDecoration(
                              color: day.totalMl >= target
                                  ? scheme.primary
                                  : scheme.primary.withValues(alpha: 0.35),
                              borderRadius: BorderRadius.circular(10),
                            ),
                          ),
                        ),
                      ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              for (final day in days)
                Expanded(
                  child: Text(
                    DateFormat('E').format(day.day).substring(0, 1),
                    textAlign: TextAlign.center,
                    style: Theme.of(context).textTheme.labelMedium?.copyWith(
                        color: DailyProgress.isSameDay(day.day, DateTime.now())
                            ? scheme.secondary
                            : scheme.onSurfaceVariant),
                  ),
                ),
            ],
          ),
        ],
      ),
    );
  }
}

class _StatTile extends StatelessWidget {
  final String label;
  final String value;
  final IconData icon;
  final Color color;

  const _StatTile(
      {required this.label,
      required this.value,
      required this.icon,
      required this.color});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Expanded(
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: theme.colorScheme.surfaceContainerLowest,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: theme.colorScheme.outlineVariant),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              width: 36,
              height: 36,
              decoration: BoxDecoration(
                color: color.withValues(alpha: 0.14),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(icon, size: 20, color: color),
            ),
            const SizedBox(height: 12),
            Text(value, style: theme.textTheme.titleLarge),
            Text(label,
                style: theme.textTheme.bodySmall
                    ?.copyWith(color: theme.colorScheme.onSurfaceVariant)),
          ],
        ),
      ),
    );
  }
}

class _Legend extends StatelessWidget {
  const _Legend({required this.color, required this.label, this.line = false});

  final Color color;
  final String label;
  final bool line;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: line ? 14 : 10,
          height: line ? 3 : 10,
          decoration: BoxDecoration(
            color: color,
            borderRadius: BorderRadius.circular(3),
          ),
        ),
        const SizedBox(width: 6),
        Text(label,
            style: Theme.of(context).textTheme.bodySmall?.copyWith(
                color: Theme.of(context).colorScheme.onSurfaceVariant)),
      ],
    );
  }
}
