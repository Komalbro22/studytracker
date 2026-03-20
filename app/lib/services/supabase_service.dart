import 'package:supabase_flutter/supabase_flutter.dart';

class SupabaseService {
  SupabaseService._();

  static SupabaseClient get client => Supabase.instance.client;
  
  static SupabaseQueryBuilder table(String name) => client.from(name);
  
  static GoTrueClient get auth => client.auth;

  // Table Names
  static const String profiles = 'profiles';
  static const String exams = 'exams';
  static const String subjects = 'subjects';
  static const String chapters = 'chapters';
  static const String topics = 'topics';
  static const String studySessions = 'study_sessions';
  static const String dailyPlans = 'daily_plans';
  static const String dailyPlanItems = 'daily_plan_items';
  static const String flashcards = 'flashcards';
  static const String templates = 'templates';
  static const String templateSubjects = 'template_subjects';
  static const String templateChapters = 'template_chapters';
  static const String templateTopics = 'template_topics';
  static const String notificationsLog = 'notifications_log';
}
