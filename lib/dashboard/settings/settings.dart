import 'package:aquatrack/dashboard/settings/utils/share_dialog.dart';
import 'package:aquatrack/dashboard/settings/utils/update_dialog.dart';
import 'package:aquatrack/main.dart';
import 'package:aquatrack/models/user_profile.dart';
import 'package:aquatrack/services/auth_service.dart';
import 'package:aquatrack/services/hydration_repository.dart';
import 'package:aquatrack/utils/routes.dart';
import 'package:aquatrack/utils/validators.dart';
import 'package:aquatrack/widgets/app_colors.dart';
import 'package:aquatrack/widgets/brand.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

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
    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 32),
      children: [
        Text('Settings', style: text.headlineMedium),
        const SizedBox(height: 20),
        _ProfileHeader(profile: profile),
        _buildSectionHeader('Your goal'),
        _group([
          _editableTile(
            Icons.flag_outlined,
            'Daily goal',
            '${_number(profile.targetIntake)} ml',
            () => _edit(
              field: 'Daily goal',
              type: UpdateField.number,
              current: _number(profile.targetIntake),
              unit: 'ml',
              validator: Validators.dailyGoal,
              toFields: (v) => {'targetIntake': double.parse(v)},
            ),
          ),
          _buildListTile(Icons.notifications_none_rounded, 'Drink schedule',
              onTap: () =>
                  Navigator.pushNamed(context, MyRoutes.notificationRoute)),
          _editableTile(
            Icons.wb_sunny_outlined,
            'Wake-up time',
            profile.wakeUpTime,
            () => _edit(
              field: 'Wake-up time',
              type: UpdateField.time,
              current: profile.wakeUpTime,
              toFields: (v) => {'Wake-up Time': v},
            ),
          ),
          _editableTile(
            Icons.bedtime_outlined,
            'Bedtime',
            profile.bedtime,
            () => _edit(
              field: 'Bedtime',
              type: UpdateField.time,
              current: profile.bedtime,
              toFields: (v) => {'Bedtime': v},
            ),
          ),
        ]),
        _buildSectionHeader('About you'),
        _group([
          _editableTile(
            Icons.wc_rounded,
            'Gender',
            profile.gender,
            () => _edit(
              field: 'Gender',
              type: UpdateField.gender,
              current: profile.gender,
              toFields: (v) => {'Gender': v},
            ),
          ),
          _editableTile(
            Icons.cake_outlined,
            'Age',
            profile.age?.toString() ?? 'Not set',
            () => _edit(
              field: 'Age',
              type: UpdateField.number,
              current: profile.age?.toString() ?? '',
              unit: 'years',
              validator: Validators.age,
              toFields: (v) => {'Age': int.parse(v)},
            ),
          ),
          _editableTile(
            Icons.height_rounded,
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
          _editableTile(
            Icons.directions_run_rounded,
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
          _editableTile(
            Icons.monitor_weight_outlined,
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
        ]),
        _buildSectionHeader('App'),
        _group([
          _buildListTile(
            Icons.dark_mode_outlined,
            'Dark theme',
            onTap: () => context.read<ThemeModel>().toggleTheme(),
            trailing: Switch(
              value: themeModel.mode == ThemeMode.dark,
              onChanged: (_) => context.read<ThemeModel>().toggleTheme(),
            ),
          ),
          _buildListTile(Icons.ios_share_rounded, 'Share AquaTrack',
              onTap: () => showDialog(
                  context: context, builder: (_) => const ShareDialog())),
          _buildListTile(Icons.chat_bubble_outline_rounded, 'Send feedback',
              onTap: () =>
                  Navigator.pushNamed(context, MyRoutes.feedbackRoute)),
          _buildListTile(Icons.privacy_tip_outlined, 'Privacy policy',
              onTap: () =>
                  Navigator.pushNamed(context, MyRoutes.privacypolicyRoute)),
        ]),
        const SizedBox(height: 20),
        OutlinedButton.icon(
          style: OutlinedButton.styleFrom(
            foregroundColor: Theme.of(context).colorScheme.error,
          ),
          onPressed: _logout,
          icon: const Icon(Icons.logout_rounded),
          label: const Text('Log out'),
        ),
      ],
    );
  }

  Widget _buildSectionHeader(String title) {
    final scheme = Theme.of(context).colorScheme;
    return Padding(
      padding: const EdgeInsets.fromLTRB(8, 24, 8, 10),
      child: Text(
        title.toUpperCase(),
        style: Theme.of(context).textTheme.labelMedium?.copyWith(
              color: scheme.onSurfaceVariant,
              letterSpacing: 1.1,
            ),
      ),
    );
  }

  /// Rows of one section on a single rounded card, split by thin lines.
  Widget _group(List<Widget> rows) {
    final scheme = Theme.of(context).colorScheme;
    return Container(
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        color: scheme.surfaceContainerLowest,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: scheme.outlineVariant),
      ),
      child: Column(
        children: [
          for (var i = 0; i < rows.length; i++) ...[
            rows[i],
            if (i < rows.length - 1)
              const Divider(height: 1, indent: 64, endIndent: 16),
          ],
        ],
      ),
    );
  }

  Widget _editableTile(
      IconData icon, String title, String value, VoidCallback onEdit) {
    final text = Theme.of(context).textTheme;
    final scheme = Theme.of(context).colorScheme;
    return _buildListTile(
      icon,
      title,
      onTap: onEdit,
      trailing: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(value,
              style: text.bodyMedium?.copyWith(color: scheme.onSurfaceVariant)),
          const SizedBox(width: 6),
          Icon(Icons.chevron_right_rounded, color: scheme.onSurfaceVariant),
        ],
      ),
    );
  }

  Widget _buildListTile(IconData icon, String title,
      {VoidCallback? onTap, Widget? trailing}) {
    final scheme = Theme.of(context).colorScheme;
    return ListTile(
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 2),
      leading: Container(
        width: 36,
        height: 36,
        decoration: BoxDecoration(
          color: scheme.primaryContainer,
          borderRadius: BorderRadius.circular(12),
        ),
        child: Icon(icon, size: 20, color: scheme.primary),
      ),
      title: Text(title),
      trailing: trailing ??
          (onTap == null
              ? null
              : Icon(Icons.chevron_right_rounded,
                  color: scheme.onSurfaceVariant)),
      onTap: onTap,
    );
  }
}

/// Name, email and goal at the top of Settings.
class _ProfileHeader extends StatelessWidget {
  const _ProfileHeader({required this.profile});

  final UserProfile profile;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final name = profile.name.trim().isEmpty ? 'Your profile' : profile.name;
    final initial = name.characters.first.toUpperCase();
    return BubbleBackdrop(
      borderRadius: BorderRadius.circular(28),
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Row(
          children: [
            CircleAvatar(
              radius: 30,
              backgroundColor: AppColors.coral,
              child: Text(initial,
                  style: text.headlineSmall?.copyWith(color: Colors.white)),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(name,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: text.titleLarge?.copyWith(color: Colors.white)),
                  if (profile.email.isNotEmpty)
                    Text(profile.email,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: text.bodySmall?.copyWith(
                            color: Colors.white.withValues(alpha: 0.8))),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
