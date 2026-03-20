import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:go_router/go_router.dart';
import 'dart:math' as math;
import '../theme.dart';
import '../providers/flashcard_provider.dart';
import '../models/index.dart';

class FlashcardReviewScreen extends StatefulWidget {
  const FlashcardReviewScreen({super.key});

  @override
  State<FlashcardReviewScreen> createState() => _FlashcardReviewScreenState();
}

class _FlashcardReviewScreenState extends State<FlashcardReviewScreen> with TickerProviderStateMixin {
  late AnimationController _flipController;
  late Animation<double> _flipAnimation;

  @override
  void initState() {
    super.initState();
    _flipController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 400),
    );
    _flipAnimation = Tween<double>(begin: 0, end: math.pi).animate(
      CurvedAnimation(parent: _flipController, curve: Curves.easeInOut),
    );
  }

  @override
  void dispose() {
    _flipController.dispose();
    super.dispose();
  }

  void _flip() {
    final provider = context.read<FlashcardProvider>();
    if (provider.isFlipped) {
      _flipController.reverse();
    } else {
      _flipController.forward();
    }
    provider.flipCard();
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<FlashcardProvider>();

    if (provider.isLoading) {
      return const Scaffold(
        backgroundColor: AppTheme.background,
        body: Center(child: CircularProgressIndicator(color: AppTheme.primary)),
      );
    }

    if (provider.isReviewComplete) {
      return _buildCompletionScreen(provider);
    }

    if (provider.reviewSession.isEmpty) {
      return Scaffold(
        backgroundColor: AppTheme.background,
        appBar: AppBar(backgroundColor: Colors.transparent),
        body: const Center(child: Text('No cards to review!', style: TextStyle(color: Colors.white))),
      );
    }

    final card = provider.reviewSession[provider.currentReviewIndex];
    final progress = (provider.currentReviewIndex + 1) / provider.reviewSession.length;

    return Scaffold(
      backgroundColor: AppTheme.background,
      appBar: AppBar(
        title: Text('Review (${provider.currentReviewIndex + 1}/${provider.reviewSession.length})', 
            style: const TextStyle(fontFamily: 'DM Sans', fontSize: 16)),
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.close_rounded),
          onPressed: () => context.pop(),
        ),
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 8),
            child: LinearProgressIndicator(
              value: progress,
              backgroundColor: AppTheme.surfaceElevated,
              color: AppTheme.primary,
              minHeight: 6,
              borderRadius: BorderRadius.circular(3),
            ),
          ),
          const Spacer(),
          GestureDetector(
            onTap: _flip,
            child: AnimatedBuilder(
              animation: _flipAnimation,
              builder: (context, child) {
                final val = _flipAnimation.value;
                final isBack = val > (math.pi / 2);
                
                return Transform(
                  alignment: Alignment.center,
                  transform: Matrix4.identity()
                    ..setEntry(3, 2, 0.001)
                    ..rotateY(val),
                  child: isBack
                      ? Transform(
                          alignment: Alignment.center,
                          transform: Matrix4.identity()..rotateY(math.pi),
                          child: _buildCardContent(card.backText, isBack: true),
                        )
                      : _buildCardContent(card.frontText, isBack: false),
                );
              },
            ),
          ),
          const Spacer(),
          _buildActionArea(provider),
          const SizedBox(height: 40),
        ],
      ),
    );
  }

  Widget _buildCardContent(String text, {required bool isBack}) {
    return Container(
      width: 320,
      height: 480,
      padding: const EdgeInsets.all(32),
      decoration: BoxDecoration(
        color: AppTheme.surface,
        borderRadius: BorderRadius.circular(32),
        border: Border.all(color: isBack ? AppTheme.accent.withOpacity(0.5) : AppTheme.primary.withOpacity(0.5), width: 2),
        boxShadow: [
          BoxShadow(
            color: (isBack ? AppTheme.accent : AppTheme.primary).withOpacity(0.1),
            blurRadius: 20,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      child: Center(
        child: SingleChildScrollView(
          child: Column(
            children: [
              Text(
                isBack ? 'ANSWER' : 'QUESTION',
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.bold,
                  letterSpacing: 2,
                  color: isBack ? AppTheme.accent : AppTheme.primary,
                ),
              ),
              const SizedBox(height: 32),
              Text(
                text,
                textAlign: TextAlign.center,
                style: const TextStyle(
                  fontFamily: 'DM Sans',
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                  height: 1.4,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildActionArea(FlashcardProvider provider) {
    if (!provider.isFlipped) {
      return Column(
        children: [
          const Text('Tap the card to reveal answer', style: TextStyle(color: AppTheme.textSecondary, fontSize: 13)),
          const SizedBox(height: 16),
          ElevatedButton(
            onPressed: () => _flip(),
            style: ElevatedButton.styleFrom(minimumSize: const Size(200, 50)),
            child: const Text('Flip Card', style: TextStyle(fontWeight: FontWeight.bold)),
          ),
        ],
      );
    }

    return Column(
      children: [
        const Text('How well did you know this?', style: TextStyle(color: AppTheme.textSecondary, fontSize: 13)),
        const SizedBox(height: 24),
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            _buildRatingBtn(label: 'Hard', color: AppTheme.warning, value: 1, provider: provider),
            const SizedBox(width: 16),
            _buildRatingBtn(label: 'Good', color: AppTheme.primary, value: 3, provider: provider),
            const SizedBox(width: 16),
            _buildRatingBtn(label: 'Easy', color: AppTheme.accent, value: 5, provider: provider),
          ],
        ),
      ],
    );
  }

  Widget _buildRatingBtn({required String label, required Color color, required int value, required FlashcardProvider provider}) {
    return InkWell(
      onTap: () {
        _flipController.reset();
        provider.rateCurrentCard(value);
      },
      borderRadius: BorderRadius.circular(16),
      child: Container(
        width: 80,
        padding: const EdgeInsets.symmetric(vertical: 16),
        decoration: BoxDecoration(
          color: color.withOpacity(0.1),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: color.withOpacity(0.3)),
        ),
        child: Column(
          children: [
            Text(label, style: TextStyle(color: color, fontWeight: FontWeight.bold, fontSize: 13)),
            const SizedBox(height: 4),
            Text(value == 1 ? 'Reset' : (value == 3 ? '4d' : '7d'), style: TextStyle(color: color.withOpacity(0.7), fontSize: 10)),
          ],
        ),
      ),
    );
  }

  Widget _buildCompletionScreen(FlashcardProvider provider) {
    final stats = provider.sessionStats;

    return Scaffold(
      backgroundColor: AppTheme.background,
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(40.0),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(Icons.celebration_rounded, size: 80, color: AppTheme.amber),
              const SizedBox(height: 24),
              const Text(
                'Review Complete!',
                style: TextStyle(fontFamily: 'DM Sans', fontSize: 28, fontWeight: FontWeight.bold, color: Colors.white),
              ),
              const SizedBox(height: 12),
              Text(
                'You mastered ${stats['easy']} cards today. Keep it up!',
                textAlign: TextAlign.center,
                style: TextStyle(color: AppTheme.textSecondary, fontSize: 16),
              ),
              const SizedBox(height: 40),
              Container(
                padding: const EdgeInsets.all(24),
                decoration: BoxDecoration(color: AppTheme.surface, borderRadius: BorderRadius.circular(24)),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceAround,
                  children: [
                    _buildSummaryStat('${stats['total']}', 'TOTAL'),
                    _buildSummaryStat('${stats['easy']}', 'EASY'),
                    _buildSummaryStat('${stats['hard']}', 'HARD'),
                  ],
                ),
              ),
              const SizedBox(height: 48),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: () => context.go('/home'),
                  child: const Text('Back to Home'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildSummaryStat(String value, String label) {
    return Column(
      children: [
        Text(value, style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: Colors.white)),
        const SizedBox(height: 4),
        Text(label, style: TextStyle(fontSize: 10, color: AppTheme.textSecondary, letterSpacing: 1)),
      ],
    );
  }
}
