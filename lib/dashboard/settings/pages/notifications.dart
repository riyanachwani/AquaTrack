import 'dart:developer';

import 'package:aquatrack/models/user_profile.dart';
import 'package:aquatrack/services/hydration_repository.dart';
import 'package:aquatrack/utils/reminder_planner.dart';
import 'package:aquatrack/utils/reminder_settings.dart';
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
    return ListView(
      padding: const EdgeInsets.all(20),
      children: [
        Text(
          'From ${profile.wakeUpTime} to ${profile.bedtime}, '
          '${profile.targetIntake.round()} ml a day',
          style: theme.textTheme.titleMedium,
        ),
        const SizedBox(height: 4),
        Text(
          'Change your wake-up time, bedtime or goal in Settings. '
          'Your next drink also shows on the Today screen.',
          style: theme.textTheme.bodyMedium
              ?.copyWith(color: theme.colorScheme.onSurfaceVariant),
        ),
        const SizedBox(height: 20),
        Text('Drink every', style: theme.textTheme.labelLarge),
        const SizedBox(height: 8),
        Wrap(
          spacing: 8,
          children: [
            for (final minutes in ReminderPlanner.intervals)
              ChoiceChip(
                label: Text(_intervalLabel(minutes)),
                selected: _interval == minutes,
                onSelected: (_) => _setInterval(minutes),
              ),
          ],
        ),
        const SizedBox(height: 20),
        for (final sip in plan)
          ListTile(
            contentPadding: EdgeInsets.zero,
            leading: Icon(
              identical(sip, next)
                  ? Icons.notifications_active
                  : Icons.schedule,
              color: identical(sip, next)
                  ? theme.colorScheme.secondary
                  : theme.colorScheme.primary,
            ),
            title: Text(sip.label,
                style: identical(sip, next)
                    ? const TextStyle(fontWeight: FontWeight.w700)
                    : null),
            trailing: Text('${sip.ml} ml', style: theme.textTheme.titleSmall),
          ),
      ],
    );
  }
}
