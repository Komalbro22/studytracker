import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:timezone/data/latest.dart' as tz;
import 'package:timezone/timezone.dart' as tz;
import 'package:supabase_flutter/supabase_flutter.dart';
import '../models/index.dart';
import 'supabase_service.dart';

class NotificationService {
  final FlutterLocalNotificationsPlugin _notificationsPlugin = FlutterLocalNotificationsPlugin();
  final SupabaseClient _supabase = SupabaseService.client;

  static final NotificationService _instance = NotificationService._internal();
  factory NotificationService() => _instance;
  NotificationService._internal();

  // ── INITIALIZATION ──

  Future<void> initialize() async {
    tz.initializeTimeZones();
    
    const AndroidInitializationSettings initializationSettingsAndroid =
        AndroidInitializationSettings('@mipmap/ic_launcher');
    
    const DarwinInitializationSettings initializationSettingsIOS =
        DarwinInitializationSettings(
      requestAlertPermission: true,
      requestBadgePermission: true,
      requestSoundPermission: true,
    );

    const InitializationSettings initializationSettings = InitializationSettings(
      android: initializationSettingsAndroid,
      iOS: initializationSettingsIOS,
    );

    await _notificationsPlugin.initialize(initializationSettings);

    // Create Android Channel
    const AndroidNotificationChannel channel = AndroidNotificationChannel(
      'studytracker_main',
      'StudyTracker Notifications',
      description: 'Main channel for study reminders and alerts',
      importance: Importance.max,
    );

    final androidPlugin = (_notificationsPlugin as dynamic)
        .resolvePlatformSpecificObject<AndroidFlutterLocalNotificationsPlugin>();
    await androidPlugin?.createNotificationChannel(channel);

    await _scheduleAllRecurringNotifications();
  }

  // ── LOCAL SCHEDULED NOTIFICATIONS ──

  Future<void> scheduleDailyPlanReminder() async {
    final now = tz.TZDateTime.now(tz.local);
    var scheduledDate = tz.TZDateTime(tz.local, now.year, now.month, now.day, 6, 0);
    if (scheduledDate.isBefore(now)) {
      scheduledDate = scheduledDate.add(const Duration(days: 1));
    }

    await _notificationsPlugin.zonedSchedule(
      1,
      'Your study plan is ready 📚',
      'Tap to see what to study today',
      scheduledDate,
      const NotificationDetails(
        android: AndroidNotificationDetails(
          'studytracker_main',
          'StudyTracker Notifications',
        ),
        iOS: DarwinNotificationDetails(),
      ),
      androidScheduleMode: AndroidScheduleMode.exactAllowWhileIdle,
      uiLocalNotificationDateInterpretation:
          UILocalNotificationDateInterpretation.absoluteTime,
      matchDateTimeComponents: DateTimeComponents.time,
    );
  }

  Future<void> scheduleStreakProtection() async {
    final now = tz.TZDateTime.now(tz.local);
    var scheduledDate = tz.TZDateTime(tz.local, now.year, now.month, now.day, 20, 0);
    if (scheduledDate.isBefore(now)) {
      scheduledDate = scheduledDate.add(const Duration(days: 1));
    }

    await _notificationsPlugin.zonedSchedule(
      2,
      'Don\'t break your streak! 🔥',
      'You haven\'t studied yet today. Keep the momentum going.',
      scheduledDate,
      const NotificationDetails(
        android: AndroidNotificationDetails(
          'studytracker_main',
          'StudyTracker Notifications',
        ),
        iOS: DarwinNotificationDetails(),
      ),
      androidScheduleMode: AndroidScheduleMode.exactAllowWhileIdle,
      uiLocalNotificationDateInterpretation:
          UILocalNotificationDateInterpretation.absoluteTime,
      matchDateTimeComponents: DateTimeComponents.time,
    );
  }

  Future<void> scheduleExamCountdownAlerts(Exam exam) async {
    final daysToAlert = [30, 14, 7, 3, 1];
    
    for (int days in daysToAlert) {
      final alertDate = exam.examDate.subtract(Duration(days: days));
      final scheduledDate = tz.TZDateTime.from(alertDate, tz.local).add(const Duration(hours: 9)); 

      if (scheduledDate.isAfter(tz.TZDateTime.now(tz.local))) {
        final notificationId = (exam.id.hashCode + days).abs();
        
        await _notificationsPlugin.zonedSchedule(
          notificationId,
          '${exam.name} is in $days days! ⏰',
          'Check your plan and make sure you\'re on track.',
          scheduledDate,
          const NotificationDetails(
            android: AndroidNotificationDetails(
              'studytracker_main',
              'StudyTracker Notifications',
            ),
            iOS: DarwinNotificationDetails(),
          ),
          androidScheduleMode: AndroidScheduleMode.exactAllowWhileIdle,
          uiLocalNotificationDateInterpretation:
              UILocalNotificationDateInterpretation.absoluteTime,
        );
      }
    }
  }

  Future<void> cancelExamAlerts(String examId) async {
    final daysToAlert = [30, 14, 7, 3, 1];
    for (int days in daysToAlert) {
      await _notificationsPlugin.cancel((examId.hashCode + days).abs());
    }
  }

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

    // Show local notification
    await _notificationsPlugin.show(
      achievementName.hashCode.abs(),
      'Achievement Unlocked!',
      message,
      const NotificationDetails(
        android: AndroidNotificationDetails(
          'studytracker_main',
          'StudyTracker Notifications',
        ),
        iOS: DarwinNotificationDetails(),
      ),
    );

    // Save to log
    await saveNotification(
      userId: userId,
      type: 'achievement',
      title: 'Achievement Unlocked!',
      body: message,
      data: {'achievement_id': achievementName},
    );
  }

  // ── PRIVATE HELPERS ──

  Future<void> _scheduleAllRecurringNotifications() async {
    await scheduleDailyPlanReminder();
    await scheduleStreakProtection();
  }
}
