import 'dart:convert';

import 'package:aquatrack/dashboard/settings/utils/share_dialog.dart';
import 'package:aquatrack/dashboard/settings/utils/update_dialog.dart';
import 'package:aquatrack/main.dart';
import 'package:aquatrack/models/user_profile.dart';
import 'package:aquatrack/services/auth_service.dart';
import 'package:aquatrack/services/hydration_repository.dart';
import 'package:aquatrack/utils/history_csv.dart';
import 'package:aquatrack/utils/routes.dart';
import 'package:aquatrack/utils/validators.dart';
import 'package:aquatrack/widgets/water.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import 'package:share_plus/share_plus.dart';

class SettingsPage extends StatefulWidget {
  const SettingsPage({super.key});

  @override
  State<SettingsPage> createState() => _SettingsPageState();
}

class _SettingsPageState extends State<SettingsPage> {
  late Future<UserProfile> _profile;

  @override
  void initState() {
    super.initState();
    _profile = context.read<HydrationRepository>().loadProfile();
  }

  void _reload() {
    setState(() {
      _profile = context.read<HydrationRepository>().loadProfile();
    });
  }

  Future<void> _logout() async {
    try {
      await AuthService().signOut();
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Couldn't log out. Please try again.")),
      );
      return;
    }
    if (!mounted) return;
    // Clear the whole stack so Back can't return to the dashboard.
    Navigator.pushNamedAndRemoveUntil(
        context, MyRoutes.loginRoute, (route) => false);
  }

  /// Shares the last 90 days of drinks as a CSV file.
  Future<void> _exportHistory() async {
    final repo = context.read<HydrationRepository>();
    final messenger = ScaffoldMessenger.of(context);
    try {
      final items = await repo.loadRecent(days: 90);
      if (items.isEmpty) {
        messenger.showSnackBar(
            const SnackBar(content: Text('Nothing logged yet to export.')));
        return;
      }
      final csv = HistoryCsv.build(items);
      await Share.shareXFiles(
        [
          XFile.fromData(utf8.encode(csv),
              mimeType: 'text/csv', name: 'aquatrack-history.csv'),
        ],
        fileNameOverrides: ['aquatrack-history.csv'],
        subject: 'AquaTrack history',
      );
    } catch (e) {
      messenger.showSnackBar(const SnackBar(
          content: Text("Couldn't export your history. Please try again.")));
    }
  }

  static String _number(num? value) {
    if (value == null) return '';
    return value == value.roundToDouble()
        ? value.toStringAsFixed(0)
        : value.toStringAsFixed(1);
  }

  Future<void> _edit({
    required String field,
    required UpdateField type,
    required String current,
    String? unit,
    String? Function(String?)? validator,
    bool allowDecimal = false,
    required Map<String, Object> Function(String value) toFields,
  }) async {
    final repo = context.read<HydrationRepository>();
    final messenger = ScaffoldMessenger.of(context);
    final saved = await showDialog<bool>(
      context: context,
      builder: (_) => UpdateDialog(
        fieldName: field,
        type: type,
        initialValue: current,
        unit: unit,
        validator: validator,
        allowDecimal: allowDecimal,
        onSave: (value) => repo.updateProfile(toFields(value)),
      ),
    );
    if (saved == true && mounted) {
      messenger.showSnackBar(SnackBar(
          content:
              Text('${field[0].toUpperCase()}${field.substring(1)} updated')));
      _reload();
    }
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<UserProfile>(
      future: _profile,
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator());
        }
        if (snapshot.hasError || !snapshot.hasData) {
          return Center(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Text("Couldn't load your settings."),
                const SizedBox(height: 12),
                FilledButton(
                    onPressed: _reload, child: const Text('Try again')),
              ],
            ),
          );
        }
        final profile = snapshot.data!;
        return _buildSettings(context, profile);
      },
    );
  }

  Widget _buildSettings(BuildContext context, UserProfile profile) {
    final themeModel = Provider.of<ThemeModel>(context);
    final text = Theme.of(context).textTheme;
    final scheme = Theme.of(context).colorScheme;
    final name = profile.name.trim().isEmpty ? 'Your profile' : profile.name;
    return ListView(
      padding: const EdgeInsets.fromLTRB(24, 20, 24, 32),
      children: [
        Text(name,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: text.displaySmall?.copyWith(height: 1)),
        if (profile.email.isNotEmpty) ...[
          const SizedBox(height: 6),
          Text(profile.email,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: text.bodyMedium?.copyWith(color: scheme.onSurfaceVariant)),
        ],
        const SizedBox(height: 24),
        _GoalReading(
          goalMl: profile.targetIntake,
          onEdit: () => _edit(
            field: 'Daily goal',
            type: UpdateField.number,
            current: _number(profile.targetIntake),
            unit: 'ml',
            validator: Validators.dailyGoal,
            toFields: (v) => {'targetIntake': double.parse(v)},
          ),
        ),
        _section('01', 'Rhythm'),
        _row(
          'Wake-up time',
          profile.wakeUpTime,
          () => _edit(
            field: 'Wake-up time',
            type: UpdateField.time,
            current: profile.wakeUpTime,
            toFields: (v) => {'Wake-up Time': v},
          ),
        ),
        _row(
          'Bedtime',
          profile.bedtime,
          () => _edit(
            field: 'Bedtime',
            type: UpdateField.time,
            current: profile.bedtime,
            toFields: (v) => {'Bedtime': v},
          ),
        ),
        _row('Drink schedule', null,
            () => Navigator.pushNamed(context, MyRoutes.notificationRoute)),
        _section('02', 'Body'),
        _row(
          'Gender',
          profile.gender,
          () => _edit(
            field: 'Gender',
            type: UpdateField.gender,
            current: profile.gender,
            toFields: (v) => {'Gender': v},
          ),
        ),
        _row(
          'Age',
          profile.age == null ? 'Not set' : '${profile.age} yrs',
          () => _edit(
            field: 'Age',
            type: UpdateField.number,
            current: profile.age?.toString() ?? '',
            unit: 'years',
            validator: Validators.age,
            toFields: (v) => {'Age': int.parse(v)},
          ),
        ),
        _row(
          'Height',
          profile.heightCm == null
              ? 'Not set'
              : '${_number(profile.heightCm)} cm',
          () => _edit(
            field: 'Height',
            type: UpdateField.number,
            current: _number(profile.heightCm),
            unit: 'cm',
            validator: Validators.height,
            allowDecimal: true,
            toFields: (v) => {'Height': double.parse(v)},
          ),
        ),
        _row(
          'Weight',
          profile.weightKg == null
              ? 'Not set'
              : '${_number(profile.weightKg)} kg',
          () => _edit(
            field: 'Weight',
            type: UpdateField.number,
            current: _number(profile.weightKg),
            unit: 'kg',
            validator: Validators.weight,
            allowDecimal: true,
            toFields: (v) => {'Weight': double.parse(v)},
          ),
        ),
        _row(
          'Exercise per day',
          profile.activityMinutes == null
              ? 'Not set'
              : '${profile.activityMinutes} min',
          () => _edit(
            field: 'Exercise per day',
            type: UpdateField.number,
            current: profile.activityMinutes?.toString() ?? '',
            unit: 'min',
            validator: Validators.activityMinutes,
            toFields: (v) => {'Activity': int.parse(v)},
          ),
        ),
        _section('03', 'App'),
        Padding(
          padding: const EdgeInsets.symmetric(vertical: 14),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text('Appearance', style: text.bodyLarge),
              const SizedBox(height: 10),
              _AppearanceToggle(
                mode: themeModel.mode,
                onChanged: (m) => context.read<ThemeModel>().setMode(m),
              ),
            ],
          ),
        ),
        Divider(height: 1, color: scheme.outlineVariant),
        _row('Export history (CSV)', null, _exportHistory),
        _row(
            'Share AquaTrack',
            null,
            () => showDialog(
                context: context, builder: (_) => const ShareDialog())),
        _row('Send feedback', null,
            () => Navigator.pushNamed(context, MyRoutes.feedbackRoute)),
        _row('Privacy policy', null,
            () => Navigator.pushNamed(context, MyRoutes.privacypolicyRoute)),
        const SizedBox(height: 28),
        Align(
          alignment: Alignment.centerLeft,
          child: TextButton.icon(
            style: TextButton.styleFrom(
              foregroundColor: scheme.error,
              padding: EdgeInsets.zero,
            ),
            onPressed: _logout,
            icon: const Icon(Icons.logout_rounded, size: 20),
            label: const Text('Log out'),
          ),
        ),
      ],
    );
  }

  /// A numbered section heading, like a chapter in a spec sheet.
  Widget _section(String number, String title) {
    final text = Theme.of(context).textTheme;
    final scheme = Theme.of(context).colorScheme;
    return Padding(
      padding: const EdgeInsets.fromLTRB(0, 32, 0, 6),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          Text(number,
              style: text.labelMedium?.copyWith(color: scheme.primary)),
          const SizedBox(width: 12),
          Text(title.toUpperCase(), style: text.titleLarge),
        ],
      ),
    );
  }

  /// One line of the sheet: what it is on the left, its value on the
  /// right, and a hairline under it.
  Widget _row(String label, String? value, VoidCallback onTap,
      {Widget? trailing}) {
    final text = Theme.of(context).textTheme;
    final scheme = Theme.of(context).colorScheme;
    return InkWell(
      onTap: onTap,
      child: Container(
        constraints: const BoxConstraints(minHeight: 58),
        decoration: BoxDecoration(
          border: Border(bottom: BorderSide(color: scheme.outlineVariant)),
        ),
        child: Row(
          children: [
            Expanded(child: Text(label, style: text.bodyLarge)),
            if (value != null)
              Text(value,
                  style: text.titleMedium?.copyWith(
                      fontFamily: 'Barlow Condensed',
                      fontWeight: FontWeight.w600,
                      fontSize: 20)),
            if (trailing != null)
              trailing
            else ...[
              const SizedBox(width: 8),
              Icon(Icons.arrow_forward_rounded,
                  size: 18, color: scheme.onSurfaceVariant),
            ],
          ],
        ),
      ),
    );
  }
}

/// The daily goal as a big reading next to a small filled tube, tapped
/// to change it.
class _GoalReading extends StatelessWidget {
  const _GoalReading({required this.goalMl, required this.onEdit});

  final double goalMl;
  final VoidCallback onEdit;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final scheme = Theme.of(context).colorScheme;
    final ml = NumberFormat.decimalPattern().format(goalMl.round());
    return Semantics(
      button: true,
      label: 'Daily goal, $ml ml. Change it',
      child: InkWell(
        onTap: onEdit,
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 16),
          decoration: BoxDecoration(
            border: Border.symmetric(
                horizontal: BorderSide(color: scheme.onSurface, width: 1.5)),
          ),
          child: Row(
            children: [
              VesselGlyph(Vessel.bigBottle,
                  width: 34,
                  height: 64,
                  fill: 0.7,
                  color: scheme.onSurface,
                  strokeWidth: 2),
              const SizedBox(width: 18),
              Expanded(
                child: ExcludeSemantics(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('DAILY GOAL',
                          style: text.labelSmall
                              ?.copyWith(color: scheme.onSurfaceVariant)),
                      Text.rich(TextSpan(
                        text: ml,
                        style: text.displaySmall,
                        children: [
                          TextSpan(text: ' ml', style: text.titleLarge),
                        ],
                      )),
                    ],
                  ),
                ),
              ),
              Text('CHANGE',
                  style: text.labelMedium?.copyWith(color: scheme.primary)),
            ],
          ),
        ),
      ),
    );
  }
}

/// Light, dark or follow the phone, as one row of three.
class _AppearanceToggle extends StatelessWidget {
  const _AppearanceToggle({required this.mode, required this.onChanged});

  final ThemeMode mode;
  final ValueChanged<ThemeMode> onChanged;

  static const _options = [
    (ThemeMode.light, 'Light'),
    (ThemeMode.dark, 'Dark'),
    (ThemeMode.system, 'Match phone'),
  ];

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final text = Theme.of(context).textTheme;
    return Container(
      decoration: BoxDecoration(
        border: Border.all(color: scheme.onSurface, width: 1.5),
        borderRadius: BorderRadius.circular(6),
      ),
      clipBehavior: Clip.antiAlias,
      child: Row(
        children: [
          for (final (value, label) in _options)
            Expanded(
              child: Semantics(
                button: true,
                selected: mode == value,
                child: Material(
                  color: mode == value ? scheme.onSurface : Colors.transparent,
                  child: InkWell(
                    onTap: () => onChanged(value),
                    child: SizedBox(
                      height: 46,
                      child: Center(
                        child: Text(label,
                            style: text.titleMedium?.copyWith(
                                fontFamily: 'Barlow Condensed',
                                fontWeight: FontWeight.w600,
                                color: mode == value
                                    ? scheme.surface
                                    : scheme.onSurface)),
                      ),
                    ),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}
