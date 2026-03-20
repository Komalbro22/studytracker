import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import '../theme.dart';
import '../providers/plan_provider.dart';
import '../providers/exam_provider.dart';
import '../models/index.dart';

class AiPlannerScreen extends StatefulWidget {
  const AiPlannerScreen({super.key});

  @override
  State<AiPlannerScreen> createState() => _AiPlannerScreenState();
}

class _AiPlannerScreenState extends State<AiPlannerScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<PlanProvider>().loadOrGeneratePlan();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.background,
      body: CustomScrollView(
        slivers: [
          _buildAppBar(),
          SliverPadding(
            padding: const EdgeInsets.all(24),
            sliver: SliverList(
              delegate: SliverChildListDelegate([
                _buildTimelineHero(),
                const SizedBox(height: 32),
                _buildPlanControls(),
                const SizedBox(height: 32),
                const Text(
                  'Upcoming Schedule',
                  style: TextStyle(fontFamily: 'DM Sans', fontSize: 20, fontWeight: FontWeight.bold, color: Colors.white),
                ),
                const SizedBox(height: 16),
                _buildUpcomingPlanList(),
              ]),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildAppBar() {
    return SliverAppBar(
      pinned: true,
      backgroundColor: AppTheme.background,
      title: const Text('AI Study Roadmap', style: TextStyle(fontFamily: 'DM Sans', fontWeight: FontWeight.bold)),
      leading: IconButton(
        icon: const Icon(Icons.arrow_back_ios_new_rounded, size: 20),
        onPressed: () => context.pop(),
      ),
    );
  }

  Widget _buildTimelineHero() {
    return Consumer<ExamProvider>(
      builder: (context, examProv, _) {
        final exam = examProv.exams.isNotEmpty ? examProv.exams.first : null;
        if (exam == null) return const SizedBox.shrink();

        final daysLeft = exam.examDate.difference(DateTime.now()).inDays;
        
        return Container(
          padding: const EdgeInsets.all(24),
          decoration: BoxDecoration(
            color: AppTheme.surface,
            borderRadius: BorderRadius.circular(24),
            border: Border.all(color: AppTheme.surfaceElevated),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  const Icon(Icons.auto_awesome_rounded, color: AppTheme.primary, size: 24),
                  const SizedBox(width: 12),
                  Text(
                    '90-Day Efficiency Plan',
                    style: TextStyle(fontFamily: 'Inter', fontSize: 14, fontWeight: FontWeight.bold, color: AppTheme.primary),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              Text(
                'Focusing on high-weightage topics first to secure your ${exam.targetRevisions}x revision goal.',
                style: const TextStyle(color: Colors.white, fontSize: 16, height: 1.5),
              ),
              const SizedBox(height: 24),
              Row(
                children: [
                  _buildStat('Days Left', '$daysLeft'),
                  _buildStat('Progress', '${(exam.overallProgress * 100).toInt()}%'),
                  _buildStat('Topics', '3 new today'),
                ],
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildStat(String label, String value) {
    return Expanded(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label, style: TextStyle(fontSize: 10, color: AppTheme.textSecondary, letterSpacing: 1)),
          const SizedBox(height: 4),
          Text(value, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.white)),
        ],
      ),
    );
  }

  Widget _buildPlanControls() {
    return Row(
      children: [
        Expanded(
          child: ElevatedButton.icon(
            onPressed: () {}, // TODO: AI Adjust
            icon: const Icon(Icons.tune_rounded, size: 18),
            label: const Text('Adjust Schedule'),
            style: ElevatedButton.styleFrom(
              backgroundColor: AppTheme.surfaceElevated,
              foregroundColor: Colors.white,
            ),
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: ElevatedButton.icon(
            onPressed: () => context.read<PlanProvider>().generateFreshPlan(),
            icon: const Icon(Icons.refresh_rounded, size: 18),
            label: const Text('Regenerate All'),
            style: ElevatedButton.styleFrom(
              backgroundColor: AppTheme.primary.withOpacity(0.1),
              foregroundColor: AppTheme.primary,
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildUpcomingPlanList() {
    return Consumer<PlanProvider>(
      builder: (context, planProv, _) {
        if (planProv.isLoading) {
          return const Center(child: Padding(
            padding: EdgeInsets.all(32.0),
            child: CircularProgressIndicator(color: AppTheme.primary),
          ));
        }

        if (planProv.planItems.isEmpty) {
          return Center(
            child: Padding(
              padding: const EdgeInsets.all(40.0),
              child: Text('No plan items found.', style: TextStyle(color: AppTheme.textSecondary)),
            ),
          );
        }

        // Group items by date (simplified for display)
        return Column(
          children: planProv.planItems.map((item) => _buildPlanItemTile(item)).toList(),
        );
      },
    );
  }

  Widget _buildPlanItemTile(DailyPlanItem item) {
    final bool isCompleted = item.isCompleted;
    final String type = item.planType ?? 'New Study';
    final Color typeColor = type == 'revision' ? AppTheme.accent : AppTheme.primary;

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppTheme.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppTheme.surfaceElevated),
      ),
      child: Row(
        children: [
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: typeColor.withOpacity(0.1),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(
              type == 'revision' ? Icons.history_rounded : Icons.menu_book_rounded,
              color: typeColor,
              size: 20,
            ),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  item.topic?.name ?? 'Loading...',
                  style: TextStyle(
                    fontWeight: FontWeight.bold, 
                    color: isCompleted ? AppTheme.textSecondary : Colors.white,
                    decoration: isCompleted ? TextDecoration.lineThrough : null,
                  ),
                ),
                Text(
                  '${item.topic?.chapter?.name} • ${item.topic?.estimatedMinutes} mins',
                  style: TextStyle(fontSize: 12, color: AppTheme.textSecondary),
                ),
              ],
            ),
          ),
          if (isCompleted)
            const Icon(Icons.check_circle_rounded, color: AppTheme.accent)
          else
            const Icon(Icons.chevron_right_rounded, color: AppTheme.surfaceElevated),
        ],
      ),
    );
  }
}
