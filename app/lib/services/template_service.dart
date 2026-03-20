import 'package:supabase_flutter/supabase_flutter.dart';
import '../models/index.dart';
import 'supabase_service.dart';

class TemplateService {
  final SupabaseClient _supabase = SupabaseService.client;

  // ── BROWSING ──

  Future<List<Template>> fetchOfficialTemplates() async {
    try {
      final data = await _supabase
          .from(SupabaseService.templates)
          .select()
          .eq('is_official', true)
          .eq('status', 'published')
          .order('use_count', ascending: false);

      return (data as List).map((json) => Template.fromJson(json)).toList();
    } catch (e) {
      throw Exception('Failed to fetch official templates: $e');
    }
  }

  Future<List<Template>> fetchCommunityTemplates() async {
    try {
      final data = await _supabase
          .from(SupabaseService.templates)
          .select()
          .eq('is_official', false)
          .eq('is_public', true)
          .eq('status', 'published')
          .order('use_count', ascending: false);

      return (data as List).map((json) => Template.fromJson(json)).toList();
    } catch (e) {
      throw Exception('Failed to fetch community templates: $e');
    }
  }

  Future<List<Template>> fetchMyTemplates() async {
    try {
      final userId = _supabase.auth.currentUser?.id;
      if (userId == null) throw const AuthException('User not logged in');

      final data = await _supabase
          .from(SupabaseService.templates)
          .select()
          .eq('created_by', userId)
          .order('created_at', ascending: false);

      return (data as List).map((json) => Template.fromJson(json)).toList();
    } catch (e) {
      throw Exception('Failed to fetch my templates: $e');
    }
  }

  Future<List<Template>> searchTemplates(String query) async {
    try {
      final userId = _supabase.auth.currentUser?.id;
      final data = await _supabase
          .from(SupabaseService.templates)
          .select()
          .or('name.ilike.%$query%,exam_category.ilike.%$query%')
          .eq('status', 'published')
          .or('is_public.eq.true,created_by.eq.$userId');

      return (data as List).map((json) => Template.fromJson(json)).toList();
    } catch (e) {
      throw Exception('Failed to search templates: $e');
    }
  }

  Future<List<Template>> fetchFeaturedTemplates() async {
    try {
      final data = await _supabase
          .from(SupabaseService.templates)
          .select()
          .eq('is_featured', true)
          .eq('status', 'published');

      return (data as List).map((json) => Template.fromJson(json)).toList();
    } catch (e) {
      throw Exception('Failed to fetch featured templates: $e');
    }
  }

  // ── TEMPLATE DETAIL ──

  Future<Map<String, dynamic>> fetchTemplateDetail(String templateId) async {
    try {
      final templateData = await _supabase
          .from(SupabaseService.templates)
          .select()
          .eq('id', templateId)
          .single();
      
      final Template template = Template.fromJson(templateData);

      final subjectsData = await _supabase
          .from(SupabaseService.templateSubjects)
          .select()
          .eq('template_id', templateId)
          .order('display_order', ascending: true);
      
      final chaptersData = await _supabase
          .from(SupabaseService.templateChapters)
          .select()
          .eq('template_id', templateId)
          .order('display_order', ascending: true);
      
      final topicsData = await _supabase
          .from(SupabaseService.templateTopics)
          .select()
          .eq('template_id', templateId)
          .order('display_order', ascending: true);

      // Construct nested structure for UI if needed or just return flat lists
      return {
        'template': template,
        'subjects': subjectsData,
        'chapters': chaptersData,
        'topics': topicsData,
        'totalTopics': template.topicCount,
        'totalSubjects': template.subjectCount,
      };
    } catch (e) {
      throw Exception('Failed to fetch template detail: $e');
    }
  }

  // ── CREATE TEMPLATE FROM EXAM ──

  Future<Template> createTemplateFromExam({
    required String examId,
    required String name,
    required String examCategory,
    String? description,
    bool isPublic = false,
  }) async {
    try {
      final userId = _supabase.auth.currentUser?.id;
      if (userId == null) throw const AuthException('User not logged in');

      // 1. Fetch Exam Data
      final subjectsRes = await _supabase.from(SupabaseService.subjects).select().eq('exam_id', examId);
      final chaptersRes = await _supabase.from(SupabaseService.chapters).select().eq('exam_id', examId);
      final topicsRes = await _supabase.from(SupabaseService.topics).select().eq('exam_id', examId);

      // 2. Insert Template row
      final Map<String, dynamic> templatePayload = {
        'name': name,
        'exam_category': examCategory,
        'description': description,
        'is_public': isPublic,
        'status': 'draft',
        'is_official': false,
        'created_by': userId,
        'subject_count': subjectsRes.length,
        'topic_count': topicsRes.length,
      };

      if (isPublic) {
        templatePayload['status'] = 'pending';
      }

      final templateData = await _supabase
          .from(SupabaseService.templates)
          .insert(templatePayload)
          .select()
          .single();
      
      final String templateId = templateData['id'];

      // Mapping old IDs to new Template IDs
      Map<String, String> subjectMap = {};
      Map<String, String> chapterMap = {};

      // 3. Clone to Template Tables
      for (var s in subjectsRes) {
        final ts = await _supabase.from(SupabaseService.templateSubjects).insert({
          'template_id': templateId,
          'name': s['name'],
          'color_hex': s['color_hex'],
          'weightage': s['weightage'],
          'display_order': s['display_order'],
        }).select().single();
        subjectMap[s['id']] = ts['id'];
      }

      for (var c in chaptersRes) {
        final newSubjectId = subjectMap[c['subject_id']];
        if (newSubjectId == null) continue;
        
        final tc = await _supabase.from(SupabaseService.templateChapters).insert({
          'template_id': templateId,
          'template_subject_id': newSubjectId,
          'name': c['name'],
          'weightage': c['weightage'],
          'display_order': c['display_order'],
        }).select().single();
        chapterMap[c['id']] = tc['id'];
      }

      final List<Map<String, dynamic>> topicsToInsert = [];
      for (var t in topicsRes) {
        final newChapterId = chapterMap[t['chapter_id']];
        final newSubjectId = subjectMap[t['subject_id']];
        if (newChapterId == null || newSubjectId == null) continue;

        topicsToInsert.add({
          'template_id': templateId,
          'template_chapter_id': newChapterId,
          'template_subject_id': newSubjectId,
          'name': t['name'],
          'weightage': t['weightage'],
          'priority': t['priority'],
          'estimated_minutes': t['estimated_minutes'],
          'display_order': t['display_order'],
        });
      }

      if (topicsToInsert.isNotEmpty) {
        await _supabase.from(SupabaseService.templateTopics).insert(topicsToInsert);
      }

      return Template.fromJson(templateData);
    } catch (e) {
      throw Exception('Failed to create template from exam: $e');
    }
  }

  // ── TOGGLE VISIBILITY ──

  Future<Template> togglePublic(String templateId, bool isPublic) async {
    try {
      final template = await _supabase.from(SupabaseService.templates).select('status').eq('id', templateId).single();
      
      Map<String, dynamic> updates = {'is_public': isPublic};
      if (isPublic && template['status'] == 'draft') {
        updates['status'] = 'pending';
      }

      final data = await _supabase
          .from(SupabaseService.templates)
          .update(updates)
          .eq('id', templateId)
          .select()
          .single();

      return Template.fromJson(data);
    } catch (e) {
      throw Exception('Failed to toggle visibility: $e');
    }
  }

  // ── ADMIN FUNCTIONS ──

  Future<List<Template>> fetchPendingTemplates() async {
    try {
      final data = await _supabase
          .from(SupabaseService.templates)
          .select()
          .eq('status', 'pending')
          .order('created_at', ascending: true);

      return (data as List).map((json) => Template.fromJson(json)).toList();
    } catch (e) {
      throw Exception('Failed to fetch pending templates: $e');
    }
  }

  Future<Template> approveTemplate(String templateId) async {
    try {
      final data = await _supabase
          .from(SupabaseService.templates)
          .update({'status': 'published', 'updated_at': DateTime.now().toIso8601String()})
          .eq('id', templateId)
          .select()
          .single();

      final Template template = Template.fromJson(data);

      if (template.createdBy != null) {
        await _supabase.from(SupabaseService.notificationsLog).insert({
          'user_id': template.createdBy,
          'type': 'achievement',
          'title': 'Your template was approved!',
          'body': 'Your template "${template.name}" is now live for the community.',
        });
      }

      return template;
    } catch (e) {
      throw Exception('Failed to approve template: $e');
    }
  }

  Future<Template> rejectTemplate(String templateId, String reason) async {
    try {
      final data = await _supabase
          .from(SupabaseService.templates)
          .update({'status': 'rejected', 'updated_at': DateTime.now().toIso8601String()})
          .eq('id', templateId)
          .select()
          .single();

      final Template template = Template.fromJson(data);

      if (template.createdBy != null) {
        await _supabase.from(SupabaseService.notificationsLog).insert({
          'user_id': template.createdBy,
          'type': 'system',
          'title': 'Template Rejected',
          'body': 'Your template "${template.name}" was not approved. Reason: $reason',
        });
      }

      return template;
    } catch (e) {
      throw Exception('Failed to reject template: $e');
    }
  }

  Future<Template> featureTemplate(String templateId, bool isFeatured) async {
    try {
      final data = await _supabase
          .from(SupabaseService.templates)
          .update({'is_featured': isFeatured})
          .eq('id', templateId)
          .select()
          .single();

      return Template.fromJson(data);
    } catch (e) {
      throw Exception('Failed to feature template: $e');
    }
  }

  Future<void> createOfficialTemplate({
    required String name,
    required String examCategory,
    required String description,
    required List<Map<String, dynamic>> subjects,
  }) async {
    try {
      // 1. Create root template
      final templateRes = await _supabase.from(SupabaseService.templates).insert({
        'name': name,
        'exam_category': examCategory,
        'description': description,
        'is_official': true,
        'status': 'published',
        'is_public': true,
      }).select().single();
      
      final String templateId = templateRes['id'];

      int totalSubjects = 0;
      int totalTopics = 0;

      for (var s in subjects) {
        totalSubjects++;
        final ts = await _supabase.from(SupabaseService.templateSubjects).insert({
          'template_id': templateId,
          'name': s['name'],
          'color_hex': s['color_hex'] ?? '#6C63FF',
          'weightage': s['weightage'] ?? 0,
        }).select().single();
        
        final String tsId = ts['id'];
        final List chapters = s['chapters'] ?? [];

        for (var c in chapters) {
          final tc = await _supabase.from(SupabaseService.templateChapters).insert({
            'template_id': templateId,
            'template_subject_id': tsId,
            'name': c['name'],
            'weightage': c['weightage'] ?? 0,
          }).select().single();
          
          final String tcId = tc['id'];
          final List topics = c['topics'] ?? [];

          List<Map<String, dynamic>> topicsBatch = [];
          for (var t in topics) {
            totalTopics++;
            topicsBatch.add({
              'template_id': templateId,
              'template_subject_id': tsId,
              'template_chapter_id': tcId,
              'name': t['name'],
              'weightage': t['weightage'] ?? 0,
              'priority': t['priority'] ?? 2,
              'estimated_minutes': t['estimated_minutes'] ?? 45,
            });
          }
          if (topicsBatch.isNotEmpty) {
            await _supabase.from(SupabaseService.templateTopics).insert(topicsBatch);
          }
        }
      }

      // Update final counts
      await _supabase.from(SupabaseService.templates).update({
        'subject_count': totalSubjects,
        'topic_count': totalTopics,
      }).eq('id', templateId);

    } catch (e) {
      throw Exception('Failed to create official template: $e');
    }
  }
}
