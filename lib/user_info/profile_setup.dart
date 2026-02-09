import 'dart:developer';

import 'package:aquatrack/utils/routes.dart';
import 'package:aquatrack/services/hydration_repository.dart';
import 'package:aquatrack/user_info/profile_draft.dart';
import 'package:aquatrack/widgets/app_colors.dart';
import 'package:aquatrack/widgets/brand.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'package:aquatrack/user_info/personal_info.dart';
import 'package:aquatrack/user_info/sleep_schedule.dart';
import 'package:aquatrack/user_info/water_intake_info.dart';

class ProfileSetupPage extends StatefulWidget {
  const ProfileSetupPage({super.key});

  @override
  State<ProfileSetupPage> createState() => _ProfileSetupPageState();
}

class _ProfileSetupPageState extends State<ProfileSetupPage> {
  int _currentStep = 0;
  bool _saving = false;
  final GlobalKey<FormState> _personalInfoFormKey = GlobalKey<FormState>();
  final GlobalKey<FormState> _sleepScheduleFormKey = GlobalKey<FormState>();
  final ProfileDraft _draft = ProfileDraft();

  static const _steps = [
    (
      title: 'Tell us about you',
      subtitle: 'Your body and routine shape how much water you need.'
    ),
    (
      title: 'Your daily rhythm',
      subtitle: 'We spread your drinks across the hours you are awake.'
    ),
    (
      title: 'Set your daily goal',
      subtitle: 'Start with our suggestion or adjust it to suit you.'
    ),
  ];

  @override
  void dispose() {
    _draft.dispose();
    super.dispose();
  }

  Widget _buildStep() {
    switch (_currentStep) {
      case 0:
        return PersonalInfoPage(formKey: _personalInfoFormKey, draft: _draft);
      case 1:
        return SleepSchedulePage(formKey: _sleepScheduleFormKey, draft: _draft);
      default:
        return WaterIntakeInfoPage(draft: _draft);
    }
  }

  /// Runs a save and only moves on when it worked, so a failed write no
  /// longer leaves the user on a half-saved profile.
  Future<bool> _save(Future<void> Function() action) async {
    setState(() => _saving = true);
    try {
      await action();
      return true;
    } catch (e) {
      log("Profile setup save failed: $e");
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
            content: Text(
                "Couldn't save your details. Check your connection and try again.")));
      }
      return false;
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  Future<void> _nextStep() async {
    if (_saving) return;
    final repo = context.read<HydrationRepository>();
    switch (_currentStep) {
      case 0:
        if (!(_personalInfoFormKey.currentState?.validate() ?? false)) return;
        // A new answer means a new recommendation on the last step.
        _draft.targetIntake = null;
        final saved = await _save(() => repo.savePersonalInfo(
              age: _draft.age,
              gender: _draft.gender,
              heightCm: _draft.heightCm,
              weightKg: _draft.weightKg,
              activityMinutes: _draft.activityMinutes,
              recommendedIntake: _draft.recommendedIntake,
            ));
        if (saved && mounted) setState(() => _currentStep++);
        break;
      case 1:
        final saved = await _save(() => repo.saveSleepSchedule(
            wakeUpTime: _draft.wakeUpTime, bedtime: _draft.bedtime));
        if (saved && mounted) setState(() => _currentStep++);
        break;
      case 2:
        final target = _draft.targetIntake ?? _draft.recommendedIntake;
        final saved = await _save(() => repo.completeSetup(target));
        if (saved && mounted) {
          Navigator.pushNamedAndRemoveUntil(
              context, MyRoutes.dashboardRoute, (route) => false);
        }
        break;
    }
  }

  void _previousStep() {
    if (_currentStep > 0) {
      setState(() {
        _currentStep--;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final scheme = Theme.of(context).colorScheme;
    final step = _steps[_currentStep];
    final isLast = _currentStep == _steps.length - 1;
    return PopScope(
      canPop: _currentStep == 0,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) _previousStep();
      },
      child: Scaffold(
        body: SafeArea(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 8, 24, 0),
                child: Row(
                  children: [
                    IconButton(
                      tooltip: 'Back',
                      onPressed: _currentStep == 0 ? null : _previousStep,
                      icon: const Icon(Icons.arrow_back_rounded),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: TweenAnimationBuilder<double>(
                        tween: Tween(end: (_currentStep + 1) / _steps.length),
                        duration: const Duration(milliseconds: 500),
                        curve: Curves.easeOutCubic,
                        builder: (context, value, _) => SizedBox(
                          height: 14,
                          child: CustomPaint(
                            painter: _PipePainter(
                              fill: value,
                              segments: _steps.length,
                              outline: scheme.onSurface,
                              water:
                                  AppColors.water(Theme.of(context).brightness),
                            ),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 16),
                    Text('${_currentStep + 1} of ${_steps.length}',
                        style: text.labelMedium
                            ?.copyWith(color: scheme.onSurfaceVariant)),
                  ],
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(24, 24, 24, 8),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(step.title,
                        style: text.displaySmall?.copyWith(height: 1)),
                    const SizedBox(height: 6),
                    Text(step.subtitle,
                        style: text.bodyLarge
                            ?.copyWith(color: scheme.onSurfaceVariant)),
                  ],
                ),
              ),
              Expanded(child: _buildStep()),
              Padding(
                padding: const EdgeInsets.fromLTRB(24, 8, 24, 16),
                child: PrimaryButton(
                  label: isLast ? 'Start tracking' : 'Continue',
                  icon: isLast
                      ? Icons.check_rounded
                      : Icons.arrow_forward_rounded,
                  loading: _saving,
                  onPressed: _nextStep,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// A short pipe divided into one section per step, filling with water as
/// the user moves through setup.
class _PipePainter extends CustomPainter {
  _PipePainter({
    required this.fill,
    required this.segments,
    required this.outline,
    required this.water,
  });

  final double fill;
  final int segments;
  final Color outline;
  final List<Color> water;

  @override
  void paint(Canvas canvas, Size size) {
    final body = RRect.fromRectAndRadius(
        Offset.zero & size, Radius.circular(size.height / 2));
    canvas.save();
    canvas.clipRRect(body);
    final rect = Rect.fromLTWH(0, 0, size.width * fill, size.height);
    canvas.drawRect(
        rect,
        Paint()
          ..shader = LinearGradient(colors: water.reversed.toList())
              .createShader(Offset.zero & size));
    canvas.restore();
    final stroke = Paint()
      ..color = outline
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.5;
    canvas.drawRRect(body, stroke);
    for (var i = 1; i < segments; i++) {
      final x = size.width * i / segments;
      canvas.drawLine(Offset(x, 0), Offset(x, size.height), stroke);
    }
  }

  @override
  bool shouldRepaint(covariant _PipePainter old) =>
      old.fill != fill || old.outline != outline;
}
