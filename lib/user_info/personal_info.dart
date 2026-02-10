import 'package:aquatrack/user_info/profile_draft.dart';
import 'package:aquatrack/utils/validators.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

class PersonalInfoPage extends StatefulWidget {
  final GlobalKey<FormState> formKey;
  final ProfileDraft draft;
  const PersonalInfoPage(
      {super.key, required this.formKey, required this.draft});

  @override
  State<PersonalInfoPage> createState() => _PersonalInfoPageState();
}

class _PersonalInfoPageState extends State<PersonalInfoPage> {
  static const _genders = ['Female', 'Male', 'Other'];

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final scheme = Theme.of(context).colorScheme;
    final draft = widget.draft;
    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(24, 8, 24, 24),
      child: Form(
        key: widget.formKey,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text('GENDER',
                style:
                    text.labelSmall?.copyWith(color: scheme.onSurfaceVariant)),
            const SizedBox(height: 10),
            Container(
              decoration: BoxDecoration(
                border: Border.all(color: scheme.onSurface, width: 1.5),
                borderRadius: BorderRadius.circular(6),
              ),
              child: Row(
                children: [
                  for (final g in _genders)
                    Expanded(
                      child: _GenderOption(
                        label: g,
                        selected: draft.gender == g,
                        onTap: () => setState(() => draft.gender = g),
                      ),
                    ),
                ],
              ),
            ),
            const SizedBox(height: 28),
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: _MeasureField(
                    label: 'Age',
                    unit: 'years',
                    controller: draft.ageController,
                    validator: Validators.age,
                  ),
                ),
                const SizedBox(width: 20),
                Expanded(
                  child: _MeasureField(
                    label: 'Weight',
                    unit: 'kg',
                    controller: draft.weightController,
                    validator: Validators.weight,
                    decimal: true,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 20),
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: _MeasureField(
                    label: 'Height',
                    unit: 'cm',
                    controller: draft.heightController,
                    validator: Validators.height,
                    decimal: true,
                  ),
                ),
                const SizedBox(width: 20),
                Expanded(
                  child: _MeasureField(
                    label: 'Exercise',
                    unit: 'min/day',
                    controller: draft.activityController,
                    validator: Validators.activityMinutes,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 28),
            const Divider(),
            const SizedBox(height: 12),
            Text(
              'Only used to work out your goal. You can change these any '
              'time from the You tab.',
              style: text.bodySmall?.copyWith(color: scheme.onSurfaceVariant),
            ),
          ],
        ),
      ),
    );
  }
}

/// A number typed large, like a reading on a scale, with its unit beside
/// it and a small capitalised label above.
class _MeasureField extends StatelessWidget {
  const _MeasureField({
    required this.label,
    required this.unit,
    required this.controller,
    required this.validator,
    this.decimal = false,
  });

  final String label;
  final String unit;
  final TextEditingController controller;
  final String? Function(String?) validator;
  final bool decimal;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final scheme = Theme.of(context).colorScheme;
    return TextFormField(
      controller: controller,
      validator: validator,
      textInputAction: TextInputAction.next,
      keyboardType: TextInputType.numberWithOptions(decimal: decimal),
      inputFormatters: [
        FilteringTextInputFormatter.allow(
            decimal ? RegExp(r'[0-9.]') : RegExp(r'[0-9]')),
      ],
      style: text.headlineLarge?.copyWith(fontSize: 40, height: 1.1),
      decoration: InputDecoration(
        labelText: label.toUpperCase(),
        hintText: '0',
        hintStyle: text.headlineLarge?.copyWith(
            fontSize: 40,
            color: scheme.onSurfaceVariant.withValues(alpha: 0.3)),
        suffixText: unit,
        suffixStyle: text.labelMedium?.copyWith(color: scheme.onSurfaceVariant),
        errorMaxLines: 2,
      ),
    );
  }
}

class _GenderOption extends StatelessWidget {
  const _GenderOption({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Semantics(
      selected: selected,
      button: true,
      child: Material(
        color: selected ? scheme.onSurface : Colors.transparent,
        child: InkWell(
          onTap: onTap,
          child: SizedBox(
            height: 54,
            child: Center(
              child: Text(label,
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                      fontFamily: 'Barlow Condensed',
                      fontWeight: FontWeight.w600,
                      letterSpacing: 1.2,
                      color: selected ? scheme.surface : scheme.onSurface)),
            ),
          ),
        ),
      ),
    );
  }
}
