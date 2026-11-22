import 'package:aquatrack/user_info/profile_draft.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';

class SleepSchedulePage extends StatefulWidget {
  final GlobalKey<FormState> formKey;
  final ProfileDraft draft;

  const SleepSchedulePage(
      {super.key, required this.formKey, required this.draft});

  @override
  State<SleepSchedulePage> createState() => _SleepSchedulePageState();
}

class _SleepSchedulePageState extends State<SleepSchedulePage> {
  /// Hours between waking up and going to bed, wrapping past midnight.
  double get _awakeHours {
    final d = widget.draft;
    final wake = d.wakeUpHour * 60 + d.wakeUpMinute;
    var bed = d.bedtimeHour * 60 + d.bedtimeMinute;
    if (bed <= wake) bed += 24 * 60;
    return (bed - wake) / 60;
  }

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final scheme = Theme.of(context).colorScheme;
    final d = widget.draft;
    final awake = _awakeHours;
    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(24, 16, 24, 24),
      child: Form(
        key: widget.formKey,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            _TimeCard(
              icon: Icons.wb_sunny_rounded,
              iconColor: scheme.secondary,
              label: 'Wake up',
              hour: d.wakeUpHour,
              minute: d.wakeUpMinute,
              onChanged: (h, m) => setState(() {
                d.wakeUpHour = h;
                d.wakeUpMinute = m;
              }),
            ),
            const SizedBox(height: 16),
            _TimeCard(
              icon: Icons.nightlight_round,
              iconColor: scheme.primary,
              label: 'Bedtime',
              hour: d.bedtimeHour,
              minute: d.bedtimeMinute,
              onChanged: (h, m) => setState(() {
                d.bedtimeHour = h;
                d.bedtimeMinute = m;
              }),
            ),
            const SizedBox(height: 20),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(Icons.schedule_rounded,
                    size: 18, color: scheme.onSurfaceVariant),
                const SizedBox(width: 8),
                Flexible(
                  child: Text(
                    'You\'re awake for about ${awake.toStringAsFixed(awake % 1 == 0 ? 0 : 1)} hours',
                    style: text.bodyMedium
                        ?.copyWith(color: scheme.onSurfaceVariant),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _TimeCard extends StatelessWidget {
  const _TimeCard({
    required this.icon,
    required this.iconColor,
    required this.label,
    required this.hour,
    required this.minute,
    required this.onChanged,
  });

  final IconData icon;
  final Color iconColor;
  final String label;
  final int hour;
  final int minute;
  final void Function(int hour, int minute) onChanged;

  Widget _wheel(BuildContext context, int count, int selected,
      ValueChanged<int> onSelected) {
    final style = Theme.of(context).textTheme.headlineSmall;
    return SizedBox(
      width: 72,
      height: 132,
      child: CupertinoPicker(
        scrollController: FixedExtentScrollController(initialItem: selected),
        itemExtent: 44,
        looping: true,
        selectionOverlay: Container(
          decoration: BoxDecoration(
            color:
                Theme.of(context).colorScheme.primary.withValues(alpha: 0.10),
            borderRadius: BorderRadius.circular(12),
          ),
        ),
        onSelectedItemChanged: onSelected,
        children: [
          for (var i = 0; i < count; i++)
            Center(child: Text(i.toString().padLeft(2, '0'), style: style)),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final scheme = Theme.of(context).colorScheme;
    return Container(
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 12),
      decoration: BoxDecoration(
        color: scheme.surfaceContainerLowest,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: scheme.outlineVariant),
      ),
      child: Row(
        children: [
          Container(
            width: 48,
            height: 48,
            decoration: BoxDecoration(
              color: iconColor.withValues(alpha: 0.14),
              borderRadius: BorderRadius.circular(16),
            ),
            child: Icon(icon, color: iconColor),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(label, style: text.titleMedium),
                Text(ProfileDraft.formatTime(hour, minute),
                    style: text.bodySmall
                        ?.copyWith(color: scheme.onSurfaceVariant)),
              ],
            ),
          ),
          _wheel(context, 24, hour, (h) => onChanged(h, minute)),
          Text(':', style: text.headlineSmall),
          _wheel(context, 60, minute, (m) => onChanged(hour, m)),
        ],
      ),
    );
  }
}
