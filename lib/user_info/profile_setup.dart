import 'dart:developer';

import 'package:aquatrack/utils/routes.dart';
import 'package:aquatrack/services/hydration_repository.dart';
import 'package:aquatrack/user_info/profile_draft.dart';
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

  final List<String> _stepTitles = [
    "Personal Info",
    "Sleep Schedule",
    "Water Intake",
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
            content: Text("Couldn't save your details. Check your connection and try again.")));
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

  Widget _styledButton(String label, VoidCallback onTap,
      {bool isDisabled = false}) {
    return InkWell(
      onTap: isDisabled ? null : onTap,
      borderRadius: BorderRadius.circular(15),
      splashColor: Colors.black,
      highlightColor: Colors.black,
      child: Container(
        height: 50,
        decoration: BoxDecoration(
          color: isDisabled ? Colors.transparent : Colors.white,
          borderRadius: BorderRadius.circular(15),
          border: Border.all(color: Colors.black, width: 0.5),
        ),
        child: Center(
          child: Text(
            label,
            style: TextStyle(
              fontWeight: FontWeight.bold,
              fontSize: 16,
              color: isDisabled ? Colors.grey : Colors.black,
            ),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: [Colors.white, Color(0xFF3c576c)],
            begin: Alignment.topLeft,
            end: Alignment.bottomCenter,
          ),
          // image: DecorationImage(
          //   image: AssetImage('assets/images/bg2.jpg'),
          //   fit: BoxFit.cover,
          // ),
        ),
        child: Column(
          children: [
            Padding(
              padding:
                  const EdgeInsets.symmetric(horizontal: 20.0, vertical: 16.0),
              child: Column(
                children: [
                  SizedBox(
                    height: 60,
                  ),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: List.generate(_stepTitles.length, (index) {
                      return Expanded(
                        child: Container(
                          margin: const EdgeInsets.symmetric(horizontal: 4.0),
                          height: 8,
                          decoration: BoxDecoration(
                            color: index == _currentStep
                                ? Color(0xFF3c576c)
                                : Colors.white,
                            borderRadius: BorderRadius.circular(4),
                          ),
                        ),
                      );
                    }),
                  ),
                  const SizedBox(height: 7),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: _stepTitles.map((title) {
                      int index = _stepTitles.indexOf(title);
                      return Expanded(
                        child: Center(
                          child: Text(
                            title,
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w600,
                              color: index == _currentStep
                                  ? Color(0xFF3c576c)
                                  : Colors.grey,
                            ),
                          ),
                        ),
                      );
                    }).toList(),
                  ),
                ],
              ),
            ),
            Expanded(
              child: _buildStep(),
            ),
            Padding(
              padding:
                  const EdgeInsets.symmetric(horizontal: 20.0, vertical: 20.0),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Expanded(
                    child: _styledButton(
                      "Back",
                      _previousStep,
                      isDisabled: _currentStep == 0,
                    ),
                  ),
                  const SizedBox(width: 20),
                  Expanded(
                    child: _styledButton(
                      _saving
                          ? "Saving..."
                          : _currentStep == _stepTitles.length - 1
                              ? "Finish"
                              : "Next",
                      _nextStep,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
