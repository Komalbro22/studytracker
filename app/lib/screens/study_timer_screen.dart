import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:go_router/go_router.dart';
import 'dart:math' as math;
import '../theme.dart';
import '../providers/session_provider.dart';
import '../providers/exam_provider.dart';
import '../models/index.dart';

class StudyTimerScreen extends StatefulWidget {
  final Map<String, dynamic>? extra;
  const StudyTimerScreen({super.key, this.extra});

  @override
  State<StudyTimerScreen> createState() => _StudyTimerScreenState();
}

class _StudyTimerScreenState extends State<StudyTimerScreen> with TickerProviderStateMixin {
  late AnimationController _pulseController;
  late Animation<double> _pulseAnimation;
  String? _topicId;
  String? _examId;
  Topic? _topic;

  @override
  void initState() {
    super.initState();
    _topicId = widget.extra?['topicId'];
    _examId = widget.extra?['examId'];
    
    _pulseController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 2),
    )..repeat(reverse: true);
    
    _pulseAnimation = Tween<double>(begin: 1.0, end: 1.2).animate(
      CurvedAnimation(parent: _pulseController, curve: Curves.easeInOut),
    );

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_topicId != null && _examId != null) {
        context.read<SessionProvider>().startSession(topicId: _topicId!, examId: _examId!);
        _loadTopicInfo();
      }
    });
  }

  void _loadTopicInfo() {
    final examProv = context.read<ExamProvider>();
    // Try to find topic in existing data
    for (var list in examProv.topicsByChapter.values) {
      final t = list.firstWhere((element) => element.id == _topicId!, orElse: () => Topic(id: '', name: '', chapterId: '', examId: '', subjectId: '', userId: ''));
      if (t.id.isNotEmpty) {
        setState(() => _topic = t);
        break;
      }
    }
  }

  @override
  void dispose() {
    _pulseController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final session = context.watch<SessionProvider>();
    final isBreak = session.isBreakTime;
    final accentColor = isBreak ? AppTheme.accent : AppTheme.primary;

    return Scaffold(
      backgroundColor: AppTheme.background,
      body: Stack(
        children: [
          // Background Glow
          Center(
            child: ScaleTransition(
              scale: _pulseAnimation,
              child: Container(
                width: 300,
                height: 300,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: accentColor.withOpacity(0.05),
                  boxShadow: [
                    BoxShadow(
                      color: accentColor.withOpacity(0.1),
                      blurRadius: 100,
                      spreadRadius: 50,
                    ),
                  ],
                ),
              ),
            ),
          ),
          
          SafeArea(
            child: Column(
              children: [
                _buildHeader(isBreak),
                const Spacer(),
                _buildTimerCircle(session, accentColor),
                const Spacer(),
                _buildControls(session, accentColor),
                const SizedBox(height: 40),
              ],
            ),
          ),
          
          if (session.isPomodoroComplete)
            _buildCompletionOverlay(session),
        ],
      ),
    );
  }

  Widget _buildHeader(bool isBreak) {
    return Padding(
      padding: const EdgeInsets.all(24.0),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              IconButton(
                onPressed: () => _confirmExit(),
                icon: const Icon(Icons.close_rounded, color: Colors.white, size: 28),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                decoration: BoxDecoration(
                  color: (isBreak ? AppTheme.accent : AppTheme.primary).withOpacity(0.1),
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(color: (isBreak ? AppTheme.accent : AppTheme.primary).withOpacity(0.3)),
                ),
                child: Text(
                  isBreak ? '☕ BREAK TIME' : '📖 FOCUS MODE',
                  style: TextStyle(
                    color: isBreak ? AppTheme.accent : AppTheme.primary,
                    fontWeight: FontWeight.bold,
                    letterSpacing: 1.2,
                    fontSize: 12,
                  ),
                ),
              ),
              const SizedBox(width: 48), // Spacer to balance close button
            ],
          ),
          const SizedBox(height: 32),
          Text(
            _topic?.name ?? 'General Study Session',
            textAlign: TextAlign.center,
            style: const TextStyle(fontFamily: 'DM Sans', fontSize: 22, fontWeight: FontWeight.bold, color: Colors.white),
          ),
          const SizedBox(height: 8),
          Text(
            _topic?.subject?.name ?? 'Stay focused!',
            style: TextStyle(fontFamily: 'Inter', fontSize: 14, color: AppTheme.textSecondary),
          ),
        ],
      ),
    );
  }

  Widget _buildTimerCircle(SessionProvider session, Color color) {
    double progress = session.arcProgress;

    return Center(
      child: SizedBox(
        width: 280,
        height: 280,
        child: Stack(
          alignment: Alignment.center,
          children: [
            // Track
            CircularProgressIndicator(
              value: 1.0,
              strokeWidth: 10,
              backgroundColor: AppTheme.surfaceElevated,
              color: Colors.transparent,
            ),
            // Progress
            TweenAnimationBuilder<double>(
              tween: Tween<double>(begin: 0.0, end: progress),
              duration: const Duration(milliseconds: 500),
              builder: (context, value, _) {
                return CircularProgressIndicator(
                  value: value,
                  strokeWidth: 12,
                  color: color,
                  backgroundColor: Colors.transparent,
                  strokeCap: StrokeCap.round,
                );
              },
            ),
            // Time
            Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  session.formattedTime,
                  style: const TextStyle(
                    fontFamily: 'DM Sans',
                    fontSize: 64,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                    letterSpacing: -1,
                  ),
                ),
                Text(
                  '${session.pomodoroCount} pomodoros done',
                  style: TextStyle(color: AppTheme.textSecondary, fontSize: 13),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildControls(SessionProvider session, Color color) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        _buildActionButton(
          icon: session.isRunning ? Icons.pause_rounded : Icons.play_arrow_rounded,
          onPressed: () => session.isRunning ? session.pauseSession() : session.resumeSession(),
          color: color,
          size: 80,
        ),
        const SizedBox(width: 40),
        _buildActionButton(
          icon: Icons.stop_rounded,
          onPressed: () => _finishSession(),
          color: AppTheme.warning,
          size: 64,
        ),
      ],
    );
  }

  Widget _buildActionButton({required IconData icon, required VoidCallback onPressed, required Color color, double size = 64}) {
    return GestureDetector(
      onTap: onPressed,
      child: Container(
        width: size,
        height: size,
        decoration: BoxDecoration(
          color: color.withOpacity(0.1),
          shape: BoxShape.circle,
          border: Border.all(color: color.withOpacity(0.3), width: 2),
        ),
        child: Icon(icon, color: color, size: size * 0.5),
      ),
    );
  }

  Widget _buildCompletionOverlay(SessionProvider session) {
    return Container(
      color: Colors.black87,
      child: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text('Session Complete! 🎉', style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: Colors.white)),
            const SizedBox(height: 24),
            ElevatedButton(
              onPressed: () => session.startBreak(),
              child: const Text('Start Break (5 min)'),
            ),
            const SizedBox(height: 12),
            TextButton(
              onPressed: () => session.skipBreak(),
              child: const Text('Skip Break & Continue'),
            ),
          ],
        ),
      ),
    );
  }

  void _confirmExit() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: AppTheme.surface,
        title: const Text('Exit Session?'),
        content: const Text('Your current progress will be lost if you haven\'t finished a pomodoro.'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('Stay')),
          TextButton(
            onPressed: () {
              Navigator.pop(context);
              context.pop();
            },
            child: const Text('Exit', style: TextStyle(color: AppTheme.warning)),
          ),
        ],
      ),
    );
  }

  Future<void> _finishSession() async {
    final noteController = TextEditingController();
    bool markComplete = false;

    await showModalBottomSheet(
      context: context,
      backgroundColor: AppTheme.background,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(24))),
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setModalState) {
            return Padding(
              padding: EdgeInsets.fromLTRB(24, 24, 24, MediaQuery.of(context).viewInsets.bottom + 24),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('Session Summary', style: TextStyle(fontFamily: 'DM Sans', fontSize: 20, fontWeight: FontWeight.bold, color: Colors.white)),
                  const SizedBox(height: 24),
                  TextField(
                    controller: noteController,
                    maxLines: 3,
                    decoration: const InputDecoration(hintText: 'Any notes or takeaways?'),
                  ),
                  const SizedBox(height: 16),
                  SwitchListTile(
                    title: const Text('Mark topic as completed?', style: TextStyle(color: Colors.white, fontSize: 14)),
                    activeColor: AppTheme.accent,
                    value: markComplete,
                    onChanged: (val) => setModalState(() => markComplete = val),
                  ),
                  const SizedBox(height: 32),
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton(
                      onPressed: () async {
                        await context.read<SessionProvider>().endSession(
                          notes: noteController.text,
                          markTopicComplete: markComplete,
                          topicId: _topicId,
                          examId: _examId,
                        );
                        if (mounted) context.go('/home');
                      },
                      child: const Text('Save & Finish', style: TextStyle(fontWeight: FontWeight.bold)),
                    ),
                  ),
                ],
              ),
            );
          }
        );
      },
    );
  }
}
