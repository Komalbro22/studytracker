import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:shimmer/shimmer.dart';
import '../providers/auth_provider.dart';
import '../providers/exam_provider.dart';
import '../providers/plan_provider.dart';
import '../theme.dart';
import '../models/index.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _refreshData();
    });
  }

  Future<void> _refreshData() async {
    final authProvider = context.read<AuthProvider>();
    final examProvider = context.read<ExamProvider>();
    final planProvider = context.read<PlanProvider>();

    if (authProvider.isLoggedIn) {
      await Future.wait([
        examProvider.fetchExams(),
        planProvider.loadOrGeneratePlan(),
      ]);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.background,
      body: Stack(
        children: [
          // Background Glow
          Positioned(
            top: -150,
            left: -100,
            child: Container(
              width: 400,
              height: 400,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: RadialGradient(
                  colors: [
                    AppTheme.primary.withOpacity(0.08),
                    AppTheme.primary.withOpacity(0),
                  ],
                ),
              ),
            ),
          ),
          
          SafeArea(
            child: RefreshIndicator(
              onRefresh: _refreshData,
              color: AppTheme.primary,
              child: SingleChildScrollView(
                physics: const AlwaysScrollableScrollPhysics(),
                padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _buildTopBar(),
                    const SizedBox(height: 24),
                    _buildExamCountdown(),
                    const SizedBox(height: 24),
                    _buildStreakBanner(),
                    const SizedBox(height: 32),
                    _buildDailyPlanSection(),
                    const SizedBox(height: 32),
                    _buildSubjectBreakdown(),
                    const SizedBox(height: 100), // Space for FAB
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => context.push('/study-timer'),
        backgroundColor: AppTheme.primary,
        child: const Icon(Icons.timer_rounded, color: Colors.white),
      ),
    );
  }

  Widget _buildTopBar() {
    return Consumer<AuthProvider>(
      builder: (context, auth, _) {
        final profile = auth.profile;
        final name = profile?.fullName?.split(' ').first ?? 'Student';
        
        return Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Row(
              children: [
                GestureDetector(
                  onTap: () => context.go('/profile'),
                  child: Container(
                    width: 44,
                    height: 44,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      border: Border.all(color: AppTheme.primary.withOpacity(0.5), width: 2),
                      image: profile?.avatarUrl != null && profile!.avatarUrl!.isNotEmpty
                          ? DecorationImage(image: NetworkImage(profile.avatarUrl!), fit: BoxFit.cover)
                          : null,
                      color: AppTheme.surfaceElevated,
                    ),
                    child: profile?.avatarUrl == null || profile!.avatarUrl!.isEmpty
                        ? const Icon(Icons.person_rounded, color: AppTheme.textSecondary)
                        : null,
                  ),
                ),
                const SizedBox(width: 12),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Hi, $name 👋',
                      style: const TextStyle(
                        fontFamily: 'DM Sans',
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                      ),
                    ),
                    Text(
                      DateFormat('EEEE, d MMM').format(DateTime.now()),
                      style: TextStyle(fontFamily: 'Inter', fontSize: 13, color: AppTheme.textSecondary),
                    ),
                  ],
                ),
              ],
            ),
            IconButton(
              onPressed: () => context.push('/notifications'),
              icon: Stack(
                children: [
                  const Icon(Icons.notifications_none_rounded, color: Colors.white, size: 28),
                  // Indigo dot placeholder
                  Positioned(
                    right: 2,
                    top: 2,
                    child: Container(
                      width: 10,
                      height: 10,
                      decoration: BoxDecoration(
                        color: AppTheme.primary,
                        shape: BoxShape.circle,
                        border: Border.all(color: AppTheme.background, width: 2),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        );
      },
    );
  }

  Widget _buildExamCountdown() {
    return Consumer<ExamProvider>(
      builder: (context, examProv, _) {
        if (examProv.isLoading && examProv.exams.isEmpty) return _buildShimmer(height: 180);
        if (examProv.exams.isEmpty) return _buildEmptyExamCard();

        final exam = examProv.exams.first; // Simplified for now
        final daysLeft = exam.examDate.difference(DateTime.now()).inDays;
        
        return Container(
          width: double.infinity,
          padding: const EdgeInsets.all(24),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(24),
            border: Border.all(color: Colors.white.withOpacity(0.1)),
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [
                Colors.white.withOpacity(0.12),
                Colors.white.withOpacity(0.04),
              ],
            ),
          ),
          child: Column(
            children: [
              Text(
                exam.name.toUpperCase(),
                style: TextStyle(
                  fontFamily: 'Inter',
                  fontSize: 12,
                  fontWeight: FontWeight.bold,
                  letterSpacing: 1.5,
                  color: AppTheme.textSecondary,
                ),
              ),
              const SizedBox(height: 16),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.baseline,
                textBaseline: TextBaseline.alphabetic,
                children: [
                  Text(
                    '$daysLeft',
                    style: const TextStyle(
                      fontFamily: 'DM Sans',
                      fontSize: 64,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                    ),
                  ),
                  const SizedBox(width: 8),
                  Text(
                    'days left',
                    style: TextStyle(
                      fontFamily: 'Inter',
                      fontSize: 18,
                      color: AppTheme.textSecondary,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 20),
              ClipRRect(
                borderRadius: BorderRadius.circular(10),
                child: LinearProgressIndicator(
                  value: exam.overallProgress,
                  backgroundColor: Colors.white.withOpacity(0.1),
                  color: AppTheme.accent,
                  minHeight: 10,
                ),
              ),
              const SizedBox(height: 12),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'Overall Progress',
                    style: TextStyle(fontFamily: 'Inter', fontSize: 12, color: AppTheme.textSecondary),
                  ),
                  Text(
                    '${(exam.overallProgress * 100).toInt()}%',
                    style: const TextStyle(fontFamily: 'Inter', fontSize: 12, fontWeight: FontWeight.bold, color: AppTheme.accent),
                  ),
                ],
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildEmptyExamCard() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(32),
      decoration: BoxDecoration(
        color: AppTheme.surface,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: AppTheme.surfaceElevated),
      ),
      child: Column(
        children: [
          Icon(Icons.auto_awesome_rounded, size: 48, color: AppTheme.primary.withOpacity(0.5)),
          const SizedBox(height: 16),
          const Text(
            'No exams track yet',
            style: TextStyle(fontFamily: 'DM Sans', fontSize: 18, fontWeight: FontWeight.bold, color: Colors.white),
          ),
          const SizedBox(height: 8),
          Text(
            'Add your target exam to start personalized AI study planning.',
            textAlign: TextAlign.center,
            style: TextStyle(fontFamily: 'Inter', fontSize: 13, color: AppTheme.textSecondary),
          ),
          const SizedBox(height: 24),
          ElevatedButton(
            onPressed: () => context.push('/add-exam'),
            style: ElevatedButton.styleFrom(backgroundColor: AppTheme.primary),
            child: const Text('Add Exam →', style: TextStyle(fontWeight: FontWeight.bold)),
          ),
        ],
      ),
    );
  }

  Widget _buildStreakBanner() {
    return Consumer<AuthProvider>(
      builder: (context, auth, _) {
        final streak = auth.profile?.currentStreak ?? 0;
        if (streak < 1) return const SizedBox.shrink();

        return Container(
          width: double.infinity,
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          decoration: BoxDecoration(
            color: const Color(0xFFFF9500).withOpacity(0.1),
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: const Color(0xFFFF9500).withOpacity(0.3)),
          ),
          child: Row(
            children: [
              const Text('🔥', style: TextStyle(fontSize: 20)),
              const SizedBox(width: 12),
              Text(
                '$streak Day Streak! Keep the momentum.',
                style: const TextStyle(
                  fontFamily: 'Inter',
                  color: Color(0xFFFF9500),
                  fontWeight: FontWeight.bold,
                  fontSize: 14,
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildDailyPlanSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            const Text(
              'AI Daily Plan',
              style: TextStyle(fontFamily: 'DM Sans', fontSize: 20, fontWeight: FontWeight.bold, color: Colors.white),
            ),
            Text(
              DateFormat('d MMM').format(DateTime.now()),
              style: TextStyle(color: AppTheme.textSecondary, fontWeight: FontWeight.bold),
            ),
          ],
        ),
        const SizedBox(height: 16),
        Consumer<PlanProvider>(
          builder: (context, planProv, _) {
            if (planProv.isLoading && planProv.planItems.isEmpty) return _buildShimmer(height: 100);
            if (planProv.planItems.isEmpty) return _buildEmptyPlanState();

            return Column(
              children: planProv.planItems.map((item) => _buildPlanCard(item)).toList(),
            );
          },
        ),
      ],
    );
  }

  Widget _buildPlanCard(DailyPlanItem item) {
    bool isCompleted = item.isCompleted;
    Color typeColor = item.planType == 'revision' ? AppTheme.accent : (item.planType == 'catch_up' ? AppTheme.warning : AppTheme.primary);
    String typeLabel = item.planType?.toUpperCase() ?? 'NEW STUDY';

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppTheme.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: isCompleted ? Colors.transparent : AppTheme.surfaceElevated),
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                      decoration: BoxDecoration(
                        color: typeColor.withOpacity(0.1),
                        borderRadius: BorderRadius.circular(4),
                      ),
                      child: Text(
                        typeLabel,
                        style: TextStyle(color: typeColor, fontSize: 8, fontWeight: FontWeight.bold, letterSpacing: 0.5),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        item.topic?.name ?? 'Loading Topic...',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontFamily: 'Inter',
                          fontSize: 15,
                          fontWeight: FontWeight.bold,
                          color: isCompleted ? AppTheme.textSecondary : Colors.white,
                          decoration: isCompleted ? TextDecoration.lineThrough : null,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 6),
                Text(
                  '${item.topic?.subject?.name ?? ''} • Est. ${item.topic?.estimatedMinutes ?? 45} mins',
                  style: TextStyle(fontFamily: 'Inter', fontSize: 12, color: AppTheme.textSecondary),
                ),
              ],
            ),
          ),
          if (isCompleted)
            const Icon(Icons.check_circle_rounded, color: AppTheme.accent)
          else
            ElevatedButton(
              onPressed: () => context.push('/study-timer', extra: {'topicId': item.topicId, 'examId': item.examId}),
              style: ElevatedButton.styleFrom(
                backgroundColor: AppTheme.surfaceElevated,
                foregroundColor: AppTheme.primary,
                padding: const EdgeInsets.symmetric(horizontal: 16),
                minimumSize: const Size(64, 32),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
              ),
              child: const Text('Start', style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold)),
            ),
        ],
      ),
    );
  }

  Widget _buildEmptyPlanState() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: AppTheme.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppTheme.surfaceElevated),
      ),
      child: Column(
        children: [
          Text(
            'No study plan for today yet.',
            style: TextStyle(color: AppTheme.textSecondary, fontFamily: 'Inter'),
          ),
          const SizedBox(height: 16),
          ElevatedButton(
            onPressed: () async {
              await context.read<PlanProvider>().generateFreshPlan();
              if (mounted) context.go('/ai-plan');
            },
            style: ElevatedButton.styleFrom(backgroundColor: AppTheme.primary),
            child: const Text('Generate with AI ✨'),
          ),
        ],
      ),
    );
  }

  Widget _buildSubjectBreakdown() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Subject Breakdown',
          style: TextStyle(fontFamily: 'DM Sans', fontSize: 20, fontWeight: FontWeight.bold, color: Colors.white),
        ),
        const SizedBox(height: 16),
        Consumer<ExamProvider>(
          builder: (context, examProvider, _) {
             if (examProvider.isLoading) return _buildShimmer(height: 140);
             if (examProvider.subjects.isEmpty) {
                return Container(
                  padding: const EdgeInsets.all(24),
                  decoration: BoxDecoration(
                    color: AppTheme.surface,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: AppTheme.surfaceElevated),
                  ),
                  child: const Text('No subjects added yet.', style: TextStyle(color: Colors.white70)),
                );
             }
             return SingleChildScrollView(
               scrollDirection: Axis.horizontal,
               child: Row(
                 children: examProvider.subjects.map((subject) {
                   final colorCode = int.tryParse(subject.colorHex?.replaceAll('#', 'FF') ?? 'FF6C63FF') ?? 0xFF6C63FF;
                   final Color color = Color(colorCode);
                   double progress = 0;
                   if (subject.totalTopics > 0) {
                     progress = subject.completedTopics / subject.totalTopics;
                   }
                   return InkWell(
                     onTap: () => context.go('/exam/${examProvider.selectedExam?.id}/subject/${subject.id}'),
                     borderRadius: BorderRadius.circular(20),
                     child: _buildSubjectCard(subject.name, progress, color),
                   );
                 }).toList(),
               ),
             );
          },
        ),
      ],
    );
  }

  Widget _buildSubjectCard(String name, double progress, Color color) {
    return Container(
      width: 140,
      margin: const EdgeInsets.only(right: 16),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppTheme.surface,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppTheme.surfaceElevated),
      ),
      child: Column(
        children: [
          SizedBox(
            height: 60,
            width: 60,
            child: Stack(
              alignment: Alignment.center,
              children: [
                CircularProgressIndicator(
                  value: progress,
                  backgroundColor: AppTheme.surfaceElevated,
                  color: color,
                  strokeWidth: 6,
                ),
                Text(
                  '${(progress * 100).toInt()}%',
                  style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: Colors.white),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          Text(
            name,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(fontFamily: 'Inter', fontSize: 14, fontWeight: FontWeight.bold, color: Colors.white),
          ),
        ],
      ),
    );
  }

  Widget _buildShimmer({required double height}) {
    return Shimmer.fromColors(
      baseColor: AppTheme.surface,
      highlightColor: AppTheme.surfaceElevated,
      child: Container(
        height: height,
        width: double.infinity,
        decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(24)),
      ),
    );
  }
}
