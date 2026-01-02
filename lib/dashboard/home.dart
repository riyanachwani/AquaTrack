import 'dart:developer';

import 'package:aquatrack/dashboard/listview.dart';
import 'package:aquatrack/models/drink_size.dart';
import 'package:aquatrack/models/item.dart';
import 'package:aquatrack/models/user_profile.dart';
import 'package:aquatrack/services/hydration_repository.dart';
import 'package:aquatrack/utils/daily_progress.dart';
import 'package:aquatrack/utils/reminder_planner.dart';
import 'package:aquatrack/utils/reminder_settings.dart';
import 'package:aquatrack/widgets/app_colors.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import 'package:wave/config.dart';
import 'package:wave/wave.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  double recommendedIntake = UserProfile.defaultTargetMl;
  List<Item> waterRecords = []; // Today's drinks, newest first
  bool _loading = true;
  String _name = '';
  String _wakeUpTime = UserProfile.defaultWakeUpTime;
  String _bedtime = UserProfile.defaultBedtime;
  int _intervalMinutes = ReminderSettings.defaultInterval;

  double get currentIntake => DailyProgress.total(waterRecords);
  int get currentIntakePercentage =>
      DailyProgress.percent(currentIntake, recommendedIntake);

  @override
  void initState() {
    super.initState();
    _load();
  }

  /// Loads the goal and today's drinks. Today's total is worked out from the
  /// drinks logged since midnight, so a new day always starts at zero, even
  /// if the app was left open overnight.
  Future<void> _load() async {
    final repo = context.read<HydrationRepository>();
    try {
      final profile = await repo.loadProfile();
      final records = await repo.loadToday();
      final interval = await ReminderSettings.loadInterval();
      if (!mounted) return;
      setState(() {
        recommendedIntake = profile.targetIntake;
        _name = profile.name.trim().split(' ').first;
        _wakeUpTime = profile.wakeUpTime;
        _bedtime = profile.bedtime;
        _intervalMinutes = interval;
        waterRecords = records;
        _loading = false;
      });
    } catch (e) {
      log("Error loading today's water intake: $e");
      if (!mounted) return;
      setState(() => _loading = false);
      _showMessage("Couldn't load today's drinks. Pull down to try again.");
    }
  }

  void _showMessage(String message) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message)));
  }

  Future<void> _addDrink(String iconPath, int ml) async {
    final repo = context.read<HydrationRepository>();
    final now = DateTime.now();
    final pending = Item(
      time: DateFormat('h:mm a').format(now),
      image: iconPath,
      ml: ml.toDouble(),
      loggedAt: now,
    );
    // Show it straight away, newest at the top, then save it.
    setState(() => waterRecords = [pending, ...waterRecords]);
    try {
      final saved = await repo.addDrink(pending,
          newTotal: currentIntake, target: recommendedIntake);
      if (!mounted) return;
      setState(() {
        waterRecords = [
          for (final r in waterRecords) identical(r, pending) ? saved : r
        ];
      });
    } catch (e) {
      log("Error saving drink: $e");
      if (!mounted) return;
      setState(() => waterRecords =
          waterRecords.where((r) => !identical(r, pending)).toList());
      _showMessage("Couldn't save that drink. Please try again.");
    }
  }

  String get _greeting {
    final hour = DateTime.now().hour;
    final part = hour < 12
        ? 'Good morning'
        : hour < 17
            ? 'Good afternoon'
            : 'Good evening';
    return _name.isEmpty ? part : '$part, $_name';
  }

  PlannedSip? get _nextSip => ReminderPlanner.next(
        ReminderPlanner.plan(
          wakeUpTime: _wakeUpTime,
          bedtime: _bedtime,
          intervalMinutes: _intervalMinutes,
          targetMl: recommendedIntake,
        ),
        DateTime.now(),
      );

  /// Removes a drink logged by mistake, with an undo that logs it again.
  Future<void> _deleteDrink(Item item) async {
    final repo = context.read<HydrationRepository>();
    final before = waterRecords;
    setState(() =>
        waterRecords = waterRecords.where((r) => r.id != item.id).toList());
    try {
      await repo.deleteDrink(item,
          newTotal: currentIntake, target: recommendedIntake);
      if (!mounted) return;
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(SnackBar(
          content: Text('Removed ${item.ml.round()} ml'),
          action: SnackBarAction(
            label: 'Undo',
            onPressed: () => _addDrink(item.image, item.ml.round()),
          ),
        ));
    } catch (e) {
      log("Error deleting drink: $e");
      if (!mounted) return;
      setState(() => waterRecords = before);
      _showMessage("Couldn't remove that drink. Please try again.");
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_loading) {
      return const Center(child: CircularProgressIndicator());
    }
    final text = Theme.of(context).textTheme;
    final scheme = Theme.of(context).colorScheme;
    final remaining = DailyProgress.remaining(currentIntake, recommendedIntake);
    final goalMet = remaining == 0;
    final next = _nextSip;
    final ml = NumberFormat.decimalPattern();
    return RefreshIndicator(
      onRefresh: _load,
      child: ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.fromLTRB(20, 16, 20, 32),
        children: [
          Text(DateFormat('EEEE, d MMMM').format(DateTime.now()),
              style: text.labelLarge?.copyWith(color: scheme.onSurfaceVariant)),
          const SizedBox(height: 4),
          Text(_greeting, style: text.headlineMedium),
          const SizedBox(height: 24),
          Center(
            child: _WaterRing(
              percent: currentIntakePercentage,
              caption:
                  goalMet ? 'Goal reached' : '${ml.format(remaining)} ml to go',
            ),
          ),
          const SizedBox(height: 24),
          Row(
            children: [
              _Stat(
                  label: 'Drunk',
                  value: '${ml.format(currentIntake.round())} ml',
                  color: scheme.primary),
              const SizedBox(width: 10),
              _Stat(
                  label: 'Goal',
                  value: '${ml.format(recommendedIntake.round())} ml',
                  color: scheme.tertiary),
              const SizedBox(width: 10),
              _Stat(
                  label: 'Drinks',
                  value: '${waterRecords.length}',
                  color: scheme.secondary),
            ],
          ),
          const SizedBox(height: 16),
          Container(
            padding: const EdgeInsets.fromLTRB(16, 14, 16, 14),
            decoration: BoxDecoration(
              color: goalMet
                  ? scheme.tertiary.withValues(alpha: 0.14)
                  : scheme.primaryContainer,
              borderRadius: BorderRadius.circular(20),
            ),
            child: Row(
              children: [
                Icon(
                    goalMet
                        ? Icons.emoji_events_rounded
                        : Icons.notifications_active_outlined,
                    color: goalMet ? scheme.tertiary : scheme.primary),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    goalMet
                        ? 'You hit today\'s goal. Nice work!'
                        : next == null
                            ? 'No more drinks planned before bedtime.'
                            : 'Next drink around ${next.label}, about ${next.ml} ml',
                    style: text.bodyMedium?.copyWith(
                        color: goalMet
                            ? scheme.onSurface
                            : scheme.onPrimaryContainer),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          FilledButton.icon(
            style: FilledButton.styleFrom(
              backgroundColor: scheme.secondary,
              foregroundColor: scheme.onSecondary,
            ),
            onPressed: () => _openWaterIntakeModal(context),
            icon: const Icon(Icons.add_rounded),
            label: const Text('Add drink'),
          ),
          const SizedBox(height: 28),
          Row(
            children: [
              Expanded(child: Text('Today\'s drinks', style: text.titleLarge)),
              if (waterRecords.isNotEmpty)
                Text('${waterRecords.length} logged',
                    style: text.bodySmall
                        ?.copyWith(color: scheme.onSurfaceVariant)),
            ],
          ),
          const SizedBox(height: 12),
          ItemListView(items: waterRecords, onDelete: _deleteDrink),
          if (waterRecords.isNotEmpty)
            Padding(
              padding: const EdgeInsets.only(top: 4),
              child: Text('Swipe a drink to the left to remove it.',
                  textAlign: TextAlign.center,
                  style:
                      text.bodySmall?.copyWith(color: scheme.onSurfaceVariant)),
            ),
        ],
      ),
    );
  }

  void _openWaterIntakeModal(BuildContext context) {
    showModalBottomSheet(
      context: context,
      builder: (sheetContext) {
        final text = Theme.of(sheetContext).textTheme;
        return SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Add a drink', style: text.titleLarge),
                const SizedBox(height: 16),
                GridView.count(
                  crossAxisCount: 3,
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  mainAxisSpacing: 12,
                  crossAxisSpacing: 12,
                  childAspectRatio: 0.95,
                  children: [
                    for (final size in DrinkSize.presets)
                      _DrinkOption(
                        size: size,
                        onTap: () {
                          Navigator.pop(sheetContext);
                          _addDrink(size.image, size.ml);
                        },
                      ),
                  ],
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}

/// Today's progress as water filling a circle inside a coral ring.
class _WaterRing extends StatelessWidget {
  const _WaterRing({required this.percent, required this.caption});

  final int percent;
  final String caption;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final scheme = Theme.of(context).colorScheme;
    final fill = (percent / 100).clamp(0.0, 1.0);
    return SizedBox(
      width: 260,
      height: 260,
      child: Stack(
        alignment: Alignment.center,
        children: [
          SizedBox.expand(
            child: CircularProgressIndicator(
              value: fill,
              strokeWidth: 12,
              strokeCap: StrokeCap.round,
              color: scheme.secondary,
              backgroundColor: scheme.surfaceContainerHigh,
            ),
          ),
          Container(
            width: 216,
            height: 216,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: scheme.primaryContainer.withValues(alpha: 0.6),
            ),
            child: ClipOval(
              child: Stack(
                children: [
                  if (fill > 0)
                    Positioned.fill(
                      child: WaveWidget(
                        config: CustomConfig(
                          gradients: [
                            [AppColors.turquoise, AppColors.lagoon],
                            [
                              AppColors.waterLight.first
                                  .withValues(alpha: 0.7),
                              AppColors.lagoonDeep,
                            ],
                          ],
                          durations: [3500, 5000],
                          // 1.0 is an empty circle, 0.0 a full one.
                          heightPercentages: [1.02 - fill, 1.05 - fill],
                        ),
                        waveAmplitude: 8,
                        backgroundColor: Colors.transparent,
                        size: const Size(double.infinity, double.infinity),
                      ),
                    ),
                  Center(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text('$percent%',
                            style: text.displayMedium?.copyWith(
                                color: fill > 0.45
                                    ? Colors.white
                                    : scheme.onPrimaryContainer)),
                        Text(caption,
                            style: text.bodyMedium?.copyWith(
                                color: fill > 0.4
                                    ? Colors.white.withValues(alpha: 0.9)
                                    : scheme.onPrimaryContainer)),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _Stat extends StatelessWidget {
  const _Stat({required this.label, required this.value, required this.color});

  final String label;
  final String value;
  final Color color;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final scheme = Theme.of(context).colorScheme;
    return Expanded(
      child: Container(
        padding: const EdgeInsets.fromLTRB(14, 12, 14, 12),
        decoration: BoxDecoration(
          color: scheme.surfaceContainerLowest,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: scheme.outlineVariant),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  width: 8,
                  height: 8,
                  decoration:
                      BoxDecoration(color: color, shape: BoxShape.circle),
                ),
                const SizedBox(width: 6),
                Flexible(
                  child: Text(label,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: text.labelMedium
                          ?.copyWith(color: scheme.onSurfaceVariant)),
                ),
              ],
            ),
            const SizedBox(height: 4),
            FittedBox(
              fit: BoxFit.scaleDown,
              alignment: Alignment.centerLeft,
              child: Text(value, style: text.titleLarge),
            ),
          ],
        ),
      ),
    );
  }
}

class _DrinkOption extends StatelessWidget {
  const _DrinkOption({required this.size, required this.onTap});

  final DrinkSize size;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final scheme = Theme.of(context).colorScheme;
    return Material(
      color: scheme.surfaceContainer,
      borderRadius: BorderRadius.circular(20),
      child: InkWell(
        borderRadius: BorderRadius.circular(20),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(10),
          child: FittedBox(
            fit: BoxFit.scaleDown,
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Image.asset(size.image, width: 40, height: 40),
                const SizedBox(height: 8),
                Text('${size.ml} ml', style: text.titleSmall),
                Text(size.label,
                    style: text.bodySmall
                        ?.copyWith(color: scheme.onSurfaceVariant)),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
