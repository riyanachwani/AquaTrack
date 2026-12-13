import 'dart:developer';

import 'package:aquatrack/utils/routes.dart';
import 'package:aquatrack/services/hydration_repository.dart';
import 'package:aquatrack/user_info/profile_draft.dart';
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
                      child: Row(
                        children: [
                          for (var i = 0; i < _steps.length; i++)
                            Expanded(
                              child: AnimatedContainer(
                                duration: const Duration(milliseconds: 250),
                                margin:
                                    const EdgeInsets.symmetric(horizontal: 3),
                                height: 8,
                                decoration: BoxDecoration(
                                  color: i <= _currentStep
                                      ? scheme.primary
                                      : scheme.surfaceContainerHighest,
                                  borderRadius: BorderRadius.circular(4),
                                ),
                              ),
                            ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 16),
                    Text('${_currentStep + 1} of ${_steps.length}',
                        style: text.labelLarge
                            ?.copyWith(color: scheme.onSurfaceVariant)),
                  ],
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(24, 24, 24, 8),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(step.title, style: text.headlineMedium),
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
                  accent: isLast,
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
