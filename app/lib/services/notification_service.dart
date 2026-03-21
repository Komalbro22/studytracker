import 'package:flutter/foundation.dart';
import 'package:onesignal_flutter/onesignal_flutter.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../models/index.dart';
import 'supabase_service.dart';

class NotificationService {
  final SupabaseClient _supabase = SupabaseService.client;

  static final NotificationService _instance = NotificationService._internal();
  factory NotificationService() => _instance;
  NotificationService._internal();

  // ── INITIALIZATION ──

  Future<void> initialize() async {
    // Note: The App ID should ideally be fetched from environment variables
    const appId = String.fromEnvironment('ONESIGNAL_APP_ID');
    if (appId.isNotEmpty) {
      OneSignal.initialize(appId);
      OneSignal.Notifications.requestPermission(true);
      
      // Setup listener for auth state to log in/out of OneSignal
      _supabase.auth.onAuthStateChange.listen((data) {
        final session = data.session;
        if (session != null) {
          OneSignal.login(session.user.id);
        } else {
          OneSignal.logout();
        }
      });
    } else {
      debugPrint('ONESIGNAL_APP_ID not found in environment');
    }
  }

  // ── LOCAL SCHEDULED NOTIFICATIONS ──
  // Replaced by OneSignal server-side scheduling where applicable or removed 
  // since OneSignal doesn't support local scheduled notifications the same way.
  // We'll keep method signatures to avoid breaking UI code.

  Future<void> scheduleDailyPlanReminder() async {}
  Future<void> scheduleStreakProtection() async {}
  Future<void> scheduleExamCountdownAlerts(Exam exam) async {}
  Future<void> cancelExamAlerts(String examId) async {}

  // ── IN-APP NOTIFICATION LOG ──

  Future<void> saveNotification({
    required String userId,
    required String type,
    required String title,
    String? body,
    Map<String, dynamic>? data,
  }) async {
    try {
      await _supabase.from(SupabaseService.notificationsLog).insert({
        'user_id': userId,
        'type': type,
        'title': title,
        'body': body,
        'data': data,
        'sent_at': DateTime.now().toIso8601String(),
      });
    } catch (e) {
      throw Exception('Failed to save notification: $e');
    }
  }

  Future<List<NotificationItem>> fetchNotifications() async {
    try {
      final userId = _supabase.auth.currentUser?.id;
      final data = await _supabase
          .from(SupabaseService.notificationsLog)
          .select()
          .eq('user_id', userId!)
          .order('sent_at', ascending: false)
          .limit(50);

      return (data as List).map((json) => NotificationItem.fromJson(json)).toList();
    } catch (e) {
      throw Exception('Failed to fetch notifications: $e');
    }
  }

  Future<int> fetchUnreadCount() async {
    try {
      final userId = _supabase.auth.currentUser?.id;
      if (userId == null) return 0;

      final res = await _supabase
          .from(SupabaseService.notificationsLog)
          .select('id')
          .eq('user_id', userId)
          .eq('is_read', false);
      
      return (res as List).length;
    } catch (e) {
      return 0;
    }
  }

  Future<void> markAsRead(String notificationId) async {
    try {
      await _supabase
          .from(SupabaseService.notificationsLog)
          .update({'is_read': true})
          .eq('id', notificationId);
    } catch (e) {
      throw Exception('Failed to mark as read: $e');
    }
  }

  Future<void> markAllAsRead() async {
    try {
      final userId = _supabase.auth.currentUser?.id;
      await _supabase
          .from(SupabaseService.notificationsLog)
          .update({'is_read': true})
          .eq('user_id', userId!)
          .eq('is_read', false);
    } catch (e) {
      throw Exception('Failed to mark all as read: $e');
    }
  }

  // ── ACHIEVEMENT NOTIFICATIONS ──

  Future<void> sendAchievementNotification(String achievementName) async {
    final userId = _supabase.auth.currentUser?.id;
    if (userId == null) return;

    Map<String, String> achievementMap = {
      'first_topic': 'You completed your first topic! 🎉',
      'ten_topics': '10 topics done! You\'re building momentum! 💪',
      'fifty_topics': '50 topics! You\'re unstoppable! 🚀',
      'week_streak': '7-day streak! Incredible discipline! 🔥',
      'month_streak': '30-day streak! You\'re a study machine! 🏆',
      'first_revision': 'First revision complete! Your memory is getting stronger! 🧠',
    };

    final message = achievementMap[achievementName] ?? 'Achievement Unlocked!';

    try {
      await _supabase.functions.invoke('send-notification', body: {
        'user_id': userId,
        'title': 'Achievement Unlocked!',
        'body': message,
        'data': {'achievement_id': achievementName},
      });
    } catch (e) {
      debugPrint('Error triggering notification via edge function: $e');
    }

    // Save to log
    await saveNotification(
      userId: userId,
      type: 'achievement',
      title: 'Achievement Unlocked!',
      body: message,
      data: {'achievement_id': achievementName},
    );
  }
}
