import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../services/services.dart';
import '../theme/app_theme.dart';

/// The settings screen.
class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: AppColors.gameBackgroundGradient,
        ),
        child: SafeArea(
          child: Column(
            children: [
              // Header
              Padding(
                padding: const EdgeInsets.all(16),
                child: Row(
                  children: [
                    IconButton(
                      icon: const Icon(Icons.arrow_back, color: Colors.white),
                      onPressed: () => Navigator.pop(context),
                    ),
                    const Expanded(
                      child: Text(
                        'Settings',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 24,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                    const SizedBox(width: 48), // Balance the back button
                  ],
                ),
              ),

              Expanded(
                child: Consumer2<StorageService, AudioService>(
                  builder: (context, storage, audio, child) {
                    return ListView(
                      padding: const EdgeInsets.all(16),
                      children: [
                        _buildSection('Audio', [
                          _buildSwitchTile(
                            'Sound Effects',
                            Icons.volume_up,
                            storage.soundEnabled,
                            (value) {
                              storage.setSoundEnabled(value);
                              audio.setSoundEnabled(value);
                            },
                          ),
                          _buildSwitchTile(
                            'Music',
                            Icons.music_note,
                            storage.musicEnabled,
                            (value) {
                              storage.setMusicEnabled(value);
                              audio.setMusicEnabled(value);
                            },
                          ),
                          _buildSwitchTile(
                            'Haptics',
                            Icons.vibration,
                            storage.hapticsEnabled,
                            (value) => storage.setHapticsEnabled(value),
                          ),
                        ]),
                        const SizedBox(height: 24),
                        _buildSection('Appearance', [
                          _buildSwitchTile(
                            'Dark Mode',
                            Icons.dark_mode,
                            storage.darkMode,
                            (value) => storage.setDarkMode(value),
                          ),
                        ]),
                        const SizedBox(height: 24),
                        _buildSection('Data', [
                          _buildActionTile(
                            'Reset Statistics',
                            Icons.delete_outline,
                            Colors.red,
                            () => _confirmResetStats(context, storage),
                          ),
                        ]),
                        const SizedBox(height: 24),
                        _buildSection('About', [
                          _buildInfoTile(
                            'Version',
                            '1.0.0',
                            Icons.info_outline,
                          ),
                        ]),
                      ],
                    );
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildSection(String title, List<Widget> children) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.only(left: 8, bottom: 8),
          child: Text(
            title,
            style: TextStyle(
              color: Colors.white.withOpacity(0.7),
              fontSize: 14,
              fontWeight: FontWeight.w600,
              letterSpacing: 1,
            ),
          ),
        ),
        Container(
          decoration: BoxDecoration(
            color: Colors.white.withOpacity(0.1),
            borderRadius: BorderRadius.circular(16),
          ),
          child: Column(children: children),
        ),
      ],
    );
  }

  Widget _buildSwitchTile(
    String title,
    IconData icon,
    bool value,
    ValueChanged<bool> onChanged,
  ) {
    return ListTile(
      leading: Icon(icon, color: AppColors.primaryLight),
      title: Text(title, style: const TextStyle(color: Colors.white)),
      trailing: Switch(
        value: value,
        onChanged: onChanged,
        activeColor: AppColors.primary,
      ),
    );
  }

  Widget _buildActionTile(
    String title,
    IconData icon,
    Color color,
    VoidCallback onTap,
  ) {
    return ListTile(
      leading: Icon(icon, color: color),
      title: Text(title, style: TextStyle(color: color)),
      trailing: Icon(Icons.chevron_right, color: color),
      onTap: onTap,
    );
  }

  Widget _buildInfoTile(String title, String value, IconData icon) {
    return ListTile(
      leading: Icon(icon, color: AppColors.primaryLight),
      title: Text(title, style: const TextStyle(color: Colors.white)),
      trailing: Text(
        value,
        style: TextStyle(color: Colors.white.withOpacity(0.7)),
      ),
    );
  }

  void _confirmResetStats(BuildContext context, StorageService storage) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: AppColors.surfaceDark,
        title: const Text(
          'Reset Statistics?',
          style: TextStyle(color: Colors.white),
        ),
        content: const Text(
          'This will permanently delete all your game statistics. This action cannot be undone.',
          style: TextStyle(color: Colors.white70),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () {
              storage.resetStats();
              Navigator.pop(context);
              ScaffoldMessenger.of(
                context,
              ).showSnackBar(const SnackBar(content: Text('Statistics reset')));
            },
            child: const Text('Reset', style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );
  }
}
