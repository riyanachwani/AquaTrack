import 'package:aquatrack/user_info/profile_draft.dart';
import 'package:aquatrack/utils/hydration_calculator.dart';
import 'package:aquatrack/widgets/app_colors.dart';
import 'package:aquatrack/widgets/water.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

class WaterIntakeInfoPage extends StatefulWidget {
  final ProfileDraft draft;

  const WaterIntakeInfoPage({super.key, required this.draft});

  @override
  State<WaterIntakeInfoPage> createState() => _WaterIntakeInfoPageState();
}

class _WaterIntakeInfoPageState extends State<WaterIntakeInfoPage> {
  static const _glassMl = 250;
  static final _ml = NumberFormat.decimalPattern();

  late final double recommendedIntake;
  late double targetIntake;

  @override
  void initState() {
    super.initState();
    // Worked out from the answers in step one, so there is no need to wait
    // for (or race against) a Firestore write.
    recommendedIntake = widget.draft.recommendedIntake;
    targetIntake = widget.draft.targetIntake ?? recommendedIntake;
    widget.draft.targetIntake = targetIntake;
  }

  void _setTarget(double value) {
    // Saved once, when the user finishes setup.
    setState(() => targetIntake = value);
    widget.draft.targetIntake = value;
  }

  double _snap(double value) => ((value / 50).round() * 50)
      .clamp(HydrationCalculator.minGoalMl, HydrationCalculator.maxGoalMl)
      .toDouble();

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final scheme = Theme.of(context).colorScheme;
    final glasses = (targetIntake / _glassMl).round();
    final isRecommended = (targetIntake - recommendedIntake).abs() < 1;
    const top = HydrationCalculator.maxGoalMl;
    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(24, 8, 24, 24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          SizedBox(
            height: _tubeHeight,
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                SizedBox(
                  width: 34,
                  child: GraduationScale(
                    topMl: top,
                    majorMl: 1000,
                    minorMl: 250,
                    drawGoal: false,
                    color: scheme.onSurfaceVariant,
                    label: (ml) => '${(ml / 1000).round()}L',
                  ),
                ),
                const SizedBox(width: 6),
                GestureDetector(
                  behavior: HitTestBehavior.opaque,
                  onVerticalDragUpdate: (d) => _setTarget(
                      _snap(top * (1 - d.localPosition.dy / _tubeHeight))),
                  onTapDown: (d) => _setTarget(
                      _snap(top * (1 - d.localPosition.dy / _tubeHeight))),
                  child: SizedBox(
                    width: 92,
                    child: CustomPaint(
                      painter: _GoalTubePainter(
                        fill: targetIntake / top,
                        suggested: recommendedIntake / top,
                        water: AppColors.water(Theme.of(context).brightness),
                        outline: scheme.onSurface,
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 20),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisAlignment: MainAxisAlignment.end,
                    children: [
                      FittedBox(
                        fit: BoxFit.scaleDown,
                        alignment: Alignment.centerLeft,
                        child: Text(_ml.format(targetIntake.round()),
                            style: text.displayLarge?.copyWith(fontSize: 88)),
                      ),
                      Text('ML A DAY',
                          style: text.labelMedium
                              ?.copyWith(color: scheme.onSurfaceVariant)),
                      const SizedBox(height: 18),
                      Text('About $glasses glasses of $_glassMl ml',
                          style: text.bodyMedium),
                      const SizedBox(height: 10),
                      Wrap(
                        spacing: 4,
                        runSpacing: 6,
                        children: [
                          for (var i = 0; i < glasses.clamp(0, 24); i++)
                            VesselGlyph(Vessel.glass,
                                width: 14,
                                height: 20,
                                fill: 0.75,
                                strokeWidth: 1.4,
                                color: scheme.onSurface),
                        ],
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),
          Text('Drag the tube or the slider to change it.',
              style: text.bodySmall?.copyWith(color: scheme.onSurfaceVariant)),
          const SizedBox(height: 12),
          Slider(
            value: targetIntake,
            min: HydrationCalculator.minGoalMl,
            max: HydrationCalculator.maxGoalMl,
            // 50 ml steps
            divisions: ((HydrationCalculator.maxGoalMl -
                        HydrationCalculator.minGoalMl) /
                    50)
                .round(),
            label: '${_ml.format(targetIntake.round())} ml',
            onChanged: _setTarget,
          ),
          const Divider(),
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 6),
            child: Row(
              children: [
                Expanded(
                  child: Text.rich(TextSpan(
                    text: 'SUGGESTED FOR YOU  ',
                    style: text.labelSmall
                        ?.copyWith(color: scheme.onSurfaceVariant),
                    children: [
                      TextSpan(
                          text: '${_ml.format(recommendedIntake.round())} ml',
                          style: text.titleMedium),
                    ],
                  )),
                ),
                if (!isRecommended)
                  TextButton(
                    onPressed: () => _setTarget(recommendedIntake),
                    child: const Text('Use it'),
                  ),
              ],
            ),
          ),
          const Divider(),
        ],
      ),
    );
  }

  static const _tubeHeight = 330.0;
}

/// A tall measuring tube filled to the chosen goal, with a dashed mark at
/// the suggested amount.
class _GoalTubePainter extends CustomPainter {
  _GoalTubePainter({
    required this.fill,
    required this.suggested,
    required this.water,
    required this.outline,
  });

  final double fill;
  final double suggested;
  final List<Color> water;
  final Color outline;

  @override
  void paint(Canvas canvas, Size size) {
    final r = 14.0;
    final body = RRect.fromRectAndCorners(
      Rect.fromLTWH(10, 0, size.width - 20, size.height),
      bottomLeft: Radius.circular(r),
      bottomRight: Radius.circular(r),
    );
    final top = size.height * (1 - fill.clamp(0.0, 1.0));
    canvas.save();
    canvas.clipRRect(body);
    final waterRect = Rect.fromLTRB(0, top, size.width, size.height);
    canvas.drawRect(
        waterRect,
        Paint()
          ..shader = LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: water)
              .createShader(waterRect));
    canvas.restore();
    final stroke = Paint()
      ..color = outline
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2;
    canvas.drawRRect(body, stroke);
    canvas.drawLine(Offset(4, 0), Offset(size.width - 4, 0), stroke);
    // Handle on the surface of the water.
    canvas.drawLine(
        Offset(0, top),
        Offset(size.width, top),
        Paint()
          ..color = outline
          ..strokeWidth = 3);
    final y = size.height * (1 - suggested.clamp(0.0, 1.0));
    final dash = Paint()
      ..color = AppColors.sun
      ..strokeWidth = 2.5;
    for (var x = 10.0; x < size.width - 10; x += 9) {
      canvas.drawLine(Offset(x, y), Offset(x + 5, y), dash);
    }
  }

  @override
  bool shouldRepaint(covariant _GoalTubePainter old) =>
      old.fill != fill || old.suggested != suggested || old.outline != outline;
}
