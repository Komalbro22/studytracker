import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../models/index.dart';

class SessionProvider extends ChangeNotifier {
  StudySession? _activeSession;
  Timer? _timer;
  int _elapsedSeconds = 0;
  bool _isRunning = false;
  bool _isPaused = false;
  bool _isBreakTime = false;
  int _pomodoroCount = 0;
  static const int pomodoroSeconds = 25 * 60; // 1500
  static const int breakSeconds = 5 * 60;     // 300

  String get formattedTime {
    final remaining = _isBreakTime
        ? breakSeconds - (_elapsedSeconds % breakSeconds)
        : pomodoroSeconds - (_elapsedSeconds % pomodoroSeconds);
    // ensure no negative remaining time calculations
    final safeRemaining = remaining < 0 ? 0 : remaining;
    final m = (safeRemaining ~/ 60).toString().padLeft(2, '0');
    final s = (safeRemaining % 60).toString().padLeft(2, '0');
    return '$m:$s';
  }

  double get arcProgress {
    if (_isBreakTime) return 1 - (_elapsedSeconds % breakSeconds) / breakSeconds;
    return 1 - (_elapsedSeconds % pomodoroSeconds) / pomodoroSeconds;
  }
  
  StudySession? get activeSession => _activeSession;
  bool get isRunning => _isRunning;
  bool get isPaused => _isPaused;
  int get elapsedSeconds => _elapsedSeconds;
  int get pomodoroCount => _pomodoroCount;
  bool get isBreakTime => _isBreakTime;
  
  // To handle complete UI overlays
  bool _isPomodoroComplete = false;
  bool get isPomodoroComplete => _isPomodoroComplete;

  Future<void> startSession({
    required String topicId,
    required String examId,
    String sessionType = 'study',
  }) async {
    // INSERT into study_sessions
    final response = await Supabase.instance.client
        .from('study_sessions')
        .insert({
          'user_id': Supabase.instance.client.auth.currentUser!.id,
          'topic_id': topicId,
          'exam_id': examId,
          'session_type': sessionType,
          'started_at': DateTime.now().toIso8601String(),
        })
        .select()
        .single();
    _activeSession = StudySession.fromJson(response);

    // Update topic status to in_progress
    await Supabase.instance.client
        .from('topics')
        .update({'status': 'in_progress', 'updated_at': DateTime.now().toIso8601String()})
        .eq('id', topicId);

    _elapsedSeconds = 0;
    _isRunning = true;
    _isPaused = false;
    _isPomodoroComplete = false;
    _startTimer();
    notifyListeners();
  }

  void _startTimer() {
    _timer?.cancel();
    _timer = Timer.periodic(const Duration(seconds: 1), (_) => _tick());
  }

  void _tick() {
    _elapsedSeconds++;

    // Check pomodoro complete
    if (!_isBreakTime && _elapsedSeconds > 0 && _elapsedSeconds % pomodoroSeconds == 0) {
      _pomodoroCount++;
      _isPomodoroComplete = true; // Signal UI
      _isBreakTime = true;
      HapticFeedback.mediumImpact();
    }

    // Check break complete
    if (_isBreakTime && _elapsedSeconds > 0 && _elapsedSeconds % (pomodoroSeconds + breakSeconds) == 0) {
      _isBreakTime = false;
      _isPomodoroComplete = false;
      HapticFeedback.mediumImpact();
    }

    notifyListeners();
  }

  void startBreak() {
    _isBreakTime = true;
    _isPomodoroComplete = false;
    // We keep timer running over elapsedSeconds to just naturally roll into break phase based on modulo logic 
    // or re-align to modulo boundary if called manually
    final diff = _elapsedSeconds % (pomodoroSeconds + breakSeconds);
    _elapsedSeconds += (pomodoroSeconds - diff); 
    _isRunning = true;
    _isPaused = false;
    notifyListeners();
  }

  void skipBreak() {
    _isBreakTime = false;
    _isPomodoroComplete = false;
    final diff = _elapsedSeconds % (pomodoroSeconds + breakSeconds);
    _elapsedSeconds += ((pomodoroSeconds + breakSeconds) - diff); 
    _isRunning = true;
    _isPaused = false;
    notifyListeners();
  }

  void pauseSession() {
    _timer?.cancel();
    _isPaused = true;
    _isRunning = false;
    notifyListeners();
  }

  void resumeSession() {
    _isPaused = false;
    _isRunning = true;
    _isPomodoroComplete = false;
    _startTimer();
    notifyListeners();
  }

  Future<StudySession?> endSession({
    String? notes,
    bool markTopicComplete = false,
    String? topicId,
    String? examId,
  }) async {
    _timer?.cancel();
    _isRunning = false;

    if (_activeSession == null) return null;

    final durationMinutes = _elapsedSeconds ~/ 60;
    final now = DateTime.now();

    // UPDATE study_sessions
    await Supabase.instance.client
        .from('study_sessions')
        .update({
          'ended_at': now.toIso8601String(),
          'duration_minutes': durationMinutes,
          'notes': notes,
          'pomodoro_count': _pomodoroCount,
        })
        .eq('id', _activeSession!.id);

    final userId = Supabase.instance.client.auth.currentUser!.id;

    // Update profile total_study_minutes
    final profile = await Supabase.instance.client
        .from('profiles')
        .select('total_study_minutes, current_streak, longest_streak, last_studied_date')
        .eq('id', userId)
        .single();

    await Supabase.instance.client
        .from('profiles')
        .update({
          'total_study_minutes': (profile['total_study_minutes'] as int? ?? 0) + durationMinutes,
          'last_studied_date': now.toIso8601String().substring(0, 10),
        })
        .eq('id', userId);

    if (markTopicComplete && topicId != null && examId != null) {
      await _completeTopic(topicId, examId);
    }

    await _updateStreak();

    final session = _activeSession;
    _activeSession = null;
    _elapsedSeconds = 0;
    _pomodoroCount = 0;
    _isPomodoroComplete = false;
    notifyListeners();
    return session;
  }

  Future<void> _completeTopic(String topicId, String examId) async {
    final topic = await Supabase.instance.client
        .from('topics')
        .select('times_studied, times_revised, target_revisions, chapter_id, subject_id')
        .eq('id', topicId)
        .single();

    final timesRevised = (topic['times_revised'] as int?) ?? 0;
    final daysUntilRevision = timesRevised == 0 ? 3
        : timesRevised == 1 ? 7
        : timesRevised == 2 ? 14 : 30;
    final nextRevisionDue = DateTime.now().add(Duration(days: daysUntilRevision));

    // UPDATE topic — DB trigger handles cascade progress update usually, but just in case
    await Supabase.instance.client
        .from('topics')
        .update({
          'status': 'completed',
          'times_studied': ((topic['times_studied'] as int?) ?? 0) + 1,
          'last_studied_at': DateTime.now().toIso8601String(),
          'next_revision_due': nextRevisionDue.toIso8601String().substring(0, 10),
          'updated_at': DateTime.now().toIso8601String(),
        })
        .eq('id', topicId);

    // Mark plan item complete
    await Supabase.instance.client
        .from('daily_plan_items')
        .update({
          'is_completed': true,
          'completed_at': DateTime.now().toIso8601String(),
        })
        .eq('topic_id', topicId)
        .eq('is_completed', false);
  }

  Future<void> _updateStreak() async {
    final userId = Supabase.instance.client.auth.currentUser!.id;
    final profile = await Supabase.instance.client
        .from('profiles')
        .select('current_streak, longest_streak, last_studied_date')
        .eq('id', userId)
        .single();

    final today = DateTime.now().toIso8601String().substring(0, 10);
    final yesterday = DateTime.now()
        .subtract(const Duration(days: 1))
        .toIso8601String()
        .substring(0, 10);
    final lastStudied = profile['last_studied_date'] as String?;

    int currentStreak = (profile['current_streak'] as int?) ?? 0;
    int longestStreak = (profile['longest_streak'] as int?) ?? 0;

    if (lastStudied == yesterday) {
      currentStreak++;
    } else if (lastStudied != today) {
      currentStreak = 1;
    }
    if (currentStreak > longestStreak) longestStreak = currentStreak;

    await Supabase.instance.client
        .from('profiles')
        .update({
          'current_streak': currentStreak,
          'longest_streak': longestStreak,
          'last_studied_date': today,
        })
        .eq('id', userId);
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }
}
