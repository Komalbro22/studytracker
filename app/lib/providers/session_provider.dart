import 'dart:async';
import 'package:flutter/material.dart';
import '../models/index.dart';
import '../services/session_service.dart';

class SessionProvider extends ChangeNotifier {
  final SessionService _sessionService = SessionService();

  StudySession? _activeSession;
  bool _isRunning = false;
  int _elapsedSeconds = 0;
  int _pomodoroCount = 0;
  final int _pomodoroLengthSeconds = 25 * 60;
  final int _breakLengthSeconds = 5 * 60;
  bool _isBreakTime = false;
  bool _isPomodoroComplete = false;
  Timer? _timer;

  StudySession? get activeSession => _activeSession;
  bool get isRunning => _isRunning;
  int get elapsedSeconds => _elapsedSeconds;
  int get pomodoroCount => _pomodoroCount;
  bool get isBreakTime => _isBreakTime;
  bool get isPomodoroComplete => _isPomodoroComplete;

  String get formattedTime {
    int currentLimit = _isBreakTime ? _breakLengthSeconds : _pomodoroLengthSeconds;
    int remaining = currentLimit - _elapsedSeconds;
    if (remaining < 0) remaining = 0;
    int minutes = remaining ~/ 60;
    int seconds = remaining % 60;
    return '${minutes.toString().padLeft(2, '0')}:${seconds.toString().padLeft(2, '0')}';
  }

  Future<void> startSession(String topicId, String examId) async {
    _activeSession = await _sessionService.startSession(
      topicId: topicId,
      examId: examId,
    );
    _isRunning = true;
    _elapsedSeconds = 0;
    _isBreakTime = false;
    _isPomodoroComplete = false;
    _startTimer();
    notifyListeners();
  }

  void _startTimer() {
    _timer?.cancel();
    _timer = Timer.periodic(const Duration(seconds: 1), (timer) => _tick());
  }

  void _tick() {
    if (!_isRunning) return;
    _elapsedSeconds++;
    
    int limit = _isBreakTime ? _breakLengthSeconds : _pomodoroLengthSeconds;
    if (_elapsedSeconds >= limit) {
      _handlePhaseEnd();
    }
    notifyListeners();
  }

  void _handlePhaseEnd() {
    _isRunning = false;
    if (!_isBreakTime) {
      _pomodoroCount++;
      _isPomodoroComplete = true;
    } else {
      _isBreakTime = false;
      _elapsedSeconds = 0;
      // Break is done, wait for manual start next session?
      // Or just signal and user starts.
    }
  }

  void startBreak() {
    _isBreakTime = true;
    _isPomodoroComplete = false;
    _elapsedSeconds = 0;
    _isRunning = true;
    notifyListeners();
  }

  void skipBreak() {
    _isBreakTime = false;
    _isPomodoroComplete = false;
    _elapsedSeconds = 0;
    _isRunning = true;
    notifyListeners();
  }

  void acknowledgePomodoro() {
    _isPomodoroComplete = false;
    notifyListeners();
  }

  void pauseSession() {
    _isRunning = false;
    notifyListeners();
  }

  void resumeSession() {
    _isRunning = true;
    _isPomodoroComplete = false;
    notifyListeners();
  }

  Future<StudySession> endSession({String? notes, bool markComplete = false}) async {
    if (_activeSession == null) throw Exception('No active session to end');
    
    _timer?.cancel();
    final session = await _sessionService.endSession(
      sessionId: _activeSession!.id,
      topicId: _activeSession!.topicId ?? '',
      examId: _activeSession!.examId ?? '',
      notes: notes,
      pomodoroCount: _pomodoroCount,
      markTopicComplete: markComplete,
    );
    
    _activeSession = null;
    _isRunning = false;
    _elapsedSeconds = 0;
    _pomodoroCount = 0;
    _isBreakTime = false;
    _isPomodoroComplete = false;
    notifyListeners();
    return session;
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }
}
