import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:drowsiness_detection_app/core/constants/app_colors.dart';
import 'package:drowsiness_detection_app/core/constants/app_strings.dart';
import 'package:drowsiness_detection_app/core/utils/sound_helper.dart';
import 'package:drowsiness_detection_app/core/utils/vibration_helper.dart';
import 'package:drowsiness_detection_app/data/repositories/auth_repository.dart';

/// Settings page
class SettingsPage extends StatefulWidget {
  const SettingsPage({super.key});

  @override
  State<SettingsPage> createState() => _SettingsPageState();
}

class _SettingsPageState extends State<SettingsPage> {
  bool _soundEnabled = true;
  bool _vibrationEnabled = true;
  bool _useFrontCamera = true;

  @override
  void initState() {
    super.initState();
    _loadSettings();
  }

  Future<void> _loadSettings() async {
    final prefs = await SharedPreferences.getInstance();
    setState(() {
      _soundEnabled = prefs.getBool('sound_enabled') ?? true;
      _vibrationEnabled = prefs.getBool('vibration_enabled') ?? true;
      _useFrontCamera = prefs.getBool('use_front_camera') ?? true;
    });

    // Apply settings
    if (_soundEnabled) {
      SoundHelper.enable();
    } else {
      SoundHelper.disable();
    }

    if (_vibrationEnabled) {
      VibrationHelper.enable();
    } else {
      VibrationHelper.disable();
    }
  }

  Future<void> _saveSetting(String key, bool value) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(key, value);
  }

  Future<void> _logout() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Đăng xuất'),
        content: const Text('Bạn có chắc chắn muốn đăng xuất?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text(AppStrings.cancel),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text(AppStrings.confirm),
          ),
        ],
      ),
    );

    if (confirmed == true && mounted) {
      await AuthRepository().logout();
      if (mounted) {
        context.go('/login');
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(AppStrings.settings),
      ),
      body: ListView(
        children: [
          // Alert Settings Section
          const _SectionHeader(title: 'Cài đặt cảnh báo'),
          SwitchListTile(
            title: const Text(AppStrings.soundAlert),
            subtitle: const Text('Phát âm thanh khi phát hiện buồn ngủ'),
            value: _soundEnabled,
            onChanged: (value) {
              setState(() => _soundEnabled = value);
              _saveSetting('sound_enabled', value);
              if (value) {
                SoundHelper.enable();
              } else {
                SoundHelper.disable();
              }
            },
          ),
          SwitchListTile(
            title: const Text(AppStrings.vibrationAlert),
            subtitle: const Text('Rung khi phát hiện buồn ngủ'),
            value: _vibrationEnabled,
            onChanged: (value) {
              setState(() => _vibrationEnabled = value);
              _saveSetting('vibration_enabled', value);
              if (value) {
                VibrationHelper.enable();
              } else {
                VibrationHelper.disable();
              }
            },
          ),

          const Divider(),

          // Camera Settings Section
          const _SectionHeader(title: 'Cài đặt camera'),
          SwitchListTile(
            title: const Text(AppStrings.cameraSelection),
            subtitle: Text(_useFrontCamera ? AppStrings.frontCamera : AppStrings.backCamera),
            value: _useFrontCamera,
            onChanged: (value) {
              setState(() => _useFrontCamera = value);
              _saveSetting('use_front_camera', value);
            },
          ),

          const Divider(),

          // Account Section
          const _SectionHeader(title: 'Tài khoản'),
          ListTile(
            leading: const Icon(Icons.person),
            title: const Text(AppStrings.profile),
            trailing: const Icon(Icons.chevron_right),
            onTap: () {
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('Tính năng đang được phát triển')),
              );
            },
          ),
          ListTile(
            leading: const Icon(Icons.contacts),
            title: const Text(AppStrings.emergencyContacts),
            trailing: const Icon(Icons.chevron_right),
            onTap: () {
              context.push('/contacts');
            },
          ),

          const Divider(),

          // Logout
          ListTile(
            leading: const Icon(Icons.logout, color: AppColors.accentRed),
            title: const Text(
              AppStrings.logout,
              style: TextStyle(color: AppColors.accentRed),
            ),
            onTap: _logout,
          ),
        ],
      ),
    );
  }
}

class _SectionHeader extends StatelessWidget {
  final String title;

  const _SectionHeader({required this.title});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
      child: Text(
        title,
        style: Theme.of(context).textTheme.titleMedium?.copyWith(
              color: AppColors.primaryBlue,
              fontWeight: FontWeight.bold,
            ),
      ),
    );
  }
}
