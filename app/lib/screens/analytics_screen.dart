import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:fl_chart/fl_chart.dart';
import '../theme.dart';
import '../providers/analytics_provider.dart';
import '../providers/exam_provider.dart';
import '../providers/auth_provider.dart';

class AnalyticsScreen extends StatefulWidget {
  const AnalyticsScreen({super.key});

  @override
  State<AnalyticsScreen> createState() => _AnalyticsScreenState();
}

class _AnalyticsScreenState extends State<AnalyticsScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final examProv = context.read<ExamProvider>();
      if (examProv.exams.isNotEmpty) {
        context.read<AnalyticsProvider>().fetchAnalytics(examProv.exams.first.id);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.background,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildHeader(),
              const SizedBox(height: 32),
              _buildReadinessHero(),
              const SizedBox(height: 32),
              _buildStudyHeatmap(),
              const SizedBox(height: 32),
              const Text('Subject Distribution', style: TextStyle(fontFamily: 'DM Sans', fontSize: 20, fontWeight: FontWeight.bold, color: Colors.white)),
              const SizedBox(height: 16),
              _buildSubjectChart(),
              const SizedBox(height: 32),
              const Text('Achievements', style: TextStyle(fontFamily: 'DM Sans', fontSize: 20, fontWeight: FontWeight.bold, color: Colors.white)),
              const SizedBox(height: 16),
              _buildAchievementsList(),
              const SizedBox(height: 100),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildHeader() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Analytics',
          style: TextStyle(fontFamily: 'DM Sans', fontSize: 28, fontWeight: FontWeight.bold, color: Colors.white),
        ),
        const SizedBox(height: 4),
        Text(
          'Track your progress and stay consistent.',
          style: TextStyle(fontFamily: 'Inter', fontSize: 13, color: AppTheme.textSecondary),
        ),
      ],
    );
  }

  Widget _buildReadinessHero() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: AppTheme.surface,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: AppTheme.surfaceElevated),
      ),
      child: Row(
        children: [
          SizedBox(
            width: 100,
            height: 100,
            child: Stack(
              alignment: Alignment.center,
              children: [
                CircularProgressIndicator(
                  value: 0.68,
                  strokeWidth: 10,
                  backgroundColor: AppTheme.surfaceElevated,
                  color: AppTheme.primary,
                  strokeCap: StrokeCap.round,
                ),
                const Text(
                  '68%',
                  style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: Colors.white),
                ),
              ],
            ),
          ),
          const SizedBox(width: 24),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Exam Readiness',
                  style: TextStyle(fontFamily: 'DM Sans', fontSize: 18, fontWeight: FontWeight.bold, color: Colors.white),
                ),
                const SizedBox(height: 8),
                Text(
                  'You\',re doing great! Complete 12 more topics to reach 80% readiness.',
                  style: TextStyle(fontFamily: 'Inter', fontSize: 12, color: AppTheme.textSecondary, height: 1.4),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStudyHeatmap() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text('Consistency Heatmap', style: TextStyle(fontFamily: 'DM Sans', fontSize: 20, fontWeight: FontWeight.bold, color: Colors.white)),
        const SizedBox(height: 16),
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(color: AppTheme.surface, borderRadius: BorderRadius.circular(20), border: Border.all(color: AppTheme.surfaceElevated)),
          child: Column(
            children: [
              Wrap(
                spacing: 4,
                runSpacing: 4,
                children: List.generate(35, (index) {
                  // Mock highlighting
                  bool active = [2, 5, 8, 9, 12, 14, 15, 16, 20, 21, 22, 28, 29, 30].contains(index);
                  return Container(
                    width: 16,
                    height: 16,
                    decoration: BoxDecoration(
                      color: active ? AppTheme.primary.withOpacity(0.3 + (index % 5) * 0.1) : AppTheme.surfaceElevated,
                      borderRadius: BorderRadius.circular(3),
                    ),
                  );
                }),
              ),
              const SizedBox(height: 12),
              Row(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  Text('Less', style: TextStyle(fontSize: 10, color: AppTheme.textSecondary)),
                  const SizedBox(width: 4),
                  _buildHeatmapKey(AppTheme.surfaceElevated),
                  _buildHeatmapKey(AppTheme.primary.withOpacity(0.3)),
                  _buildHeatmapKey(AppTheme.primary.withOpacity(0.6)),
                  _buildHeatmapKey(AppTheme.primary),
                  const SizedBox(width: 4),
                  Text('More', style: TextStyle(fontSize: 10, color: AppTheme.textSecondary)),
                ],
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildHeatmapKey(Color color) {
    return Container(
      width: 10,
      height: 10,
      margin: const EdgeInsets.symmetric(horizontal: 2),
      decoration: BoxDecoration(color: color, borderRadius: BorderRadius.circular(2)),
    );
  }

  Widget _buildSubjectChart() {
    return Container(
      height: 200,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(color: AppTheme.surface, borderRadius: BorderRadius.circular(20), border: Border.all(color: AppTheme.surfaceElevated)),
      child: BarChart(
        BarChartData(
          alignment: BarChartAlignment.spaceAround,
          maxY: 20,
          barTouchData: BarTouchData(enabled: false),
          titlesData: FlTitlesData(
            show: true,
            bottomTitles: AxisTitles(
              sideTitles: SideTitles(
                showTitles: true,
                getTitlesWidget: (value, meta) {
                  const titles = ['MA', 'PH', 'CH', 'HI', 'GO'];
                  return Padding(
                    padding: const EdgeInsets.only(top: 8),
                    child: Text(titles[value.toInt() % titles.length], style: TextStyle(color: AppTheme.textSecondary, fontSize: 10, fontWeight: FontWeight.bold)),
                  );
                },
              ),
            ),
            leftTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
            topTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
            rightTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
          ),
          gridData: const FlGridData(show: false),
          borderData: FlBorderData(show: false),
          barGroups: [
            _buildBarGroup(0, 15, AppTheme.primary),
            _buildBarGroup(1, 10, AppTheme.accent),
            _buildBarGroup(2, 18, AppTheme.warning),
            _buildBarGroup(3, 8, AppTheme.amber),
            _buildBarGroup(4, 12, Colors.purpleAccent),
          ],
        ),
      ),
    );
  }

  BarChartGroupData _buildBarGroup(int x, double y, Color color) {
    return BarChartGroupData(
      x: x,
      barRods: [
        BarChartRodData(
          toY: y,
          color: color,
          width: 16,
          borderRadius: const BorderRadius.vertical(top: Radius.circular(4)),
          backDrawRodData: BackgroundBarChartRodData(show: true, toY: 20, color: AppTheme.surfaceElevated),
        ),
      ],
    );
  }

  Widget _buildAchievementsList() {
    return Column(
      children: [
        _buildAchievementTile('Consistency King', 'Maintained a 7-day streak.', Icons.workspace_premium_rounded, AppTheme.amber, true),
        _buildAchievementTile('Early Bird', 'Studied before 6 AM.', Icons.wb_sunny_rounded, Colors.orangeAccent, true),
        _buildAchievementTile('Knowledge Vault', 'Created 100+ flashcards.', Icons.auto_stories_rounded, AppTheme.primary, false),
      ],
    );
  }

  Widget _buildAchievementTile(String title, String desc, IconData icon, Color color, bool isUnlocked) {
    return Opacity(
      opacity: isUnlocked ? 1.0 : 0.5,
      child: Container(
        margin: const EdgeInsets.only(bottom: 12),
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(color: AppTheme.surface, borderRadius: BorderRadius.circular(16), border: Border.all(color: AppTheme.surfaceElevated)),
        child: Row(
          children: [
            Container(width: 44, height: 44, decoration: BoxDecoration(color: color.withOpacity(0.1), borderRadius: BorderRadius.circular(12)), child: Icon(icon, color: color, size: 24)),
            const SizedBox(width: 16),
            Expanded(
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text(title, style: const TextStyle(fontWeight: FontWeight.bold, color: Colors.white)),
                Text(desc, style: TextStyle(fontSize: 12, color: AppTheme.textSecondary)),
              ]),
            ),
            if (isUnlocked) const Icon(Icons.check_circle_rounded, color: AppTheme.accent, size: 20),
          ],
        ),
      ),
    );
  }
}
