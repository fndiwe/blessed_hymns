import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/settings_provider.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  @override
  Widget build(BuildContext context) {
    final settingsProvider = context.watch<SettingsProvider>();

    return Scaffold(
      appBar: AppBar(title: const Text('Settings')),
      body: ListView(
        padding: const EdgeInsets.all(16.0),
        children: [
          // Theme Setting
          _buildSectionTitle('Appearance'),
          const SizedBox(height: 12),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Theme',
                    style: TextStyle(fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 12),
                  RadioGroup<AppThemeMode>(
                    groupValue: settingsProvider.themeMode,
                    onChanged: (value) {
                      if (value != null) {
                        settingsProvider.setThemeMode(value);
                      }
                    },
                    child: Column(
                      children: [
                        ...[
                          AppThemeMode.system,
                          AppThemeMode.light,
                          AppThemeMode.dark,
                        ].map((mode) {
                          return RadioListTile<AppThemeMode>(
                            title: Text(
                              mode.name[0].toUpperCase() +
                                  mode.name.substring(1),
                            ),
                            value: mode,
                            selected: mode == settingsProvider.themeMode,
                            contentPadding: EdgeInsets.zero,
                          );
                        }),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSectionTitle(String title) {
    return Text(
      title,
      style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
    );
  }
}
