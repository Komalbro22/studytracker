import 'package:flutter/foundation.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../models/index.dart';
import 'supabase_service.dart';

class SessionService {
  final SupabaseClient _supabase = SupabaseService.client;

  // ── START SESSION ──

  Future<StudySession> startSession({
    required String topicId,
    required String examId,
    String sessionType = 'study',
  }) async {
    try {
      final userId = _supabase.auth.currentUser?.id;
      if (userId == null) throw const AuthException('User not logged in');

      // Insert session
      final data = await _supabase
          .from(SupabaseService.studySessions)
          .insert({
            'user_id': userId,
            'topic_id': topicId,
            'exam_id': examId,
            'started_at': DateTime.now().toIso8601String(),
            'session_type': sessionType,
          })
          .select()
          .single();

      // Update topic status to in_progress
      await _supabase
          .from(SupabaseService.topics)
          .update({
            'status': 'in_progress',
            'updated_at': DateTime.now().toIso8601String(),
          })
          .eq('id', topicId);

      return StudySession.fromJson(data);
    } catch (e) {
      throw Exception('Failed to start session: $e');
    }
  }

  // ── END SESSION ──

  Future<StudySession> endSession({
    required String sessionId,
    required String topicId,
    required String examId,
    String? notes,
    int pomodoroCount = 0,
    bool markTopicComplete = false,
  }) async {
    try {
      final userId = _supabase.auth.currentUser?.id;
      if (userId == null) throw const AuthException('User not logged in');

      // 1. Fetch started_at to calculate duration
      final sessionRes = await _supabase
          .from(SupabaseService.studySessions)
          .select('started_at')
          .eq('id', sessionId)
          .single();
      
      final startedAt = DateTime.parse(sessionRes['started_at']);
      final now = DateTime.now();
      final durationMinutes = now.difference(startedAt).inMinutes;

      // 2. Update session
      final data = await _supabase
          .from(SupabaseService.studySessions)
          .update({
            'ended_at': now.toIso8601String(),
            'duration_minutes': durationMinutes,
            'notes': notes,
            'pomodoro_count': pomodoroCount,
          })
          .eq('id', sessionId)
          .select()
          .single();

      // 3. Mark topic complete if requested
      if (markTopicComplete) {
        await _completeTopic(topicId, examId, durationMinutes);
      }

      // 4. Update profile minutes
      await _supabase.rpc('increment_profile_minutes', params: {
        'p_user_id': userId,
        'p_minutes': durationMinutes
      }).catchError((_) async {
        // Fallback
        final profile = await _supabase.from(SupabaseService.profiles).select('total_study_minutes').eq('id', userId).single();
        final currentMins = profile['total_study_minutes'] ?? 0;
        await _supabase.from(SupabaseService.profiles).update({'total_study_minutes': currentMins + durationMinutes}).eq('id', userId);
      });

      // 5. Update streak
      await _updateStreak();

      return StudySession.fromJson(data);
    } catch (e) {
      throw Exception('Failed to end session: $e');
    }
  }

  // ── COMPLETE TOPIC (private) ──

  Future<void> _completeTopic(String topicId, String examId, int durationMinutes) async {
    try {
      // 1. Fetch current topic details
      final topicRes = await _supabase
          .from(SupabaseService.topics)
          .select()
          .eq('id', topicId)
          .single();
      
      final topic = Topic.fromJson(topicRes);

      // 2. Calculate next_revision_due
      int daysUntilRevision = 3;
      if (topic.timesRevised == 1) daysUntilRevision = 7;
      if (topic.timesRevised == 2) daysUntilRevision = 14;
      if (topic.timesRevised >= 3) daysUntilRevision = 30;

      final nextRevisionDue = DateTime.now().add(Duration(days: daysUntilRevision));

      // 3. Update topics table
      await _supabase
          .from(SupabaseService.topics)
          .update({
            'status': 'completed',
            'times_studied': topic.timesStudied + 1,
            'last_studied_at': DateTime.now().toIso8601String(),
            'next_revision_due': nextRevisionDue.toIso8601String().split('T').first,
            'updated_at': DateTime.now().toIso8601String(),
          })
          .eq('id', topicId);

      // 4. Mark daily_plan_item complete
      await _supabase
          .from(SupabaseService.dailyPlanItems)
          .update({
            'is_completed': true,
            'completed_at': DateTime.now().toIso8601String(),
          })
          .eq('topic_id', topicId)
          .eq('is_completed', false);

      // 5. Update daily_plan completion_rate
      final userId = _supabase.auth.currentUser?.id;
      final todayStr = DateTime.now().toIso8601String().split('T').first;

      final planRes = await _supabase
          .from(SupabaseService.dailyPlans)
          .select('id')
          .eq('user_id', userId!)
          .eq('plan_date', todayStr)
          .maybeSingle();

      if (planRes != null) {
        final planId = planRes['id'];
        final items = await _supabase
            .from(SupabaseService.dailyPlanItems)
            .select('is_completed')
            .eq('daily_plan_id', planId);
        
        final List itemList = items as List;
        final totalItems = itemList.length;
        final completedItems = itemList.where((i) => i['is_completed'] == true).length;
        
        final completionRate = totalItems > 0 ? (completedItems / totalItems) : 0.0;
        final String status = completedItems == totalItems ? 'completed' : 'active';

        await _supabase
            .from(SupabaseService.dailyPlans)
            .update({
              'completion_rate': completionRate,
              'status': status,
            })
            .eq('id', planId);
      }

    } catch (e) {
      debugPrint('Error completing topic: $e');
    }
  }

  // ── REVISION COMPLETE ──

  Future<void> markRevisionComplete(String topicId) async {
    try {
      final topicRes = await _supabase
          .from(SupabaseService.topics)
          .select()
          .eq('id', topicId)
          .single();
      
      final topic = Topic.fromJson(topicRes);
      final newRevCount = topic.timesRevised + 1;

      DateTime? nextRevisionDue;
      if (newRevCount < topic.targetRevisions) {
         int days = newRevCount == 1 ? 7 : newRevCount == 2 ? 14 : 30;
         nextRevisionDue = DateTime.now().add(Duration(days: days));
      }

      await _supabase
          .from(SupabaseService.topics)
          .update({
            'times_revised': newRevCount,
            'last_revised_at': DateTime.now().toIso8601String(),
            'next_revision_due': nextRevisionDue?.toIso8601String().split('T').first,
          })
          .eq('id', topicId);

    } catch (e) {
      throw Exception('Failed to mark revision complete: $e');
    }
  }

  // ── STREAK UPDATE (private) ──

  Future<void> _updateStreak() async {
    try {
      final userId = _supabase.auth.currentUser?.id;
      if (userId == null) return;

      final profileRes = await _supabase
          .from(SupabaseService.profiles)
          .select('last_studied_date, current_streak, longest_streak')
          .eq('id', userId)
          .single();
      
      final DateTime now = DateTime.now();
      final DateTime today = DateTime(now.year, now.month, now.day);
      final String todayStr = today.toIso8601String().split('T').first;

      DateTime? lastStudied;
      if (profileRes['last_studied_date'] != null) {
        lastStudied = DateTime.parse(profileRes['last_studied_date']);
      }

      int currentStreak = profileRes['current_streak'] ?? 0;
      int longestStreak = profileRes['longest_streak'] ?? 0;

      if (lastStudied == null) {
        currentStreak = 1;
      } else {
        final lastDay = DateTime(lastStudied.year, lastStudied.month, lastStudied.day);
        final difference = today.difference(lastDay).inDays;

        if (difference == 1) {
          currentStreak += 1;
        } else if (difference == 0) {
          // Already studied today
          return;
        } else {
          currentStreak = 1; // Reset
        }
      }

      if (currentStreak > longestStreak) {
        longestStreak = currentStreak;
      }

      await _supabase
          .from(SupabaseService.profiles)
          .update({
            'current_streak': currentStreak,
            'longest_streak': longestStreak,
            'last_studied_date': todayStr,
          })
          .eq('id', userId);

    } catch (e) {
      debugPrint('Streak update error: $e');
    }
  }

  // ── FETCH SESSIONS ──

  Future<List<StudySession>> fetchRecentSessions({int limit = 30}) async {
    try {
      final userId = _supabase.auth.currentUser?.id;
      final data = await _supabase
          .from(SupabaseService.studySessions)
          .select()
          .eq('user_id', userId!)
          .order('started_at', ascending: false)
          .limit(limit);

      return (data as List).map((json) => StudySession.fromJson(json)).toList();
    } catch (e) {
      throw Exception('Failed to fetch recent sessions: $e');
    }
  }

  Future<Map<DateTime, int>> fetchStudyHeatmap() async {
    try {
      final userId = _supabase.auth.currentUser?.id;
      final ninetyDaysAgo = DateTime.now().subtract(const Duration(days: 90)).toIso8601String();

      final data = await _supabase
          .from(SupabaseService.studySessions)
          .select('started_at, duration_minutes')
          .eq('user_id', userId!)
          .gte('started_at', ninetyDaysAgo);

      Map<DateTime, int> heatmap = {};
      for (var session in (data as List)) {
        final dateParsed = DateTime.parse(session['started_at']);
        final day = DateTime(dateParsed.year, dateParsed.month, dateParsed.day);
        final mins = session['duration_minutes'] as int? ?? 0;
        
        heatmap[day] = (heatmap[day] ?? 0) + mins;
      }
      return heatmap;
    } catch (e) {
      debugPrint('Heatmap error: $e');
      return {};
    }
  }

  Future<Map<String, int>> fetchSubjectBreakdown(String examId) async {
    try {
      final data = await _supabase
          .from(SupabaseService.studySessions)
          .select('duration_minutes, topics(subjects(name))')
          .eq('exam_id', examId);
      
      Map<String, int> breakdown = {};
      for (var row in (data as List)) {
        final mins = row['duration_minutes'] as int? ?? 0;
        final subjectName = row['topics']?['subjects']?['name'] as String? ?? 'Other';
        
        breakdown[subjectName] = (breakdown[subjectName] ?? 0) + mins;
      }
      return breakdown;
    } catch (e) {
      debugPrint('Breakdown error: $e');
      return {};
    }
  }

  // ── ACHIEVEMENT CHECKER ──

  Future<List<String>> checkAchievements() async {
    try {
      final userId = _supabase.auth.currentUser?.id;
      if (userId == null) return [];

      final profileRes = await _supabase
          .from(SupabaseService.profiles)
          .select('current_streak')
          .eq('id', userId)
          .single();
      
      final currentStreak = profileRes['current_streak'] ?? 0;

      final topicsRes = await _supabase
          .from(SupabaseService.topics)
          .select('id, times_revised')
          .eq('user_id', userId)
          .eq('status', 'completed');
      
      final completedList = topicsRes as List;
      final completedCount = completedList.length;
      final totalRevisions = completedList.fold<int>(0, (sum, t) => sum + (t['times_revised'] as int? ?? 0));

      List<Map<String, String>> earned = [];

      if (completedCount == 1) earned.add({'id': 'first_topic', 'msg': 'Completed your first study topic! Keep going.'});
      if (completedCount == 10) earned.add({'id': 'ten_topics', 'msg': '10 Topics completed! You\'re building momentum.'});
      if (completedCount == 50) earned.add({'id': 'fifty_topics', 'msg': '50 Topics! You are a master of consistency.'});
      if (currentStreak == 7) earned.add({'id': 'week_streak', 'msg': '7 Day Streak! A full week of dedication.'});
      if (currentStreak == 30) earned.add({'id': 'month_streak', 'msg': '30 Day Streak! A whole month of focused study.'});
      if (totalRevisions == 1) earned.add({'id': 'first_revision', 'msg': 'First Revision complete! Spaced repetition is working.'});

      List<String> newAchievements = [];
      for (var ach in earned) {
        // Check if already notified (simple check: if a notification with this title exists)
        final alreadyLogged = await _supabase
            .from(SupabaseService.notificationsLog)
            .select('id')
            .eq('user_id', userId)
            .eq('data->>achievement_id', ach['id'] as Object)
            .maybeSingle();
        
        if (alreadyLogged == null) {
          await _supabase.from(SupabaseService.notificationsLog).insert({
            'user_id': userId,
            'type': 'achievement',
            'title': 'Achievement Unlocked!',
            'body': ach['msg'],
            'data': {'achievement_id': ach['id']},
          });
          newAchievements.add(ach['id']!);
        }
      }

      return newAchievements;
    } catch (e) {
      debugPrint('Achievement checker error: $e');
      return [];
    }
  }
}
