import 'dart:developer';

import 'package:aquatrack/models/user_profile.dart';
import 'package:aquatrack/services/hydration_repository.dart';
import 'package:aquatrack/utils/reminder_planner.dart';
import 'package:aquatrack/utils/reminder_settings.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';

/// The user's drink schedule: the daily goal spread across their waking
/// hours at the interval they choose.
class NotificationPage extends StatefulWidget {
  const NotificationPage({super.key});

  @override
  State<NotificationPage> createState() => _NotificationPageState();
}

class _NotificationPageState extends State<NotificationPage> {
  static final _ml = NumberFormat.decimalPattern();

  UserProfile? _profile;
  int _interval = ReminderSettings.defaultInterval;
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final repo = context.read<HydrationRepository>();
    try {
      final results = await Future.wait([
        repo.loadProfile(),
        ReminderSettings.loadInterval(),
      ]);
      if (!mounted) return;
      setState(() {
        _profile = results[0] as UserProfile;
        _interval = results[1] as int;
        _loading = false;
      });
    } catch (e) {
      log('Error loading the drink schedule: $e');
      if (mounted) setState(() => _loading = false);
    }
  }

  Future<void> _setInterval(int minutes) async {
    setState(() => _interval = minutes);
    await ReminderSettings.saveInterval(minutes);
  }

  String _intervalLabel(int minutes) =>
      minutes % 60 == 0 ? '${minutes ~/ 60} h' : '${minutes / 60} h';

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Scaffold(
      appBar: AppBar(title: const Text('Drink schedule')),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : _profile == null
              ? const Center(child: Text("Couldn't load your schedule."))
              : _buildBody(theme, _profile!),
    );
  }

  Widget _buildBody(ThemeData theme, UserProfile profile) {
    final plan = ReminderPlanner.plan(
      wakeUpTime: profile.wakeUpTime,
      bedtime: profile.bedtime,
      intervalMinutes: _interval,
      targetMl: profile.targetIntake,
    );
    final next = ReminderPlanner.next(plan, DateTime.now());
    final text = theme.textTheme;
    final scheme = theme.colorScheme;
    final nowMinute = DateTime.now().hour * 60 + DateTime.now().minute;
    var runningTotal = 0;
    return ListView(
      padding: const EdgeInsets.fromLTRB(24, 8, 24, 32),
      children: [
        Text(next == null ? 'DONE FOR TODAY' : 'NEXT DRINK',
            style: text.labelSmall?.copyWith(color: scheme.onSurfaceVariant)),
        if (next != null)
          Text('${next.label}  ·  ${next.ml} ml', style: text.displaySmall),
        const SizedBox(height: 6),
        Text(
          '${plan.length} drinks between ${profile.wakeUpTime} and '
          '${profile.bedtime}, ${profile.targetIntake.round()} ml in all.',
          style: text.bodyMedium?.copyWith(color: scheme.onSurfaceVariant),
        ),
        const SizedBox(height: 24),
        Text('DRINK EVERY',
            style: text.labelSmall?.copyWith(color: scheme.onSurfaceVariant)),
        const SizedBox(height: 8),
        Container(
          decoration: BoxDecoration(
            border: Border.all(color: scheme.onSurface, width: 1.5),
            borderRadius: BorderRadius.circular(6),
          ),
          child: Row(
            children: [
              for (final minutes in ReminderPlanner.intervals)
                Expanded(
                  child: Semantics(
                    button: true,
                    selected: _interval == minutes,
                    child: Material(
                      color: _interval == minutes
                          ? scheme.onSurface
                          : Colors.transparent,
                      child: InkWell(
                        onTap: () => _setInterval(minutes),
                        child: SizedBox(
                          height: 48,
                          child: Center(
                            child: Text(_intervalLabel(minutes),
                                style: text.titleMedium?.copyWith(
                                    fontFamily: 'Barlow Condensed',
                                    fontWeight: FontWeight.w600,
                                    color: _interval == minutes
                                        ? scheme.surface
                                        : scheme.onSurface)),
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
            ],
          ),
        ),
        const SizedBox(height: 28),
        Text("TODAY'S PLAN",
            style: text.labelSmall?.copyWith(color: scheme.onSurfaceVariant)),
        const SizedBox(height: 8),
        for (var i = 0; i < plan.length; i++)
          _sipRow(
            theme,
            plan[i],
            total: runningTotal += plan[i].ml,
            isFirst: i == 0,
            isLast: i == plan.length - 1,
            isNext: identical(plan[i], next),
            isPast: next != null
                ? plan[i].minuteOfDay < next.minuteOfDay
                : plan[i].minuteOfDay <= nowMinute,
          ),
        const SizedBox(height: 16),
        Text(
          'Change your wake-up time, bedtime or goal from the You tab. '
          'Your next drink also shows on the Today screen.',
          style: text.bodySmall?.copyWith(color: scheme.onSurfaceVariant),
        ),
      ],
    );
  }

  /// One stop on the day's timeline: the time, a node on the line (filled
  /// once passed, ringed when it's next) and the amount.
  Widget _sipRow(ThemeData theme, PlannedSip sip,
      {required int total,
      required bool isFirst,
      required bool isLast,
      required bool isNext,
      required bool isPast}) {
    final text = theme.textTheme;
    final scheme = theme.colorScheme;
    final muted = isPast ? scheme.onSurfaceVariant : scheme.onSurface;
    return SizedBox(
      height: 56,
      child: Row(
        children: [
          SizedBox(
            width: 76,
            child: Text(sip.label,
                style: text.titleMedium?.copyWith(
                    fontFamily: 'Barlow Condensed',
                    fontWeight: isNext ? FontWeight.w700 : FontWeight.w500,
                    fontSize: 20,
                    color: isNext ? scheme.primary : muted)),
          ),
          SizedBox(
            width: 28,
            height: double.infinity,
            child: CustomPaint(
              painter: _NodePainter(
                line: scheme.outlineVariant,
                color: isNext ? scheme.primary : muted,
                filled: isPast,
                ring: isNext,
                top: !isFirst,
                bottom: !isLast,
              ),
            ),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Text(
                isNext
                    ? 'Next, ${_ml.format(total)} ml by then'
                    : '${_ml.format(total)} ml by then',
                style: text.bodySmall?.copyWith(
                    color: isNext ? scheme.primary : scheme.onSurfaceVariant)),
          ),
          Text('+${sip.ml} ML', style: text.labelLarge?.copyWith(color: muted)),
        ],
      ),
    );
  }
}

class _NodePainter extends CustomPainter {
  _NodePainter({
    required this.line,
    required this.color,
    required this.filled,
    required this.ring,
    required this.top,
    required this.bottom,
  });

  final Color line;
  final Color color;
  final bool filled;
  final bool ring;
  final bool top;
  final bool bottom;

  @override
  void paint(Canvas canvas, Size size) {
    final c = size.center(Offset.zero);
    final stroke = Paint()
      ..color = line
      ..strokeWidth = 2;
    if (top) canvas.drawLine(Offset(c.dx, 0), Offset(c.dx, c.dy - 8), stroke);
    if (bottom) {
      canvas.drawLine(
          Offset(c.dx, c.dy + 8), Offset(c.dx, size.height), stroke);
    }
    if (ring) {
      canvas.drawCircle(
          c,
          11,
          Paint()
            ..color = color.withValues(alpha: 0.25)
            ..style = PaintingStyle.fill);
    }
    canvas.drawCircle(
        c,
        6,
        Paint()
          ..color = color
          ..style = filled || ring ? PaintingStyle.fill : PaintingStyle.stroke
          ..strokeWidth = 2);
  }

  @override
  bool shouldRepaint(covariant _NodePainter old) =>
      old.color != color || old.filled != filled || old.ring != ring;
}
