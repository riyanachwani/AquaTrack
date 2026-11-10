import 'dart:developer';

import 'package:aquatrack/dashboard/listview.dart';
import 'package:aquatrack/dashboard/pour_sheet.dart';
import 'package:aquatrack/models/drink_size.dart';
import 'package:aquatrack/models/item.dart';
import 'package:aquatrack/models/user_profile.dart';
import 'package:aquatrack/services/hydration_repository.dart';
import 'package:aquatrack/utils/daily_progress.dart';
import 'package:aquatrack/utils/reminder_planner.dart';
import 'package:aquatrack/utils/reminder_settings.dart';
import 'package:aquatrack/widgets/app_colors.dart';
import 'package:aquatrack/widgets/water.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';

/// Today, drawn as the inside of a measuring glass: the screen fills with
/// water as drinks are logged, with millilitre markings up the side and a
/// dashed line at the goal. Containers sit on a shelf below, one tap each.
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

  Future<void> _addDrink(String iconPath, int ml, {DateTime? at}) async {
    final repo = context.read<HydrationRepository>();
    final when = at ?? DateTime.now();
    final pending = Item(
      time: DateFormat('h:mm a').format(when),
      image: iconPath,
      ml: ml.toDouble(),
      loggedAt: when,
    );
    final wasBelowGoal = currentIntake < recommendedIntake;
    // Show it straight away in its place in the day, latest at the top,
    // then save it.
    setState(() => waterRecords = _byTime([pending, ...waterRecords]));
    if (wasBelowGoal && currentIntake >= recommendedIntake) _celebrate();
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

  void _celebrate() {
    final ml = NumberFormat.decimalPattern().format(currentIntake.round());
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(
        backgroundColor: AppColors.sun,
        content: Row(
          children: [
            const Icon(Icons.water_drop_rounded, color: AppColors.ink),
            const SizedBox(width: 12),
            Expanded(
              child: Text('Goal reached. $ml ml today, well done.',
                  style: const TextStyle(
                      color: AppColors.ink, fontWeight: FontWeight.w600)),
            ),
          ],
        ),
      ));
  }

  /// Latest first. Drinks without a time keep their place.
  static List<Item> _byTime(List<Item> items) {
    final sorted = <Item>[];
    for (final item in items) {
      var i = sorted.length;
      final t = item.loggedAt;
      if (t != null) {
        while (i > 0) {
          final prev = sorted[i - 1].loggedAt;
          if (prev == null || !prev.isBefore(t)) break;
          i--;
        }
      }
      sorted.insert(i, item);
    }
    return sorted;
  }

  Future<void> _pourCustom([DrinkSize? start]) async {
    final request = await showPourSheet(context, start: start);
    if (request == null || !mounted) return;
    await _addDrink(request.size.image, request.ml, at: request.at);
  }

  /// Changes the amount or time of a drink: the old record is replaced
  /// by a new one, and put back if the save fails.
  Future<void> _editDrink(Item item) async {
    final request = await showPourSheet(context,
        startMl: item.ml.round(), startAt: item.loggedAt);
    if (request == null || !mounted) return;
    final repo = context.read<HydrationRepository>();
    final when = request.at ?? DateTime.now();
    final updated = Item(
      time: DateFormat('h:mm a').format(when),
      image: request.size.image,
      ml: request.ml.toDouble(),
      loggedAt: when,
    );
    final before = waterRecords;
    setState(() => waterRecords =
        _byTime([updated, ...waterRecords.where((r) => r.id != item.id)]));
    try {
      final saved = await repo.addDrink(updated,
          newTotal: currentIntake, target: recommendedIntake);
      await repo.deleteDrink(item,
          newTotal: currentIntake, target: recommendedIntake);
      if (!mounted) return;
      setState(() => waterRecords = [
            for (final r in waterRecords) identical(r, updated) ? saved : r
          ]);
      _showMessage('Drink updated');
    } catch (e) {
      log("Error updating drink: $e");
      if (!mounted) return;
      setState(() => waterRecords = before);
      _showMessage("Couldn't change that drink. Please try again.");
    }
  }

  String get _greeting {
    final hour = DateTime.now().hour;
    final part = hour < 12
        ? 'Morning'
        : hour < 17
            ? 'Afternoon'
            : 'Evening';
    return _name.isEmpty ? part : '$part, $_name';
  }

  List<PlannedSip> get _plan => ReminderPlanner.plan(
        wakeUpTime: _wakeUpTime,
        bedtime: _bedtime,
        intervalMinutes: _intervalMinutes,
        targetMl: recommendedIntake,
      );

  PlannedSip? get _nextSip => ReminderPlanner.next(_plan, DateTime.now());

  /// What the drink schedule expects by now.
  int get _planMl => ReminderPlanner.expectedBy(_plan, DateTime.now());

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
            onPressed: () =>
                _addDrink(item.image, item.ml.round(), at: item.loggedAt),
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
    return LayoutBuilder(builder: (context, constraints) {
      final heroHeight =
          (constraints.maxHeight - _Shelf.height).clamp(440.0, 720.0);
      return RefreshIndicator(
        onRefresh: _load,
        child: ListView(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: EdgeInsets.zero,
          children: [
            SizedBox(
              height: heroHeight,
              child: _Glass(
                totalMl: currentIntake,
                goalMl: recommendedIntake,
                percent: currentIntakePercentage,
                greeting: _greeting,
                nextSip: _nextSip,
                planMl: _planMl,
              ),
            ),
            _Shelf(
              onPour: (size) => _addDrink(size.image, size.ml),
              onCustom: _pourCustom,
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(24, 28, 24, 12),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Expanded(child: Text("TODAY'S LOG", style: text.labelMedium)),
                  if (waterRecords.isNotEmpty)
                    Text(
                        '${waterRecords.length} '
                        '${waterRecords.length == 1 ? 'drink' : 'drinks'}',
                        style: text.labelMedium
                            ?.copyWith(color: scheme.onSurfaceVariant)),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 40),
              child: ItemListView(
                  items: waterRecords,
                  onDelete: _deleteDrink,
                  onEdit: _editDrink),
            ),
          ],
        ),
      );
    });
  }
}

/// The glass that fills as the day goes on.
class _Glass extends StatelessWidget {
  const _Glass({
    required this.totalMl,
    required this.goalMl,
    required this.percent,
    required this.greeting,
    required this.nextSip,
    required this.planMl,
  });

  final double totalMl;
  final double goalMl;
  final int percent;
  final String greeting;
  final PlannedSip? nextSip;
  final int planMl;

  @override
  Widget build(BuildContext context) {
    // Leave headroom above the goal, and keep room when the goal is passed.
    final topMl =
        [goalMl * 1.2, totalMl * 1.08, 1000.0].reduce((a, b) => a > b ? a : b);
    return WaterScene(
      level: totalMl / topMl,
      builder: (context, wet) => _GlassContent(
        wet: wet,
        totalMl: totalMl,
        goalMl: goalMl,
        topMl: topMl,
        percent: percent,
        greeting: greeting,
        nextSip: nextSip,
        planMl: planMl,
      ),
    );
  }
}

class _GlassContent extends StatelessWidget {
  String _pace(NumberFormat ml) {
    final behind = planMl - totalMl.round();
    // A sip's worth either way still counts as keeping up.
    if (behind < 50) return 'on schedule';
    return '${ml.format(behind)} ml behind schedule';
  }

  const _GlassContent({
    required this.wet,
    required this.totalMl,
    required this.goalMl,
    required this.topMl,
    required this.percent,
    required this.greeting,
    required this.nextSip,
    required this.planMl,
  });

  final bool wet;
  final double totalMl;
  final double goalMl;
  final double topMl;
  final int percent;
  final String greeting;
  final PlannedSip? nextSip;

  /// What the drink schedule expects by now.
  final int planMl;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final scheme = Theme.of(context).colorScheme;
    final strong = wet ? Colors.white : scheme.onSurface;
    final soft = wet ? Colors.white : scheme.onSurfaceVariant;
    // White on the bright top of the water needs a soft dark edge to read.
    final edge = wet
        ? [
            Shadow(
                color: AppColors.lagoonDeep.withValues(alpha: 0.7),
                blurRadius: 6),
          ]
        : null;
    final ml = NumberFormat.decimalPattern();
    final remaining = DailyProgress.remaining(totalMl, goalMl);
    final goalMet = remaining == 0 && totalMl > 0;
    return LayoutBuilder(builder: (context, box) {
      final goalY = box.maxHeight * (1 - goalMl / topMl);
      return Stack(
        children: [
          Positioned(
            right: 0,
            top: 0,
            bottom: 0,
            width: 80,
            child: GraduationScale(
              topMl: topMl,
              goalMl: goalMl,
              drawGoal: false,
              minorMl: topMl > 4000 ? 250 : 100,
              majorMl: topMl > 4000 ? 1000 : 500,
              color: soft.withValues(alpha: wet ? 0.7 : 0.55),
              alignRight: true,
              label: (v) => ml.format(v.round()),
            ),
          ),
          // Where the schedule says the water should be by now.
          if (!goalMet && planMl > 0)
            Positioned(
              left: 0,
              top: box.maxHeight * (1 - planMl / topMl) - 1.5,
              width: 16,
              height: 3,
              child: const ColoredBox(color: AppColors.sun),
            ),
          // The goal, as a dashed line across the glass.
          Positioned(
            left: 0,
            right: 0,
            top: goalY - 1,
            height: 2,
            child: CustomPaint(painter: _DashPainter(strong)),
          ),
          Positioned(
            left: 24,
            top: goalY - 26,
            child: Text('GOAL  ${ml.format(goalMl.round())} ML',
                style:
                    text.labelMedium?.copyWith(color: strong, shadows: edge)),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(24, 12, 96, 0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                    DateFormat('EEEE d MMMM')
                        .format(DateTime.now())
                        .toUpperCase(),
                    style:
                        text.labelMedium?.copyWith(color: soft, shadows: edge)),
                const SizedBox(height: 2),
                Text(greeting,
                    style: text.titleLarge
                        ?.copyWith(color: strong, shadows: edge)),
                SizedBox(height: box.maxHeight * 0.12),
                FittedBox(
                  fit: BoxFit.scaleDown,
                  alignment: Alignment.centerLeft,
                  child: Text(ml.format(totalMl.round()),
                      style: text.displayLarge?.copyWith(
                          color: strong, fontSize: 128, shadows: edge)),
                ),
                Text('ML OF ${ml.format(goalMl.round())}  ·  $percent%',
                    style: text.labelLarge
                        ?.copyWith(color: strong, shadows: edge)),
                const SizedBox(height: 10),
                Text(
                  goalMet
                      ? "Goal reached. Anything more is a bonus."
                      : '${ml.format(remaining)} ml to go, ${_pace(ml)}',
                  style: text.bodyLarge?.copyWith(color: soft, shadows: edge),
                ),
                if (!goalMet && nextSip != null) ...[
                  const SizedBox(height: 4),
                  Text(
                      'Next sip around ${nextSip!.label}, '
                      'about ${nextSip!.ml} ml',
                      style: text.bodyMedium
                          ?.copyWith(color: soft, shadows: edge)),
                ],
              ],
            ),
          ),
        ],
      );
    });
  }
}

class _DashPainter extends CustomPainter {
  _DashPainter(this.color);

  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color.withValues(alpha: 0.6)
      ..strokeWidth = size.height;
    for (var x = 0.0; x < size.width; x += 14) {
      canvas.drawLine(
          Offset(x, size.height / 2), Offset(x + 7, size.height / 2), paint);
    }
  }

  @override
  bool shouldRepaint(covariant _DashPainter old) => old.color != color;
}

/// The containers to pour from, smallest to largest, one tap each.
class _Shelf extends StatelessWidget {
  const _Shelf({required this.onPour, required this.onCustom});

  static const height = 172.0;

  final ValueChanged<DrinkSize> onPour;

  /// Opens the custom amount sheet, starting from a container when one was
  /// long-pressed.
  final void Function([DrinkSize? start]) onCustom;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final scheme = Theme.of(context).colorScheme;
    return Container(
      height: height,
      decoration: BoxDecoration(
        color: scheme.surfaceContainerLowest,
        border: Border(
            top: BorderSide(color: scheme.onSurface.withValues(alpha: 0.85))),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(24, 4, 12, 0),
            child: Row(
              children: [
                Expanded(
                  child: Text('TAP TO POUR, HOLD TO ADJUST',
                      style: text.labelSmall
                          ?.copyWith(color: scheme.onSurfaceVariant)),
                ),
                TextButton(
                  onPressed: onCustom,
                  child: const Text('Other amount'),
                ),
              ],
            ),
          ),
          Expanded(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 10),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  for (final size in DrinkSize.presets)
                    Expanded(
                        child: _PourButton(
                            size: size,
                            onTap: () => onPour(size),
                            onLongPress: () => onCustom(size))),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _PourButton extends StatelessWidget {
  const _PourButton(
      {required this.size, required this.onTap, required this.onLongPress});

  final DrinkSize size;
  final VoidCallback onTap;
  final VoidCallback onLongPress;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final scheme = Theme.of(context).colorScheme;
    // Bigger containers are drawn taller, so the shelf reads at a glance.
    final h = switch (size.ml) {
      <= 100 => 30.0,
      <= 250 => 36.0,
      <= 500 => 44.0,
      <= 750 => 48.0,
      <= 1000 => 54.0,
      _ => 62.0,
    };
    final w = size.vessel == Vessel.jug ? h * 0.86 : h * 0.68;
    return Semantics(
      button: true,
      label: 'Log ${size.label}, ${size.ml} ml',
      child: InkWell(
        onTap: onTap,
        onLongPress: onLongPress,
        borderRadius: BorderRadius.circular(6),
        child: SizedBox(
          child: Column(
            children: [
              SizedBox(
                height: 64,
                child: Align(
                  alignment: Alignment.bottomCenter,
                  child: VesselGlyph(size.vessel,
                      width: w,
                      height: h,
                      fill: 0.55,
                      color: scheme.onSurface,
                      strokeWidth: 1.8),
                ),
              ),
              const SizedBox(height: 8),
              FittedBox(
                fit: BoxFit.scaleDown,
                child: Text('${size.ml}',
                    style: text.titleLarge?.copyWith(height: 1)),
              ),
              const SizedBox(height: 2),
              FittedBox(
                fit: BoxFit.scaleDown,
                child: Text(size.label.toUpperCase(),
                    maxLines: 1,
                    style: text.labelSmall?.copyWith(
                        color: scheme.onSurfaceVariant, letterSpacing: 0.8)),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
