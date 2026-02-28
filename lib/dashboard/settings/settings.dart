import 'package:aquatrack/dashboard/settings/utils/share_dialog.dart';
import 'package:aquatrack/dashboard/settings/utils/update_dialog.dart';
import 'package:aquatrack/main.dart';
import 'package:aquatrack/models/user_profile.dart';
import 'package:aquatrack/services/auth_service.dart';
import 'package:aquatrack/services/hydration_repository.dart';
import 'package:aquatrack/utils/routes.dart';
import 'package:aquatrack/utils/validators.dart';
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
      messenger.showSnackBar(SnackBar(content: Text('$field updated')));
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
                FilledButton(onPressed: _reload, child: const Text('Try again')),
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
    return ListView(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 50),
      children: [
        _buildSectionHeader('Settings'),
        _buildListTile('assets/images/notification.png', 'Drink schedule',
            onTap: () => Navigator.pushNamed(context, MyRoutes.notificationRoute)),
        _buildListTile(
          'assets/images/theme.png',
          'Dark theme',
          trailing: Switch(
            value: themeModel.mode == ThemeMode.dark,
            onChanged: (_) => context.read<ThemeModel>().toggleTheme(),
          ),
        ),
        _editableTile(
          'assets/images/ribbon.png',
          'Daily Goal',
          '${_number(profile.targetIntake)} ml',
          () => _edit(
            field: 'Daily Goal',
            type: UpdateField.number,
            current: _number(profile.targetIntake),
            unit: 'ml',
            validator: Validators.dailyGoal,
            toFields: (v) => {'targetIntake': double.parse(v)},
          ),
        ),
        _editableTile(
          'assets/images/gender.png',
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
          'assets/images/age-group.png',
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
          'assets/images/weight.png',
          'Weight',
          profile.weightKg == null ? 'Not set' : '${_number(profile.weightKg)} kg',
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
        _editableTile(
          'assets/images/sun.png',
          'Wake-up Time',
          profile.wakeUpTime,
          () => _edit(
            field: 'Wake-up Time',
            type: UpdateField.time,
            current: profile.wakeUpTime,
            toFields: (v) => {'Wake-up Time': v},
          ),
        ),
        _editableTile(
          'assets/images/moon-settings.png',
          'Bedtime',
          profile.bedtime,
          () => _edit(
            field: 'Bedtime',
            type: UpdateField.time,
            current: profile.bedtime,
            toFields: (v) => {'Bedtime': v},
          ),
        ),
        const Divider(),
        _buildSectionHeader('Support'),
        _buildListTile('assets/images/share.png', 'Share',
            onTap: () => showDialog(
                context: context, builder: (_) => const ShareDialog())),
        _buildListTile('assets/images/review.png', 'Feedback',
            onTap: () => Navigator.pushNamed(context, MyRoutes.feedbackRoute)),
        _buildListTile('assets/images/insurance.png', 'Privacy Policy',
            onTap: () =>
                Navigator.pushNamed(context, MyRoutes.privacypolicyRoute)),
        const Divider(),
        _buildListTile('assets/images/logout.png', 'Logout', onTap: _logout),
      ],
    );
  }

  Widget _buildSectionHeader(String title) {
    return Padding(
      padding: const EdgeInsets.all(16.0),
      child: Text(
        title,
        style: const TextStyle(
          fontSize: 18,
          fontWeight: FontWeight.bold,
          color: Colors.grey,
        ),
      ),
    );
  }

  Widget _editableTile(
      String imagePath, String title, String value, VoidCallback onEdit) {
    final color = Theme.of(context).colorScheme.onSurface;
    return _buildListTile(
      imagePath,
      title,
      onTap: onEdit,
      trailing: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(value,
              style: TextStyle(
                  fontSize: 16, fontWeight: FontWeight.w500, color: color)),
          const SizedBox(width: 8),
          Icon(Icons.edit_outlined, size: 20, color: color),
        ],
      ),
    );
  }

  Widget _buildListTile(String imagePath, String title,
      {VoidCallback? onTap, Widget? trailing}) {
    final color = Theme.of(context).colorScheme.onSurface;
    return ListTile(
      leading: Image.asset(imagePath, color: color, width: 30),
      title: Text(title, style: TextStyle(fontSize: 16, color: color)),
      trailing: trailing ??
          (onTap == null
              ? null
              : const Icon(Icons.arrow_forward_ios, size: 16, color: Colors.grey)),
      onTap: onTap,
    );
  }
}
