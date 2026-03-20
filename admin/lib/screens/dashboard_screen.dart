import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import 'package:go_router/go_router.dart';
import '../providers/dashboard_provider.dart';
import '../widgets/stat_card.dart';
import '../theme.dart';

class DashboardScreen extends StatefulWidget {
  const DashboardScreen({super.key});

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<DashboardProvider>().fetchDashboardStats();
    });
  }

  @override
  Widget build(BuildContext context) {
    final dashboard = context.watch<DashboardProvider>();
    final stats = dashboard.stats;

    return RefreshIndicator(
      onRefresh: dashboard.refresh,
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(32),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'App Overview',
              style: TextStyle(fontSize: 32, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 32),

            // Stat Cards Grid
            GridView.count(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              crossAxisCount: 4,
              crossAxisSpacing: 24,
              mainAxisSpacing: 24,
              childAspectRatio: 1.6,
              children: [
                StatCard(
                  title: 'Total Users',
                  value: (stats['total_users'] ?? 0).toString(),
                  icon: Icons.people,
                  accentColor: AppTheme.primary,
                  subtitle: '+${stats['new_users_week'] ?? 0} this week',
                ),
                StatCard(
                  title: 'Active Exams',
                  value: (stats['active_exams'] ?? 0).toString(),
                  icon: Icons.book_outlined,
                  accentColor: AppTheme.accent,
                ),
                StatCard(
                  title: 'Templates Published',
                  value: (stats['published_templates'] ?? 0).toString(),
                  icon: Icons.library_books,
                  accentColor: AppTheme.amber,
                ),
                StatCard(
                  title: 'Pending Approvals',
                  value: (stats['pending_approvals'] ?? 0).toString(),
                  icon: Icons.pending_actions,
                  accentColor: AppTheme.warning,
                  onTap: () => context.go('/templates?filter=pending'),
                  isPulsing: (stats['pending_approvals'] ?? 0) > 0,
                ),
              ],
            ),

            const SizedBox(height: 48),

            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Quick Activity Feed
                Expanded(
                  flex: 3,
                  child: _buildRecentActivitySection(dashboard),
                ),
                const SizedBox(width: 32),
                // Quick Stats
                Expanded(
                  flex: 2,
                  child: _buildQuickDailyStats(stats),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildRecentActivitySection(DashboardProvider dashboard) {
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: AppTheme.sidebar,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppTheme.surfaceElevated),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text('Recent Activity', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
              TextButton(
                onPressed: () {}, // Link to notifications screen
                child: const Text('View All', style: TextStyle(color: AppTheme.primary)),
              ),
            ],
          ),
          const SizedBox(height: 16),
          if (dashboard.isLoading)
            const Center(child: Padding(padding: EdgeInsets.all(32.0), child: CircularProgressIndicator()))
          else if (dashboard.recentActivity.isEmpty)
            const Center(child: Padding(padding: EdgeInsets.all(32.0), child: Text('No recent activity.', style: TextStyle(color: AppTheme.textSecondary))))
          else
            ListView.separated(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: dashboard.recentActivity.length,
              separatorBuilder: (_, __) => const Divider(color: Colors.white10),
              itemBuilder: (context, index) {
                final activity = dashboard.recentActivity[index];
                final type = activity['type'] as String? ?? 'info';
                final color = type == 'achievement' ? AppTheme.amber : (type == 'alert' ? AppTheme.warning : AppTheme.accent);
                final sentAt = activity['sent_at'] != null ? DateTime.tryParse(activity['sent_at']) : null;

                return Padding(
                  padding: const EdgeInsets.symmetric(vertical: 8),
                  child: Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(8),
                        decoration: BoxDecoration(color: color.withOpacity(0.1), shape: BoxShape.circle),
                        child: Icon(Icons.notifications_outlined, color: color, size: 16),
                      ),
                      const SizedBox(width: 16),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(activity['title'] ?? '-', style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 14)),
                            Text(activity['body'] ?? '-', style: const TextStyle(color: AppTheme.textSecondary, fontSize: 12), maxLines: 1, overflow: TextOverflow.ellipsis),
                          ],
                        ),
                      ),
                      const SizedBox(width: 16),
                      Text(
                        sentAt != null ? DateFormat.Hm().format(sentAt) : '-',
                        style: const TextStyle(color: AppTheme.textSecondary, fontSize: 12),
                      ),
                    ],
                  ),
                );
              },
            ),
        ],
      ),
    );
  }

  Widget _buildQuickDailyStats(Map<String, dynamic> stats) {
    return Column(
      children: [
        _buildMiniStatCard('Sessions Today', stats['sessions_today']?.toString() ?? '0', Icons.timer_outlined, AppTheme.accent),
        const SizedBox(height: 16),
        _buildMiniStatCard('Topics Done Today', stats['topics_today']?.toString() ?? '0', Icons.check_circle_outline, AppTheme.primary),
        const SizedBox(height: 16),
        _buildMiniStatCard('New Users (24h)', stats['new_users_week']?.toString() ?? '0', Icons.person_add_outlined, Colors.blue),
      ],
    );
  }

  Widget _buildMiniStatCard(String label, String value, IconData icon, Color color) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: AppTheme.sidebar,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppTheme.surfaceElevated),
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(color: color.withOpacity(0.1), borderRadius: BorderRadius.circular(12)),
            child: Icon(icon, color: color),
          ),
          const SizedBox(width: 16),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(value, style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: Colors.white)),
              Text(label, style: const TextStyle(color: AppTheme.textSecondary, fontSize: 12)),
            ],
          ),
        ],
      ),
    );
  }
}
