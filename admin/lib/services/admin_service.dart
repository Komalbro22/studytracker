import 'package:flutter/foundation.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../models/index.dart';
import '../constants.dart';

class AdminService {
  late final SupabaseClient _serviceClient;

  AdminService() {
    _serviceClient = SupabaseClient(
      AppConstants.supabaseUrl,
      AppConstants.serviceRoleKey,
    );
  }

  // ── STATS ──
  Future<Map<String, dynamic>> fetchStats() async {
    try {
      final futures = [
        _serviceClient.from('profiles').select().count(CountOption.exact),
        _serviceClient.from('exams').select().eq('is_active', true).count(CountOption.exact),
        _serviceClient.from('templates').select().eq('status', 'published').count(CountOption.exact),
        _serviceClient.from('templates').select().eq('status', 'pending').count(CountOption.exact),
        _serviceClient.from('profiles').select().gte('created_at', DateTime.now().subtract(const Duration(days: 7)).toIso8601String()).count(CountOption.exact),
        _serviceClient.from('study_sessions').select().gte('started_at', DateTime.now().toIso8601String().substring(0, 10)).count(CountOption.exact),
        _serviceClient.from('topics').select().eq('status', 'completed').gte('last_studied_at', DateTime.now().toIso8601String().substring(0, 10)).count(CountOption.exact),
      ];
      
      final responses = await Future.wait(futures);

      return {
        'total_users': responses[0].count ?? 0,
        'active_exams': responses[1].count ?? 0,
        'published_templates': responses[2].count ?? 0,
        'pending_approvals': responses[3].count ?? 0,
        'new_users_week': responses[4].count ?? 0,
        'sessions_today': responses[5].count ?? 0,
        'topics_today': responses[6].count ?? 0,
      };
    } catch (e) {
      debugPrint('Admin Stat Error: $e');
      return {};
    }
  }

  Future<List<Map<String, dynamic>>> fetchRecentActivity() async {
    try {
      final data = await _serviceClient
          .from('notifications_log')
          .select('*')
          .order('sent_at', ascending: false)
          .limit(20);
      return List<Map<String, dynamic>>.from(data as List);
    } catch (e) {
      debugPrint('Admin Activity Error: $e');
      return [];
    }
  }

  // ── TEMPLATES ──
  Future<List<Template>> fetchTemplates({String? status, String? query}) async {
    try {
      var dbQuery = _serviceClient.from('templates').select('*, profiles(full_name)');
      
      if (status != null && status != 'all') {
        dbQuery = dbQuery.eq('status', status);
      }
      
      if (query != null && query.isNotEmpty) {
        dbQuery = dbQuery.ilike('name', '%$query%');
      }

      final data = await dbQuery.order('created_at', ascending: false);
      return (data as List).map((json) => Template.fromJson(json)).toList();
    } catch (e) {
      debugPrint('Admin Fetch Templates Error: $e');
      throw Exception('Failed to fetch templates');
    }
  }

  Future<void> approveTemplate(String id) async {
    await _serviceClient.from('templates').update({'status': 'published'}).eq('id', id);
    
    // Notify creator
    final t = await _serviceClient.from('templates').select('created_by, name').eq('id', id).single();
    if (t['created_by'] != null) {
      await _serviceClient.from('notifications_log').insert({
        'user_id': t['created_by'],
        'type': 'achievement',
        'title': 'Your template was approved!',
        'body': 'Your template "${t['name']}" is now live for the community.',
      });
    }
  }

  Future<void> rejectTemplate(String id, String reason) async {
    await _serviceClient.from('templates').update({
      'status': 'rejected',
      'rejection_reason': reason,
    }).eq('id', id);
    
    final t = await _serviceClient.from('templates').select('created_by, name').eq('id', id).single();
    if (t['created_by'] != null) {
      await _serviceClient.from('notifications_log').insert({
        'user_id': t['created_by'],
        'type': 'alert',
        'title': 'Template rejected',
        'body': 'Your template "${t['name']}" was rejected. Reason: $reason',
      });
    }
  }

  Future<void> featureTemplate(String id, bool featured) async {
    await _serviceClient.from('templates').update({'is_featured': featured}).eq('id', id);
  }

  Future<void> deleteTemplate(String id) async {
    await _serviceClient.from('templates').delete().eq('id', id);
  }

  Future<void> createOfficialTemplate({
    required String name,
    required String category,
    required String description,
    required List<Map<String, dynamic>> subjects,
    bool isFeatured = false,
  }) async {
    final adminId = _serviceClient.auth.currentUser!.id;
    
    final templateData = await _serviceClient.from('templates').insert({
      'name': name,
      'exam_category': category,
      'description': description,
      'is_official': true,
      'is_featured': isFeatured,
      'status': 'published',
      'created_by': adminId,
    }).select().single();

    final templateId = templateData['id'];

    int totalTopics = 0;
    for (int i = 0; i < subjects.length; i++) {
      final s = subjects[i];
      final subjectData = await _serviceClient.from('template_subjects').insert({
        'template_id': templateId,
        'name': s['name'],
        'display_order': i,
      }).select().single();
      
      final subId = subjectData['id'];
      final chapters = s['chapters'] as List?;
      if (chapters != null) {
        for (int j = 0; j < chapters.length; j++) {
          final c = chapters[j];
          final chapterData = await _serviceClient.from('template_chapters').insert({
            'subject_id': subId,
            'name': c['name'],
            'display_order': j,
          }).select().single();
          
          final chapId = chapterData['id'];
          final topics = c['topics'] as List?;
          if (topics != null) {
            for (int k = 0; k < topics.length; k++) {
              final t = topics[k];
              await _serviceClient.from('template_topics').insert({
                'chapter_id': chapId,
                'name': t['name'],
                'estimated_minutes': t['estimated_minutes'] ?? 45,
                'priority': t['priority'] ?? 2,
                'display_order': k,
              });
              totalTopics++;
            }
          }
        }
      }
    }
    
    await _serviceClient.from('templates').update({
      'subject_count': subjects.length,
      'topic_count': totalTopics,
    }).eq('id', templateId);
  }

  // ── USERS ──
  Future<List<Profile>> fetchUsers({String? query, String? status}) async {
    try {
      var dbQuery = _serviceClient.from('profiles').select('*');
      
      if (query != null && query.isNotEmpty) {
        dbQuery = dbQuery.ilike('full_name', '%$query%');
      }
      
      if (status == 'admins') {
        dbQuery = dbQuery.eq('is_admin', true);
      }

      final data = await dbQuery.order('created_at', ascending: false);
      return (data as List).map((json) => Profile.fromJson(json)).toList();
    } catch (e) {
      debugPrint('Admin Fetch Users Error: $e');
      throw Exception('Failed to fetch users');
    }
  }

  Future<void> toggleAdmin(String userId, bool isAdmin) async {
    await _serviceClient.from('profiles').update({'is_admin': isAdmin}).eq('id', userId);
  }

  Future<void> deleteUser(String userId) async {
    await _serviceClient.auth.admin.deleteUser(userId);
  }
}
