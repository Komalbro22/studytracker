import 'package:flutter/material.dart';
import '../theme.dart';

class AnnouncementsScreen extends StatefulWidget {
  const AnnouncementsScreen({super.key});

  @override
  State<AnnouncementsScreen> createState() => _AnnouncementsScreenState();
}

class _AnnouncementsScreenState extends State<AnnouncementsScreen> {
  final _titleController = TextEditingController();
  final _bodyController = TextEditingController();
  String _type = 'Announcement';
  String _target = 'All Users';

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(32),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
           const Text('Announcements', style: TextStyle(fontSize: 32, fontWeight: FontWeight.bold)),
           const SizedBox(height: 32),
           
           _buildComposeSection(),
           const SizedBox(height: 48),
           _buildHistorySection(),
        ],
      ),
    );
  }

  Widget _buildComposeSection() {
    return Container(
      padding: const EdgeInsets.all(32),
      decoration: BoxDecoration(color: AppTheme.sidebar, borderRadius: BorderRadius.circular(16), border: Border.all(color: AppTheme.surfaceElevated)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('Compose Announcement', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
          const SizedBox(height: 24),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                flex: 2,
                child: Column(
                  children: [
                    TextField(controller: _titleController, decoration: const InputDecoration(labelText: 'Title', hintText: 'Enter announcement title...')),
                    const SizedBox(height: 16),
                    TextField(controller: _bodyController, maxLines: 5, decoration: const InputDecoration(labelText: 'Body Content', hintText: 'Enter announcement message...')),
                  ],
                ),
              ),
              const SizedBox(width: 32),
              Expanded(
                child: Column(
                   children: [
                     DropdownButtonFormField<String>(
                        value: _type,
                        items: ['Announcement', 'Alert', 'Feature Update', 'Maintenance'].map((t) => DropdownMenuItem(value: t, child: Text(t))).toList(),
                        onChanged: (v) => setState(() => _type = v!),
                        decoration: const InputDecoration(labelText: 'Type'),
                     ),
                     const SizedBox(height: 16),
                      DropdownButtonFormField<String>(
                        value: _target,
                        items: ['All Users', 'Active Users', 'Specific User'].map((t) => DropdownMenuItem(value: t, child: Text(t))).toList(),
                        onChanged: (v) => setState(() => _target = v!),
                        decoration: const InputDecoration(labelText: 'Target Audience'),
                     ),
                     const SizedBox(height: 32),
                     SizedBox(width: double.infinity, height: 56, child: ElevatedButton(onPressed: _send, child: const Text('Send to All Users'))),
                   ],
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildHistorySection() {
    return Expanded(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('History', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
          const SizedBox(height: 16),
          Expanded(
            child: Container(
              decoration: BoxDecoration(color: AppTheme.sidebar, borderRadius: BorderRadius.circular(16), border: Border.all(color: AppTheme.surfaceElevated)),
              child: ListView.separated(
                itemCount: 5,
                separatorBuilder: (_, __) => const Divider(color: Colors.white10),
                itemBuilder: (context, index) => ListTile(
                   leading: CircleAvatar(backgroundColor: AppTheme.surfaceElevated, child: const Icon(Icons.campaign, color: AppTheme.primary, size: 18)),
                   title: Text('Announcement #${index + 1}', style: const TextStyle(fontWeight: FontWeight.bold)),
                   subtitle: const Text('Target: All Users · Sent 2 days ago', style: TextStyle(color: AppTheme.textSecondary, fontSize: 12)),
                   trailing: IconButton(icon: const Icon(Icons.delete_outline, color: AppTheme.warning, size: 20), onPressed: () {}),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  void _send() {
    if (_titleController.text.isEmpty || _bodyController.text.isEmpty) return;
    ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Announcement sent to users successfully!')));
    _titleController.clear();
    _bodyController.clear();
  }
}
