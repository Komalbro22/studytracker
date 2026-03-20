import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import '../theme.dart';

class NotificationsScreen extends StatelessWidget {
  const NotificationsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.background,
      appBar: AppBar(
        title: const Text('Notifications', style: TextStyle(fontFamily: 'DM Sans', fontWeight: FontWeight.bold)),
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new_rounded, size: 20),
          onPressed: () => context.pop(),
        ),
        actions: [
          TextButton(onPressed: () {}, child: const Text('Clear All', style: TextStyle(color: AppTheme.primary))),
        ],
      ),
      body: ListView.builder(
        padding: const EdgeInsets.all(20),
        itemCount: 5,
        itemBuilder: (context, index) {
          return _buildNotificationTile(index);
        },
      ),
    );
  }

  Widget _buildNotificationTile(int index) {
    final types = [
      {'icon': Icons.auto_awesome_rounded, 'color': AppTheme.primary, 'label': 'AI Plan Ready', 'desc': 'Your personalized plan for today has been generated.'},
      {'icon': Icons.workspace_premium_rounded, 'color': AppTheme.amber, 'label': 'New Achievement', 'desc': 'You\'ve unlocked "7 Day Streak"! 🎉'},
      {'icon': Icons.warning_amber_rounded, 'color': AppTheme.warning, 'label': 'Behind Schedule', 'desc': 'You have 3 topics at risk in Mathematics.'},
      {'icon': Icons.info_outline_rounded, 'color': AppTheme.accent, 'label': 'Weekly Digest', 'desc': 'You studied for 18 hours last week. Great job!'},
      {'icon': Icons.calendar_today_rounded, 'color': AppTheme.primary, 'label': 'Exam Reminder', 'desc': 'CA Inter Exam is approaching in 47 days.'},
    ];

    final type = types[index % types.length];

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppTheme.surface,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppTheme.surfaceElevated),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(color: (type['color'] as Color).withOpacity(0.1), borderRadius: BorderRadius.circular(10)),
            child: Icon(type['icon'] as IconData, color: type['color'] as Color, size: 20),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(type['label'] as String, style: const TextStyle(fontWeight: FontWeight.bold, color: Colors.white, fontSize: 14)),
                    Text(DateFormat('hh:mm a').format(DateTime.now().subtract(Duration(hours: index * 2))), style: TextStyle(fontSize: 10, color: AppTheme.textSecondary)),
                  ],
                ),
                const SizedBox(height: 6),
                Text(type['desc'] as String, style: TextStyle(fontSize: 12, color: AppTheme.textSecondary, height: 1.4)),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
