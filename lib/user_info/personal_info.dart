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
  static const _genders = [
    (value: 'Female', icon: Icons.female_rounded),
    (value: 'Male', icon: Icons.male_rounded),
    (value: 'Other', icon: Icons.transgender_rounded),
  ];

  Widget _numberField({
    required String label,
    required String unit,
    required IconData icon,
    required TextEditingController controller,
    required String? Function(String?) validator,
    bool decimal = false,
  }) {
    return TextFormField(
      controller: controller,
      validator: validator,
      textInputAction: TextInputAction.next,
      keyboardType: TextInputType.numberWithOptions(decimal: decimal),
      inputFormatters: [
        FilteringTextInputFormatter.allow(
            decimal ? RegExp(r'[0-9.]') : RegExp(r'[0-9]')),
      ],
      decoration: InputDecoration(
        labelText: label,
        prefixIcon: Icon(icon),
        suffixText: unit,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final scheme = Theme.of(context).colorScheme;
    final draft = widget.draft;
    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(24, 16, 24, 24),
      child: Form(
        key: widget.formKey,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text('Gender',
                style: text.labelLarge
                    ?.copyWith(color: scheme.onSurfaceVariant)),
            const SizedBox(height: 10),
            Row(
              children: [
                for (final g in _genders) ...[
                  Expanded(
                    child: _GenderOption(
                      label: g.value,
                      icon: g.icon,
                      selected: draft.gender == g.value,
                      onTap: () => setState(() => draft.gender = g.value),
                    ),
                  ),
                  if (g != _genders.last) const SizedBox(width: 10),
                ],
              ],
            ),
            const SizedBox(height: 24),
            _numberField(
              label: 'Age',
              unit: 'years',
              icon: Icons.cake_outlined,
              controller: draft.ageController,
              validator: Validators.age,
            ),
            const SizedBox(height: 16),
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: _numberField(
                    label: 'Weight',
                    unit: 'kg',
                    icon: Icons.monitor_weight_outlined,
                    controller: draft.weightController,
                    validator: Validators.weight,
                    decimal: true,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: _numberField(
                    label: 'Height',
                    unit: 'cm',
                    icon: Icons.height_rounded,
                    controller: draft.heightController,
                    validator: Validators.height,
                    decimal: true,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            _numberField(
              label: 'Exercise per day',
              unit: 'min',
              icon: Icons.directions_run_rounded,
              controller: draft.activityController,
              validator: Validators.activityMinutes,
            ),
            const SizedBox(height: 20),
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: scheme.primaryContainer.withValues(alpha: 0.6),
                borderRadius: BorderRadius.circular(18),
              ),
              child: Row(
                children: [
                  Icon(Icons.lock_outline_rounded,
                      color: scheme.primary, size: 20),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      'Only used to work out your goal. You can change these any time in Settings.',
                      style: text.bodySmall
                          ?.copyWith(color: scheme.onPrimaryContainer),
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

class _GenderOption extends StatelessWidget {
  const _GenderOption({
    required this.label,
    required this.icon,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final IconData icon;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final fg = selected ? scheme.onPrimary : scheme.onSurface;
    return Semantics(
      selected: selected,
      button: true,
      child: Material(
        color: selected ? scheme.primary : scheme.surfaceContainer,
        borderRadius: BorderRadius.circular(18),
        child: InkWell(
          borderRadius: BorderRadius.circular(18),
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 14),
            child: Column(
              children: [
                Icon(icon, color: selected ? scheme.onPrimary : scheme.primary),
                const SizedBox(height: 4),
                Text(label,
                    style: Theme.of(context)
                        .textTheme
                        .labelLarge
                        ?.copyWith(color: fg)),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
