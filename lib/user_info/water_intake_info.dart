import 'package:aquatrack/user_info/profile_draft.dart';
import 'package:aquatrack/utils/hydration_calculator.dart';
import 'package:aquatrack/widgets/app_colors.dart';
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

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final scheme = Theme.of(context).colorScheme;
    final glasses = (targetIntake / _glassMl).round();
    final isRecommended = (targetIntake - recommendedIntake).abs() < 1;
    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(24, 16, 24, 24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Container(
            padding: const EdgeInsets.fromLTRB(24, 28, 24, 24),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(32),
              gradient: const LinearGradient(
                colors: [AppColors.lagoon, AppColors.lagoonDeep],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
            ),
            child: Column(
              children: [
                const Icon(Icons.water_drop_rounded,
                    color: Colors.white, size: 40),
                const SizedBox(height: 8),
                Text.rich(
                  TextSpan(
                    text: _ml.format(targetIntake.round()),
                    style: text.displayLarge?.copyWith(color: Colors.white),
                    children: [
                      TextSpan(
                        text: ' ml',
                        style: text.headlineSmall?.copyWith(
                            color: Colors.white.withValues(alpha: 0.8)),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 4),
                Text('About $glasses glasses of $_glassMl ml a day',
                    style: text.bodyLarge?.copyWith(
                        color: Colors.white.withValues(alpha: 0.85))),
                const SizedBox(height: 20),
                Wrap(
                  spacing: 6,
                  runSpacing: 6,
                  alignment: WrapAlignment.center,
                  children: [
                    for (var i = 0; i < glasses.clamp(0, 24); i++)
                      Icon(Icons.local_drink_rounded,
                          size: 22,
                          color: i.isEven
                              ? Colors.white
                              : Colors.white.withValues(alpha: 0.7)),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 28),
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
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 24),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text('${_ml.format(HydrationCalculator.minGoalMl)} ml',
                    style: text.bodySmall
                        ?.copyWith(color: scheme.onSurfaceVariant)),
                Text('${_ml.format(HydrationCalculator.maxGoalMl)} ml',
                    style: text.bodySmall
                        ?.copyWith(color: scheme.onSurfaceVariant)),
              ],
            ),
          ),
          const SizedBox(height: 24),
          Container(
            padding: const EdgeInsets.fromLTRB(16, 12, 8, 12),
            decoration: BoxDecoration(
              color: scheme.tertiary.withValues(alpha: 0.12),
              borderRadius: BorderRadius.circular(18),
            ),
            child: Row(
              children: [
                Icon(Icons.auto_awesome_rounded, color: scheme.tertiary),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    'Suggested for you: ${_ml.format(recommendedIntake.round())} ml',
                    style: text.bodyMedium,
                  ),
                ),
                if (!isRecommended)
                  TextButton(
                    onPressed: () => _setTarget(recommendedIntake),
                    child: const Text('Use it'),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
