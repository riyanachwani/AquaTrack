import 'package:aquatrack/user_info/profile_draft.dart';
import 'package:aquatrack/widgets/app_colors.dart';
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
      padding: const EdgeInsets.fromLTRB(24, 8, 24, 24),
      child: Form(
        key: widget.formKey,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Text(awake.toStringAsFixed(awake % 1 == 0 ? 0 : 1),
                    style: text.displayMedium),
                const SizedBox(width: 10),
                Flexible(
                  child: Padding(
                    padding: const EdgeInsets.only(bottom: 10),
                    child: Text('HOURS AWAKE\nTO DRINK IN',
                        style: text.labelMedium
                            ?.copyWith(color: scheme.onSurfaceVariant)),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            _DayBand(
              wakeMinute: d.wakeUpHour * 60 + d.wakeUpMinute,
              bedMinute: d.bedtimeHour * 60 + d.bedtimeMinute,
            ),
            const SizedBox(height: 28),
            const Divider(),
            _TimeRow(
              label: 'Wake up',
              hour: d.wakeUpHour,
              minute: d.wakeUpMinute,
              onChanged: (h, m) => setState(() {
                d.wakeUpHour = h;
                d.wakeUpMinute = m;
              }),
            ),
            const Divider(),
            _TimeRow(
              label: 'Bedtime',
              hour: d.bedtimeHour,
              minute: d.bedtimeMinute,
              onChanged: (h, m) => setState(() {
                d.bedtimeHour = h;
                d.bedtimeMinute = m;
              }),
            ),
            const Divider(),
          ],
        ),
      ),
    );
  }
}

/// A 24 hour strip with the waking hours filled with water and the
/// sleeping hours left dark.
class _DayBand extends StatelessWidget {
  const _DayBand({required this.wakeMinute, required this.bedMinute});

  final int wakeMinute;
  final int bedMinute;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final text = Theme.of(context).textTheme;
    return Column(
      children: [
        SizedBox(
          height: 56,
          width: double.infinity,
          child: CustomPaint(
            painter: _DayBandPainter(
              wake: wakeMinute / 1440,
              bed: bedMinute / 1440,
              water: AppColors.water(Theme.of(context).brightness),
              night: scheme.onSurface,
              tick: scheme.surface,
            ),
          ),
        ),
        const SizedBox(height: 6),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            for (final h in ['00', '06', '12', '18', '24'])
              Text(h,
                  style: text.labelSmall
                      ?.copyWith(color: scheme.onSurfaceVariant)),
          ],
        ),
      ],
    );
  }
}

class _DayBandPainter extends CustomPainter {
  _DayBandPainter({
    required this.wake,
    required this.bed,
    required this.water,
    required this.night,
    required this.tick,
  });

  final double wake;
  final double bed;
  final List<Color> water;
  final Color night;
  final Color tick;

  @override
  void paint(Canvas canvas, Size size) {
    final rect = Offset.zero & size;
    canvas.drawRRect(RRect.fromRectAndRadius(rect, const Radius.circular(6)),
        Paint()..color = night);
    final paint = Paint()
      ..shader = LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: water)
          .createShader(rect);
    void span(double a, double b) => canvas.drawRect(
        Rect.fromLTRB(a * size.width, 0, b * size.width, size.height), paint);
    canvas.save();
    canvas.clipRRect(RRect.fromRectAndRadius(rect, const Radius.circular(6)));
    if (bed > wake) {
      span(wake, bed);
    } else {
      span(wake, 1);
      span(0, bed);
    }
    canvas.restore();
    final line = Paint()
      ..color = tick.withValues(alpha: 0.5)
      ..strokeWidth = 1;
    for (var h = 1; h < 24; h++) {
      final x = size.width * h / 24;
      final long = h % 6 == 0;
      canvas.drawLine(Offset(x, size.height - (long ? 18 : 8)),
          Offset(x, size.height), line);
    }
  }

  @override
  bool shouldRepaint(covariant _DayBandPainter old) =>
      old.wake != wake || old.bed != bed || old.night != night;
}

class _TimeRow extends StatelessWidget {
  const _TimeRow({
    required this.label,
    required this.hour,
    required this.minute,
    required this.onChanged,
  });

  final String label;
  final int hour;
  final int minute;
  final void Function(int hour, int minute) onChanged;

  Widget _wheel(BuildContext context, int count, int selected,
      ValueChanged<int> onSelected) {
    final scheme = Theme.of(context).colorScheme;
    final style = Theme.of(context).textTheme.headlineSmall;
    return SizedBox(
      width: 64,
      height: 132,
      child: Stack(
        children: [
          CupertinoPicker(
            scrollController:
                FixedExtentScrollController(initialItem: selected),
            itemExtent: 44,
            looping: true,
            selectionOverlay: const SizedBox.shrink(),
            onSelectedItemChanged: onSelected,
            children: [
              for (var i = 0; i < count; i++)
                Center(child: Text(i.toString().padLeft(2, '0'), style: style)),
            ],
          ),
          IgnorePointer(
            child: Center(
              child: Container(
                height: 44,
                decoration: BoxDecoration(
                  border: Border.symmetric(
                      horizontal:
                          BorderSide(color: scheme.onSurface, width: 1.5)),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final scheme = Theme.of(context).colorScheme;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(label.toUpperCase(),
                    style: text.labelSmall
                        ?.copyWith(color: scheme.onSurfaceVariant)),
                const SizedBox(height: 2),
                Text(ProfileDraft.formatTime(hour, minute),
                    style: text.headlineLarge),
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
