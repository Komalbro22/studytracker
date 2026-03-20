import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:go_router/go_router.dart';
import '../theme.dart';
import '../providers/exam_provider.dart';
import '../models/index.dart';

class SubjectDetailScreen extends StatefulWidget {
  final String examId;
  final String subjectId;

  const SubjectDetailScreen({
    super.key,
    required this.examId,
    required this.subjectId,
  });

  @override
  State<SubjectDetailScreen> createState() => _SubjectDetailScreenState();
}

class _SubjectDetailScreenState extends State<SubjectDetailScreen> {
  Subject? _subject;
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  Future<void> _loadData() async {
    final examProv = context.read<ExamProvider>();
    
    // Find subject in current list or fetch
    if (examProv.subjects.isEmpty) {
      await examProv.fetchSubjectsForExam(widget.examId);
    }
    
    _subject = examProv.subjects.firstWhere((s) => s.id == widget.subjectId);
    
    // Fetch chapters
    await examProv.fetchChaptersForSubject(widget.subjectId);
    
    // For each chapter, fetch topics (simplified: fetch all topics for exam and filter, or fetch per chapter)
    final chapters = examProv.chaptersBySubject[widget.subjectId] ?? [];
    for (var chap in chapters) {
      await examProv.fetchTopicsForChapter(chap.id);
    }

    if (mounted) setState(() => _isLoading = false);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.background,
      body: _isLoading 
          ? const Center(child: CircularProgressIndicator(color: AppTheme.primary))
          : CustomScrollView(
              slivers: [
                _buildSliverAppBar(),
                _buildChapterList(),
              ],
            ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () {
          // TODO: AI Chat for this subject
        },
        backgroundColor: AppTheme.primary,
        icon: const Icon(Icons.auto_awesome_rounded),
        label: const Text('Ask Gemini', style: TextStyle(fontWeight: FontWeight.bold)),
      ),
    );
  }

  Widget _buildSliverAppBar() {
    return SliverAppBar(
      expandedHeight: 200,
      pinned: true,
      backgroundColor: AppTheme.background,
      flexibleSpace: FlexibleSpaceBar(
        background: Stack(
          children: [
            Positioned.fill(
              child: Container(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [
                      AppTheme.primary.withOpacity(0.2),
                      AppTheme.background,
                    ],
                  ),
                ),
              ),
            ),
            Positioned(
              bottom: 24,
              left: 24,
              right: 24,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    _subject?.name ?? 'Subject Detail',
                    style: const TextStyle(fontFamily: 'DM Sans', fontSize: 28, fontWeight: FontWeight.bold, color: Colors.white),
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      Expanded(
                        child: ClipRRect(
                          borderRadius: BorderRadius.circular(10),
                          child: const LinearProgressIndicator(
                            value: 0.45, // Placeholder
                            backgroundColor: AppTheme.surfaceElevated,
                            color: AppTheme.primary,
                            minHeight: 8,
                          ),
                        ),
                      ),
                      const SizedBox(width: 12),
                      const Text(
                        '45%',
                        style: TextStyle(fontWeight: FontWeight.bold, color: AppTheme.primary),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
      leading: IconButton(
        icon: const Icon(Icons.arrow_back_ios_new_rounded, size: 20),
        onPressed: () => context.pop(),
      ),
    );
  }

  Widget _buildChapterList() {
    final examProv = context.watch<ExamProvider>();
    final chapters = examProv.chaptersBySubject[widget.subjectId] ?? [];

    if (chapters.isEmpty) {
      return const SliverFillRemaining(
        child: Center(child: Text('No content added yet.', style: TextStyle(color: AppTheme.textSecondary))),
      );
    }

    return SliverPadding(
      padding: const EdgeInsets.all(20),
      sliver: SliverList(
        delegate: SliverChildBuilderDelegate(
          (context, index) {
            final chapter = chapters[index];
            final topics = examProv.topicsByChapter[chapter.id] ?? [];
            
            return _buildChapterExpansionTile(chapter, topics);
          },
          childCount: chapters.length,
        ),
      ),
    );
  }

  Widget _buildChapterExpansionTile(Chapter chapter, List<Topic> topics) {
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      decoration: BoxDecoration(
        color: AppTheme.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppTheme.surfaceElevated),
      ),
      child: Theme(
        data: Theme.of(context).copyWith(dividerColor: Colors.transparent),
        child: ExpansionTile(
          title: Text(
            chapter.name,
            style: const TextStyle(fontWeight: FontWeight.bold, color: Colors.white),
          ),
          subtitle: Text(
            '${topics.length} topics • ${(chapter.weightage * 100).toInt()}% weightage',
            style: TextStyle(fontSize: 12, color: AppTheme.textSecondary),
          ),
          children: topics.map((t) => _buildTopicTile(t)).toList(),
        ),
      ),
    );
  }

  Widget _buildTopicTile(Topic topic) {
    return Container(
      margin: const EdgeInsets.fromLTRB(16, 0, 16, 12),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AppTheme.surfaceElevated.withOpacity(0.5),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        children: [
          _buildStatusIndicator(topic.status),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  topic.name,
                  style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14, color: Colors.white),
                ),
                const SizedBox(height: 4),
                Row(
                  children: [
                    _buildPriorityBadge(topic.priority),
                    const SizedBox(width: 8),
                    Text(
                      '${topic.estimatedMinutes} mins',
                      style: TextStyle(fontSize: 10, color: AppTheme.textSecondary),
                    ),
                  ],
                ),
              ],
            ),
          ),
          if (topic.isAtRisk)
            const Tooltip(
              message: 'At Risk: Falling behind schedule',
              child: Icon(Icons.warning_amber_rounded, color: AppTheme.warning, size: 20),
            ),
          IconButton(
            onPressed: () => context.push('/study-timer', extra: {'topicId': topic.id, 'examId': widget.examId}),
            icon: const Icon(Icons.play_circle_outline_rounded, color: AppTheme.primary),
          ),
        ],
      ),
    );
  }

  Widget _buildStatusIndicator(String? status) {
    Color color;
    IconData icon;
    
    switch (status) {
      case 'completed':
        color = AppTheme.accent;
        icon = Icons.check_circle_rounded;
        break;
      case 'in_progress':
        color = AppTheme.primary;
        icon = Icons.pending_rounded;
        break;
      default:
        color = AppTheme.textSecondary;
        icon = Icons.radio_button_unchecked_rounded;
    }

    return Icon(icon, color: color, size: 20);
  }

  Widget _buildPriorityBadge(int priority) {
    Color color;
    String label;
    
    if (priority == 1) {
      color = AppTheme.warning;
      label = 'HIGH';
    } else if (priority == 2) {
      color = AppTheme.primary;
      label = 'MEDIUM';
    } else {
      color = AppTheme.accent;
      label = 'LOW';
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(4),
        border: Border.all(color: color.withOpacity(0.5), width: 0.5),
      ),
      child: Text(
        label,
        style: TextStyle(color: color, fontSize: 8, fontWeight: FontWeight.bold),
      ),
    );
  }
}
