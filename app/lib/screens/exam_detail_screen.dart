import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:go_router/go_router.dart';
import '../theme.dart';
import '../providers/exam_provider.dart';
import '../models/index.dart';

class ExamDetailScreen extends StatefulWidget {
  final String examId;
  const ExamDetailScreen({super.key, required this.examId});

  @override
  State<ExamDetailScreen> createState() => _ExamDetailScreenState();
}

class _ExamDetailScreenState extends State<ExamDetailScreen> {
  @override
  void initState() {
    super.initState();
    _loadData();
  }

  void _loadData() {
    context.read<ExamProvider>().fetchSubjectsForExam(widget.examId);
  }

  @override
  Widget build(BuildContext context) {
    final examProv = context.watch<ExamProvider>();
    final exam = examProv.exams.firstWhere((e) => e.id == widget.examId, orElse: () => Exam(id: '', userId: '', name: 'Loading...', examDate: DateTime.now()));

    return Scaffold(
      backgroundColor: AppTheme.background,
      body: CustomScrollView(
        slivers: [
          _buildAppBar(exam),
          _buildStatsSection(exam),
          const SliverToBoxAdapter(child: Padding(
            padding: EdgeInsets.symmetric(horizontal: 24, vertical: 16),
            child: Text('SUBJECTS', style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: AppTheme.textSecondary, letterSpacing: 1.5)),
          )),
          _buildSubjectList(examProv.subjects),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () {}, // TODO: Add Subject
        backgroundColor: AppTheme.primary,
        child: const Icon(Icons.add_rounded, color: Colors.white),
      ),
    );
  }

  Widget _buildAppBar(Exam exam) {
    return SliverAppBar(
      pinned: true,
      backgroundColor: AppTheme.background,
      title: Text(exam.name, style: const TextStyle(fontFamily: 'DM Sans', fontWeight: FontWeight.bold)),
      leading: IconButton(
        icon: const Icon(Icons.arrow_back_ios_new_rounded, size: 20),
        onPressed: () => context.pop(),
      ),
    );
  }

  Widget _buildStatsSection(Exam exam) {
    return SliverToBoxAdapter(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Container(
          padding: const EdgeInsets.all(24),
          decoration: BoxDecoration(color: AppTheme.surface, borderRadius: BorderRadius.circular(24), border: Border.all(color: AppTheme.surfaceElevated)),
          child: Column(
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  _buildStatItem('${exam.examDate.difference(DateTime.now()).inDays}', 'DAYS TO EXAM'),
                  _buildStatItem('${(exam.overallProgress * 100).toInt()}%', 'COMPLETED'),
                ],
              ),
              const SizedBox(height: 24),
              ClipRRect(
                borderRadius: BorderRadius.circular(10),
                child: LinearProgressIndicator(
                  value: exam.overallProgress,
                  backgroundColor: AppTheme.surfaceElevated,
                  color: AppTheme.accent,
                  minHeight: 12,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildStatItem(String value, String label) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(value, style: const TextStyle(fontSize: 28, fontWeight: FontWeight.bold, color: Colors.white)),
        Text(label, style: TextStyle(fontSize: 10, color: AppTheme.textSecondary, letterSpacing: 1)),
      ],
    );
  }

  Widget _buildSubjectList(List<Subject> subjects) {
    if (subjects.isEmpty) {
      return const SliverFillRemaining(child: Center(child: Text('No subjects added yet.', style: TextStyle(color: AppTheme.textSecondary))));
    }

    return SliverPadding(
      padding: const EdgeInsets.symmetric(horizontal: 24),
      sliver: SliverList(
        delegate: SliverChildBuilderDelegate(
          (context, index) {
            final sub = subjects[index];
            return GestureDetector(
              onTap: () => context.push('/exam/${widget.examId}/subject/${sub.id}'),
              child: Container(
                margin: const EdgeInsets.only(bottom: 12),
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(color: AppTheme.surface, borderRadius: BorderRadius.circular(16), border: Border.all(color: AppTheme.surfaceElevated)),
                child: Row(
                  children: [
                    Container(width: 8, height: 40, decoration: BoxDecoration(color: AppTheme.primary, borderRadius: BorderRadius.circular(4))),
                    const SizedBox(width: 16),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(sub.name, style: const TextStyle(fontWeight: FontWeight.bold, color: Colors.white)),
                          Text('${(sub.weightage * 100).toInt()}% of Exam', style: TextStyle(fontSize: 12, color: AppTheme.textSecondary)),
                        ],
                      ),
                    ),
                    const Icon(Icons.arrow_forward_ios_rounded, size: 14, color: AppTheme.surfaceElevated),
                  ],
                ),
              ),
            );
          },
          childCount: subjects.length,
        ),
      ),
    );
  }
}
