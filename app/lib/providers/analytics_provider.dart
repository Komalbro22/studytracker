import 'package:flutter/material.dart';
import '../models/index.dart';
import '../services/session_service.dart';

class AnalyticsProvider extends ChangeNotifier {
  final SessionService _sessionService = SessionService();

  Map<DateTime, int> _studyHeatmap = {};
  Map<String, int> _subjectBreakdown = {};
  List<StudySession> _recentSessions = [];
  bool _isLoading = false;

  Map<DateTime, int> get studyHeatmap => _studyHeatmap;
  Map<String, int> get subjectBreakdown => _subjectBreakdown;
  List<StudySession> get recentSessions => _recentSessions;
  bool get isLoading => _isLoading;

  int get totalStudyMinutes => _studyHeatmap.values.fold(0, (sum, val) => sum + val);
  
  // These should be fetched/calculated or retrieved from Profile via AuthProvider
  int _currentStreak = 0;
  int _longestStreak = 0;
  int get currentStreak => _currentStreak;
  int get longestStreak => _longestStreak;

  Future<void> fetchAnalytics(String examId) async {
    _isLoading = true;
    notifyListeners();
    try {
      _recentSessions = await _sessionService.fetchRecentSessions();
      _subjectBreakdown = await _sessionService.fetchSubjectBreakdown(examId);
      _studyHeatmap = await _sessionService.fetchStudyHeatmap();
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> fetchHeatmap() async {
    _studyHeatmap = await _sessionService.fetchStudyHeatmap();
    notifyListeners();
  }

  void updateStreaks(int current, int longest) {
    _currentStreak = current;
    _longestStreak = longest;
    notifyListeners();
  }
}
