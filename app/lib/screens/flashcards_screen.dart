import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:go_router/go_router.dart';
import '../theme.dart';
import '../providers/flashcard_provider.dart';
import '../providers/exam_provider.dart';
import '../models/index.dart';

class FlashcardsScreen extends StatefulWidget {
  const FlashcardsScreen({super.key});

  @override
  State<FlashcardsScreen> createState() => _FlashcardsScreenState();
}

class _FlashcardsScreenState extends State<FlashcardsScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<FlashcardProvider>().fetchDueCards();
      context.read<FlashcardProvider>().fetchFlashcards();
      context.read<ExamProvider>().fetchExams();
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
              _buildDueCardHero(),
              const SizedBox(height: 32),
              _buildStatsRow(),
              const SizedBox(height: 40),
              const Text(
                'Review by Subject',
                style: TextStyle(fontFamily: 'DM Sans', fontSize: 20, fontWeight: FontWeight.bold, color: Colors.white),
              ),
              const SizedBox(height: 16),
              _buildSubjectDeckList(),
            ],
          ),
        ),
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _showAddFlashcardModal(),
        backgroundColor: AppTheme.primary,
        child: const Icon(Icons.add_rounded, color: Colors.white),
      ),
    );
  }

  Widget _buildHeader() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Flashcards',
          style: TextStyle(fontFamily: 'DM Sans', fontSize: 28, fontWeight: FontWeight.bold, color: Colors.white),
        ),
        const SizedBox(height: 4),
        Text(
          'Master subjects with spaced repetition.',
          style: TextStyle(fontFamily: 'Inter', fontSize: 13, color: AppTheme.textSecondary),
        ),
      ],
    );
  }

  Widget _buildDueCardHero() {
    return Consumer<FlashcardProvider>(
      builder: (context, provider, _) {
        final count = provider.dueCards.length;
        
        return Container(
          width: double.infinity,
          padding: const EdgeInsets.all(24),
          decoration: BoxDecoration(
            color: AppTheme.primary,
            borderRadius: BorderRadius.circular(24),
            boxShadow: [
              BoxShadow(color: AppTheme.primary.withOpacity(0.3), blurRadius: 20, offset: const Offset(0, 10)),
            ],
            image: const DecorationImage(
              image: NetworkImage('https://images.unsplash.com/photo-1616400619175-50ac0f7396b1?q=80&w=2000&auto=format&fit=crop'),
              fit: BoxFit.cover,
              opacity: 0.1,
            ),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                '$count Cards Due Today',
                style: const TextStyle(fontFamily: 'DM Sans', fontSize: 24, fontWeight: FontWeight.bold, color: Colors.white),
              ),
              const SizedBox(height: 8),
              const Text(
                'Scientific review session optimized for your memory retention.',
                style: TextStyle(fontFamily: 'Inter', fontSize: 13, color: Colors.white70),
              ),
              const SizedBox(height: 24),
              ElevatedButton(
                onPressed: count > 0 ? () => _startReview() : null,
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.white,
                  foregroundColor: AppTheme.primary,
                  padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                ),
                child: const Text('Start Daily Review →', style: TextStyle(fontWeight: FontWeight.bold)),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildStatsRow() {
    return Consumer<FlashcardProvider>(
      builder: (context, provider, _) {
        final total = provider.flashcards.length;
        final mastered = provider.flashcards.where((c) => c.intervalDays >= 21).length;
        final learning = total - mastered;
        return Row(
          children: [
            _buildStatCard('Learning', learning.toString(), AppTheme.primary),
            const SizedBox(width: 16),
            _buildStatCard('Mastered', mastered.toString(), AppTheme.accent),
          ],
        );
      }
    );
  }

  Widget _buildStatCard(String label, String value, Color color) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: AppTheme.surface,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: AppTheme.surfaceElevated),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(label, style: TextStyle(fontSize: 10, fontWeight: FontWeight.bold, color: AppTheme.textSecondary, letterSpacing: 1)),
            const SizedBox(height: 8),
            Text(value, style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: color)),
          ],
        ),
      ),
    );
  }

  Widget _buildSubjectDeckList() {
    return Consumer2<ExamProvider, FlashcardProvider>(
      builder: (context, examProv, flashProv, _) {
        final subjects = examProv.subjects;
        if (subjects.isEmpty) {
          return const Center(child: Text('No subjects found. Add subjects first.', style: TextStyle(color: AppTheme.textSecondary)));
        }
        
        return Column(
          children: subjects.map((sub) => _buildDeckTile(sub)).toList(),
        );
      },
    );
  }

  Widget _buildDeckTile(Subject subject) {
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
            width: 44,
            height: 44,
            decoration: BoxDecoration(color: AppTheme.surfaceElevated, borderRadius: BorderRadius.circular(12)),
            child: const Icon(Icons.layers_rounded, color: AppTheme.primary, size: 20),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(subject.name, style: const TextStyle(fontWeight: FontWeight.bold, color: Colors.white)),
                Text('Review subject cards', style: TextStyle(fontSize: 12, color: AppTheme.textSecondary)),
              ],
            ),
          ),
          IconButton(
            onPressed: () => _startReview(subject: subject.id),
            icon: const Icon(Icons.play_circle_fill_rounded, color: AppTheme.primary, size: 32),
          ),
        ],
      ),
    );
  }

  void _startReview({String? subject}) async {
    await context.read<FlashcardProvider>().startReviewSession(subjectFilter: subject);
    if (mounted) {
      context.push('/flashcards/review');
    }
  }

  void _showAddFlashcardModal() {
    // Basic implementation - in a real app, this would be more detailed
    showModalBottomSheet(
      context: context,
      backgroundColor: AppTheme.background,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(24))),
      builder: (context) => Padding(
        padding: EdgeInsets.fromLTRB(24, 24, 24, MediaQuery.of(context).viewInsets.bottom + 24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('New Flashcard', style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: Colors.white)),
            const SizedBox(height: 24),
            const TextField(decoration: InputDecoration(hintText: 'Front (Question)')),
            const SizedBox(height: 16),
            const TextField(decoration: InputDecoration(hintText: 'Back (Answer)')),
            const SizedBox(height: 32),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: () => context.pop(),
                child: const Text('Create Card'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
