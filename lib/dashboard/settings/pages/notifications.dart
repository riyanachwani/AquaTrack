import 'dart:developer';

import 'package:aquatrack/models/user_profile.dart';
import 'package:aquatrack/services/hydration_repository.dart';
import 'package:aquatrack/utils/reminder_planner.dart';
import 'package:aquatrack/utils/reminder_settings.dart';
import 'package:aquatrack/widgets/brand.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

/// The user's drink schedule: the daily goal spread across their waking
/// hours at the interval they choose.
class NotificationPage extends StatefulWidget {
  const NotificationPage({super.key});

  @override
  State<NotificationPage> createState() => _NotificationPageState();
}

class _NotificationPageState extends State<NotificationPage> {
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
    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 8, 20, 32),
      children: [
        BubbleBackdrop(
          borderRadius: BorderRadius.circular(28),
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  next == null ? 'Done for today' : 'Next drink ${next.label}',
                  style: text.headlineSmall?.copyWith(color: Colors.white),
                ),
                const SizedBox(height: 6),
                Text(
                  '${plan.length} drinks between ${profile.wakeUpTime} and '
                  '${profile.bedtime}, ${profile.targetIntake.round()} ml in all',
                  style: text.bodyMedium
                      ?.copyWith(color: Colors.white.withValues(alpha: 0.85)),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 24),
        Text('Drink every', style: text.titleMedium),
        const SizedBox(height: 10),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            for (final minutes in ReminderPlanner.intervals)
              ChoiceChip(
                label: Text(_intervalLabel(minutes)),
                selected: _interval == minutes,
                labelStyle: text.labelLarge?.copyWith(
                    color: _interval == minutes
                        ? scheme.onPrimary
                        : scheme.onSurface),
                onSelected: (_) => _setInterval(minutes),
              ),
          ],
        ),
        const SizedBox(height: 24),
        Text('Today\'s plan', style: text.titleMedium),
        const SizedBox(height: 10),
        Container(
          decoration: BoxDecoration(
            color: scheme.surfaceContainerLowest,
            borderRadius: BorderRadius.circular(24),
            border: Border.all(color: scheme.outlineVariant),
          ),
          child: Column(
            children: [
              for (var i = 0; i < plan.length; i++) ...[
                _sipRow(theme, plan[i],
                    isNext: identical(plan[i], next),
                    isPast: next != null
                        ? plan[i].minuteOfDay < next.minuteOfDay
                        : plan[i].minuteOfDay <= nowMinute),
                if (i < plan.length - 1)
                  const Divider(height: 1, indent: 60, endIndent: 16),
              ],
            ],
          ),
        ),
        const SizedBox(height: 16),
        Text(
          'Change your wake-up time, bedtime or goal in Settings. '
          'Your next drink also shows on the Today screen.',
          style: text.bodySmall?.copyWith(color: scheme.onSurfaceVariant),
        ),
      ],
    );
  }

  Widget _sipRow(ThemeData theme, PlannedSip sip,
      {required bool isNext, required bool isPast}) {
    final text = theme.textTheme;
    final scheme = theme.colorScheme;
    final color = isNext
        ? scheme.secondary
        : isPast
            ? scheme.onSurfaceVariant
            : scheme.primary;
    return ListTile(
      leading: Container(
        width: 32,
        height: 32,
        decoration: BoxDecoration(
          color: color.withValues(alpha: 0.14),
          shape: BoxShape.circle,
        ),
        child: Icon(
          isNext
              ? Icons.notifications_active_rounded
              : isPast
                  ? Icons.check_rounded
                  : Icons.water_drop_outlined,
          size: 18,
          color: color,
        ),
      ),
      title: Text(sip.label,
          style: text.bodyLarge?.copyWith(
              fontWeight: isNext ? FontWeight.w700 : null,
              color: isPast ? scheme.onSurfaceVariant : null)),
      trailing: Text('${sip.ml} ml',
          style: text.titleSmall
              ?.copyWith(color: isPast ? scheme.onSurfaceVariant : null)),
    );
  }
}
