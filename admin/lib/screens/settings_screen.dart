import 'package:flutter/material.dart';
import '../theme.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  bool _maintenanceMode = false;
  bool _newSignupsEnabled = true;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(32),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
           const Text('Platform Settings', style: TextStyle(fontSize: 32, fontWeight: FontWeight.bold)),
           const SizedBox(height: 32),

           _buildSection('System Health & Maintenance', [
             _buildSwitchTile('Maintenance Mode', 'Puts the app in Read-only mode for users.', _maintenanceMode, (v) => setState(() => _maintenanceMode = v)),
             _buildSwitchTile('Disable New Signups', 'Prevents new users from creating accounts.', !_newSignupsEnabled, (v) => setState(() => _newSignupsEnabled = !v)),
           ]),
           
           const SizedBox(height: 32),

           _buildSection('Application Configuration', [
             _buildDetailTile('App Version', '1.0.0 (Build 42)'),
             _buildDetailTile('Supabase Region', 'ap-south-1'),
             _buildDetailTile('Max Upload Size', '5.0 MB'),
           ]),
           
           const SizedBox(height: 32),

           _buildSection('Administrative Actions', [
              SizedBox(width: 300, height: 48, child: ElevatedButton.icon(onPressed: () {}, icon: const Icon(Icons.cleaning_services_outlined), label: const Text('Purge Cache'), style: ElevatedButton.styleFrom(backgroundColor: AppTheme.warning.withOpacity(0.1), foregroundColor: AppTheme.warning))),
              const SizedBox(height: 16),
              SizedBox(width: 300, height: 48, child: ElevatedButton.icon(onPressed: () {}, icon: const Icon(Icons.backup_outlined), label: const Text('Manual Database Backup'))),
           ]),
        ],
      ),
    );
  }

  Widget _buildSection(String title, List<Widget> children) {
    return Container(
      padding: const EdgeInsets.all(32),
      decoration: BoxDecoration(color: AppTheme.sidebar, borderRadius: BorderRadius.circular(16), border: Border.all(color: AppTheme.surfaceElevated)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
          const SizedBox(height: 24),
          ...children,
        ],
      ),
    );
  }

  Widget _buildSwitchTile(String title, String subtitle, bool value, ValueChanged<bool> onChanged) {
    return Column(
      children: [
        SwitchListTile(
          title: Text(title, style: const TextStyle(fontWeight: FontWeight.bold)),
          subtitle: Text(subtitle, style: const TextStyle(color: AppTheme.textSecondary, fontSize: 12)),
          value: value,
          onChanged: onChanged,
          activeColor: AppTheme.primary,
          contentPadding: EdgeInsets.zero,
        ),
        const Divider(color: Colors.white10),
      ],
    );
  }

  Widget _buildDetailTile(String title, String value) {
    return Column(
      children: [
        ListTile(
          title: Text(title, style: const TextStyle(fontWeight: FontWeight.bold)),
          trailing: Text(value, style: const TextStyle(color: AppTheme.textSecondary)),
          contentPadding: EdgeInsets.zero,
        ),
        const Divider(color: Colors.white10),
      ],
    );
  }
}
