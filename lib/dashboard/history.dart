import 'dart:developer';

import 'package:aquatrack/models/daily_total.dart';
import 'package:aquatrack/models/drink_size.dart';
import 'package:aquatrack/models/item.dart';
import 'package:aquatrack/services/hydration_repository.dart';
import 'package:aquatrack/utils/daily_progress.dart';
import 'package:aquatrack/widgets/app_colors.dart';
import 'package:aquatrack/widgets/water.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';

/// The last seven days as a rack of test tubes, each filled to that day's
/// total against a dashed goal line, plus the weekly average, streak, best
/// day and number of drinks.
class HistoryPage extends StatefulWidget {
  const HistoryPage({super.key});

  @override
  State<HistoryPage> createState() => _HistoryPageState();
}

class _HistoryPageState extends State<HistoryPage> {
  List<DailyTotal> _days = [];

  /// The last four weeks, oldest first. [_days] is its last seven.
  List<DailyTotal> _month = [];
  List<Item> _items = [];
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
      final items = await repo.loadRecent(days: 28);
      if (!mounted) return;
      setState(() {
        _target = profile.targetIntake;
        _items = items;
        _month = DailyProgress.groupByDay(items, now: DateTime.now(), days: 28);
        _days = _month.sublist(_month.length - 7);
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

  void _showDay(DailyTotal day) {
    final drinks = _items
        .where((i) =>
            i.loggedAt != null && DailyProgress.isSameDay(i.loggedAt!, day.day))
        .toList()
      ..sort((a, b) => b.loggedAt!.compareTo(a.loggedAt!));
    showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      isScrollControlled: true,
      builder: (_) => _DaySheet(day: day, drinks: drinks, target: _target),
    );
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
    final text = theme.textTheme;
    final scheme = theme.colorScheme;
    final logged = _days.where((d) => d.totalMl > 0).toList();
    final double average = logged.isEmpty
        ? 0
        : logged.fold<double>(0, (sum, d) => sum + d.totalMl) / logged.length;
    final best = logged.isEmpty
        ? null
        : logged.reduce((a, b) => a.totalMl >= b.totalMl ? a : b);
    final goalDays = _days.where((d) => d.totalMl >= _target).length;
    final streak = DailyProgress.streak(_month, _target);
    final monthGoalDays = _month.where((d) => d.totalMl >= _target).length;
    final ml = NumberFormat.decimalPattern();

    return RefreshIndicator(
      onRefresh: _load,
      child: ListView(
        padding: const EdgeInsets.fromLTRB(24, 20, 24, 32),
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text('$goalDays', style: text.displayMedium),
              Padding(
                padding: const EdgeInsets.only(left: 6, bottom: 8),
                child: Text('/ 7',
                    style: text.headlineMedium
                        ?.copyWith(color: scheme.onSurfaceVariant)),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.only(bottom: 10),
                  child: Text('DAYS AT GOAL\nTHIS WEEK',
                      style: text.labelMedium
                          ?.copyWith(color: scheme.onSurfaceVariant)),
                ),
              ),
            ],
          ),
          const SizedBox(height: 24),
          Text('LITRES DRUNK EACH DAY',
              style: text.labelSmall?.copyWith(color: scheme.onSurfaceVariant)),
          const SizedBox(height: 12),
          _TubeRack(days: _days, target: _target, onDay: _showDay),
          const SizedBox(height: 10),
          Text('Tap a tube to see that day\'s drinks.',
              style: text.bodySmall?.copyWith(color: scheme.onSurfaceVariant)),
          const SizedBox(height: 32),
          const Divider(),
          IntrinsicHeight(
            child: Row(
              children: [
                _Figure(
                    value: ml.format(average.round()),
                    label: 'ML A DAY ON AVERAGE'),
                const VerticalDivider(width: 1),
                _Figure(
                    value: '$streak',
                    label: streak == 1 ? 'DAY STREAK' : 'DAYS STREAK'),
              ],
            ),
          ),
          const Divider(),
          IntrinsicHeight(
            child: Row(
              children: [
                _Figure(
                    value: best == null
                        ? '-'
                        : DateFormat('EEE').format(best.day).toUpperCase(),
                    label: best == null
                        ? 'BEST DAY'
                        : 'BEST DAY, ${ml.format(best.totalMl.round())} ML'),
                const VerticalDivider(width: 1),
                _Figure(
                    value:
                        '${_days.fold<int>(0, (sum, d) => sum + d.drinkCount)}',
                    label: 'DRINKS LOGGED'),
              ],
            ),
          ),
          const Divider(),
          const SizedBox(height: 32),
          Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Expanded(
                child: Text('LAST FOUR WEEKS',
                    style: text.labelSmall
                        ?.copyWith(color: scheme.onSurfaceVariant)),
              ),
              Text('$monthGoalDays OF 28 AT GOAL',
                  style: text.labelSmall?.copyWith(color: scheme.primary)),
            ],
          ),
          const SizedBox(height: 12),
          _MonthGrid(days: _month, target: _target, onDay: _showDay),
        ],
      ),
    );
  }
}

/// Four weeks as a grid of small wells, each filled as far as that day
/// got towards the goal, with a ring round the days the goal was met.
class _MonthGrid extends StatelessWidget {
  const _MonthGrid(
      {required this.days, required this.target, required this.onDay});

  final List<DailyTotal> days;
  final double target;
  final ValueChanged<DailyTotal> onDay;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final scheme = Theme.of(context).colorScheme;
    final water = AppColors.water(Theme.of(context).brightness);
    final now = DateTime.now();
    final rows = [
      for (var i = 0; i < days.length; i += 7) days.sublist(i, i + 7)
    ];
    return Column(
      children: [
        Row(
          children: [
            for (final d in rows.first)
              Expanded(
                child: Text(DateFormat('E').format(d.day)[0],
                    textAlign: TextAlign.center,
                    style: text.labelSmall
                        ?.copyWith(color: scheme.onSurfaceVariant)),
              ),
          ],
        ),
        const SizedBox(height: 6),
        for (final week in rows)
          Row(
            children: [
              for (final d in week)
                Expanded(
                  child: AspectRatio(
                    aspectRatio: 1,
                    child: Padding(
                      padding: const EdgeInsets.all(3),
                      child: Semantics(
                        button: true,
                        label: '${DateFormat('EEEE d MMMM').format(d.day)}, '
                            '${d.totalMl.round()} ml',
                        child: InkWell(
                          onTap: () => onDay(d),
                          child: ExcludeSemantics(
                            child: CustomPaint(
                              painter: _WellPainter(
                                fill: target <= 0
                                    ? 0
                                    : (d.totalMl / target).clamp(0.0, 1.0),
                                met: d.totalMl >= target,
                                today: DailyProgress.isSameDay(d.day, now),
                                water: water,
                                outline: scheme.outlineVariant,
                                ink: scheme.onSurface,
                              ),
                              child: Center(
                                child: Text('${d.day.day}',
                                    style: text.labelSmall?.copyWith(
                                        letterSpacing: 0,
                                        color: d.totalMl >= target * 0.6
                                            ? AppColors.foam
                                            : scheme.onSurfaceVariant)),
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
            ],
          ),
      ],
    );
  }
}

class _WellPainter extends CustomPainter {
  _WellPainter({
    required this.fill,
    required this.met,
    required this.today,
    required this.water,
    required this.outline,
    required this.ink,
  });

  final double fill;
  final bool met;
  final bool today;
  final List<Color> water;
  final Color outline;
  final Color ink;

  @override
  void paint(Canvas canvas, Size size) {
    final rect = Offset.zero & size;
    final body = RRect.fromRectAndRadius(rect, const Radius.circular(5));
    canvas.save();
    canvas.clipRRect(body);
    if (fill > 0) {
      final top = size.height * (1 - fill);
      canvas.drawRect(
          Rect.fromLTRB(0, top, size.width, size.height),
          Paint()
            ..shader = LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: met
                        ? water
                        : [for (final c in water) c.withValues(alpha: 0.5)])
                .createShader(rect));
    }
    canvas.restore();
    canvas.drawRRect(
        body,
        Paint()
          ..color = today ? ink : outline
          ..style = PaintingStyle.stroke
          ..strokeWidth = today ? 2 : 1);
  }

  @override
  bool shouldRepaint(covariant _WellPainter old) =>
      old.fill != fill || old.met != met || old.today != today;
}

/// A rack of seven test tubes, one per day, each filled to that day's
/// total, with a dashed line across them at the goal.
class _TubeRack extends StatelessWidget {
  const _TubeRack(
      {required this.days, required this.target, required this.onDay});

  final List<DailyTotal> days;
  final double target;
  final ValueChanged<DailyTotal> onDay;

  static const tubeHeight = 230.0;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final scheme = Theme.of(context).colorScheme;
    final top = days.fold<double>(
        target * 1.25, (m, d) => d.totalMl * 1.05 > m ? d.totalMl * 1.05 : m);
    final goalFromBottom = tubeHeight * target / top;
    final now = DateTime.now();
    return Column(
      children: [
        SizedBox(
          height: tubeHeight + 26,
          child: Stack(
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  for (final day in days)
                    Expanded(
                      child: Semantics(
                        button: true,
                        label: '${DateFormat('EEEE').format(day.day)}, '
                            '${day.totalMl.round()} ml',
                        child: InkWell(
                          onTap: () => onDay(day),
                          child: ExcludeSemantics(
                              child: Column(
                            mainAxisAlignment: MainAxisAlignment.end,
                            children: [
                              FittedBox(
                                fit: BoxFit.scaleDown,
                                child: Text(
                                  day.totalMl <= 0
                                      ? '-'
                                      : (day.totalMl / 1000).toStringAsFixed(1),
                                  style: text.titleMedium?.copyWith(
                                    fontFamily: 'Barlow Condensed',
                                    color: day.totalMl >= target
                                        ? scheme.onSurface
                                        : scheme.onSurfaceVariant,
                                  ),
                                ),
                              ),
                              const SizedBox(height: 4),
                              _Tube(
                                height: tubeHeight,
                                fill: (day.totalMl / top).clamp(0.0, 1.0),
                                met: day.totalMl >= target,
                              ),
                            ],
                          )),
                        ),
                      ),
                    ),
                ],
              ),
              Positioned(
                left: 0,
                right: 0,
                bottom: goalFromBottom - 1,
                height: 2,
                child: CustomPaint(painter: _Dashes(scheme.onSurface)),
              ),
              Positioned(
                right: 0,
                bottom: goalFromBottom + 4,
                child: Container(
                  color: scheme.surface,
                  padding: const EdgeInsets.symmetric(horizontal: 4),
                  child: Text('GOAL',
                      style:
                          text.labelSmall?.copyWith(color: scheme.onSurface)),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 10),
        Row(
          children: [
            for (final day in days)
              Expanded(
                child: Text(
                  DailyProgress.isSameDay(day.day, now)
                      ? 'TODAY'
                      : DateFormat('EEE').format(day.day).toUpperCase(),
                  textAlign: TextAlign.center,
                  style: text.labelSmall?.copyWith(
                    letterSpacing: 0.6,
                    color: DailyProgress.isSameDay(day.day, now)
                        ? scheme.primary
                        : scheme.onSurfaceVariant,
                  ),
                ),
              ),
          ],
        ),
      ],
    );
  }
}

class _Tube extends StatelessWidget {
  const _Tube({required this.height, required this.fill, required this.met});

  final double height;
  final double fill;
  final bool met;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final water = AppColors.water(Theme.of(context).brightness);
    return SizedBox(
      width: 30,
      height: height,
      child: CustomPaint(
        painter: _TubePainter(
          fill: fill,
          outline: scheme.onSurface.withValues(alpha: 0.8),
          water: met
              ? water
              : [
                  water.first.withValues(alpha: 0.55),
                  water.last.withValues(alpha: 0.55)
                ],
        ),
      ),
    );
  }
}

class _TubePainter extends CustomPainter {
  _TubePainter(
      {required this.fill, required this.outline, required this.water});

  final double fill;
  final Color outline;
  final List<Color> water;

  @override
  void paint(Canvas canvas, Size size) {
    final r = size.width / 2;
    final tube = Path()
      ..moveTo(0, 0)
      ..lineTo(0, size.height - r)
      ..arcToPoint(Offset(size.width, size.height - r),
          radius: Radius.circular(r), clockwise: false)
      ..lineTo(size.width, 0);
    final inside = Path.from(tube)..close();
    if (fill > 0) {
      canvas.save();
      canvas.clipPath(inside);
      final top = size.height * (1 - fill);
      canvas.drawRect(
        Rect.fromLTRB(0, top, size.width, size.height),
        Paint()
          ..shader = LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: water)
              .createShader(Rect.fromLTRB(0, top, size.width, size.height)),
      );
      canvas.restore();
    }
    canvas.drawPath(
        tube,
        Paint()
          ..color = outline
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.8);
    // A lip at the top of the tube.
    canvas.drawLine(
        const Offset(-3, 0),
        Offset(size.width + 3, 0),
        Paint()
          ..color = outline
          ..strokeWidth = 1.8);
  }

  @override
  bool shouldRepaint(covariant _TubePainter old) =>
      old.fill != fill || old.outline != outline || old.water != water;
}

class _Dashes extends CustomPainter {
  _Dashes(this.color);

  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color.withValues(alpha: 0.7)
      ..strokeWidth = size.height;
    for (var x = 0.0; x < size.width; x += 10) {
      canvas.drawLine(
          Offset(x, size.height / 2), Offset(x + 5, size.height / 2), paint);
    }
  }

  @override
  bool shouldRepaint(covariant _Dashes old) => old.color != color;
}

/// One figure in the summary: a big number over a small caption.
class _Figure extends StatelessWidget {
  const _Figure({required this.value, required this.label});

  final String value;
  final String label;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final scheme = Theme.of(context).colorScheme;
    return Expanded(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(4, 18, 12, 18),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(value, style: text.headlineLarge),
            const SizedBox(height: 4),
            Text(label,
                style:
                    text.labelSmall?.copyWith(color: scheme.onSurfaceVariant)),
          ],
        ),
      ),
    );
  }
}

/// The drinks of one day, opened from its tube.
class _DaySheet extends StatelessWidget {
  const _DaySheet(
      {required this.day, required this.drinks, required this.target});

  final DailyTotal day;
  final List<Item> drinks;
  final double target;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final scheme = Theme.of(context).colorScheme;
    final ml = NumberFormat.decimalPattern();
    final met = day.totalMl >= target;
    return ConstrainedBox(
      constraints:
          BoxConstraints(maxHeight: MediaQuery.sizeOf(context).height * 0.7),
      child: ListView(
        shrinkWrap: true,
        padding: const EdgeInsets.fromLTRB(24, 0, 24, 32),
        children: [
          Text(DateFormat('EEEE d MMMM').format(day.day).toUpperCase(),
              style: text.labelSmall?.copyWith(color: scheme.onSurfaceVariant)),
          const SizedBox(height: 4),
          Text.rich(TextSpan(
            text: ml.format(day.totalMl.round()),
            style: text.displaySmall,
            children: [
              TextSpan(
                  text: ' / ${ml.format(target.round())} ml',
                  style: text.titleLarge
                      ?.copyWith(color: scheme.onSurfaceVariant)),
            ],
          )),
          const SizedBox(height: 4),
          Text(
              met
                  ? 'Goal met.'
                  : '${ml.format((target - day.totalMl).round())} ml short of the goal.',
              style: text.bodyMedium?.copyWith(
                  color: met ? scheme.primary : scheme.onSurfaceVariant)),
          const SizedBox(height: 16),
          const Divider(),
          if (drinks.isEmpty)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 24),
              child: Text('Nothing logged this day.',
                  style: text.bodyMedium
                      ?.copyWith(color: scheme.onSurfaceVariant)),
            ),
          for (final drink in drinks)
            Container(
              height: 56,
              decoration: BoxDecoration(
                  border:
                      Border(bottom: BorderSide(color: scheme.outlineVariant))),
              child: Row(
                children: [
                  SizedBox(
                    width: 84,
                    child: Text(DateFormat('h:mm a').format(drink.loggedAt!),
                        style: text.titleMedium?.copyWith(
                            fontFamily: 'Barlow Condensed',
                            fontWeight: FontWeight.w600,
                            fontSize: 19)),
                  ),
                  VesselGlyph(DrinkSize.vesselFor(drink.image),
                      width: 18,
                      height: 26,
                      fill: 0.6,
                      strokeWidth: 1.5,
                      color: scheme.onSurface),
                  const SizedBox(width: 12),
                  Expanded(
                      child: Text(DrinkSize.labelFor(drink.image),
                          style: text.bodyLarge)),
                  Text('+${drink.ml.round()} ML', style: text.labelLarge),
                ],
              ),
            ),
        ],
      ),
    );
  }
}
