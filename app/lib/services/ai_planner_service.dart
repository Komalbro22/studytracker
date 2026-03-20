import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:google_generative_ai/google_generative_ai.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../models/index.dart';
import 'supabase_service.dart';
import 'exam_service.dart';

class AiPlannerService {
  final SupabaseClient _supabase = SupabaseService.client;
  final ExamService _examService = ExamService();

  // ── MAIN ENTRY POINT ──

  Future<DailyPlan> generateDailyPlan() async {
    try {
      final userId = _supabase.auth.currentUser?.id;
      if (userId == null) throw const AuthException('User not logged in');

      final today = DateTime.now();
      final dateStr = "${today.year}-${today.month.toString().padLeft(2, '0')}-${today.day.toString().padLeft(2, '0')}";

      // STEP 1 — Check if plan already exists for today
      final existingPlan = await fetchTodaysPlan();
      if (existingPlan != null && existingPlan.status == 'active') {
        return existingPlan;
      }

      // STEP 2 — Fetch user profile
      final profileRes = await _supabase
          .from(SupabaseService.profiles)
          .select('daily_study_goal_minutes')
          .eq('id', userId)
          .single();
      final dailyGoalMinutes = profileRes['daily_study_goal_minutes'] ?? 180;

      // STEP 3 — Fetch all active exams
      final activeExams = await _examService.fetchActiveExams();
      if (activeExams.isEmpty) {
        throw Exception('No active exams found. Create an exam first!');
      }

      // STEP 4 — For each exam, fetch all topics and calculate derived fields
      Map<String, List<Topic>> topicsPerExam = {};
      List<Topic> allTopics = [];

      for (var exam in activeExams) {
        final rawTopics = await _examService.fetchAllExamTopics(exam.id);
        
        // Calculate derived fields (locally for prompt, and detect status)
        List<Topic> derivedTopics = rawTopics.map((t) {
          // Note: The model already has nextRevisionDue etc. 
          // We calculate boolean helpers for the AI prompt context
          return t; 
        }).toList();

        topicsPerExam[exam.id] = derivedTopics;
        allTopics.addAll(derivedTopics);
        
        // STEP 5 — Run risk calculation per exam
        final daysUntilExam = exam.examDate.difference(today).inDays;
        await _calculateRisk(derivedTopics, daysUntilExam, dailyGoalMinutes);
      }

      // STEP 6 — Build Gemini prompt
      final prompt = _buildPrompt(activeExams, topicsPerExam, dailyGoalMinutes);

      // STEP 7 — Call Gemini Flash API
      const apiKey = String.fromEnvironment('GEMINI_API_KEY');
      if (apiKey.isEmpty) {
        throw Exception('GEMINI_API_KEY not found in environment');
      }

      final model = GenerativeModel(
        model: 'gemini-1.5-flash',
        apiKey: apiKey,
        generationConfig: GenerationConfig(
          temperature: 0.3,
          responseMimeType: 'application/json',
          maxOutputTokens: 2048,
        ),
      );

      final response = await model.generateContent([Content.text(prompt)]);
      final rawAiText = response.text;
      if (rawAiText == null) throw Exception('Gemini returned empty response');

      // STEP 8 — Parse JSON response
      final jsonResponse = jsonDecode(rawAiText);
      final List rawItems = jsonResponse['items'] ?? [];

      // Validate topic_ids
      final validTopicIds = allTopics.map((t) => t.id).toSet();
      final filteredItems = rawItems.where((item) {
        return validTopicIds.contains(item['topic_id']);
      }).toList();

      // STEP 9 — Save to Supabase
      final planData = {
        'user_id': userId,
        'plan_date': dateStr,
        'ai_prompt_used': prompt,
        'ai_response_raw': jsonResponse,
        'total_estimated_minutes': jsonResponse['total_estimated_minutes'] ?? 0,
        'status': 'active',
      };

      // Upsert plan
      final upsertedPlan = await _supabase
          .from(SupabaseService.dailyPlans)
          .upsert(planData, onConflict: 'user_id, plan_date')
          .select()
          .single();

      final planId = upsertedPlan['id'];

      // Delete old items if rescheduling
      await _supabase
          .from(SupabaseService.dailyPlanItems)
          .delete()
          .eq('daily_plan_id', planId);

      // Insert new items
      if (filteredItems.isNotEmpty) {
        final List<Map<String, dynamic>> itemsToInsert = [];
        for (int i = 0; i < filteredItems.length; i++) {
          final item = filteredItems[i];
          itemsToInsert.add({
            'daily_plan_id': planId,
            'user_id': userId,
            'topic_id': item['topic_id'],
            'plan_type': item['plan_type'] ?? 'new_study',
            'reason': item['reason'],
            'priority_score': item['priority_score'] ?? 50.0,
            'estimated_minutes': item['estimated_minutes'] ?? 45,
            'display_order': i + 1,
          });
        }
        await _supabase.from(SupabaseService.dailyPlanItems).insert(itemsToInsert);
      }

      // STEP 10 — Return DailyPlan with nested items
      final finalPlan = await fetchTodaysPlan();
      return finalPlan!;

    } catch (e) {
      debugPrint('AI Planner Error: $e');
      rethrow;
    }
  }

  // ── RISK CALCULATION ──

  Future<void> _calculateRisk(
    List<Topic> topics,
    int daysUntilExam,
    int dailyGoalMinutes,
  ) async {
    try {
      if (daysUntilExam <= 0) return;

      const int avgMinutesPerTopic = 45;
      final topicsRemaining = topics.where((t) => t.status != 'completed').toList();
      final revisionsPending = topics.where((t) => t.timesRevised < t.targetRevisions).length;

      final minutesNeeded = (topicsRemaining.length * avgMinutesPerTopic) + (revisionsPending * 20);
      final daysNeeded = minutesNeeded / dailyGoalMinutes;

      if (daysNeeded > daysUntilExam) {
        // High risk detected!
        // Sort by weightage ascending (lowest weightage/priority topics flagged first)
        topicsRemaining.sort((a, b) => a.weightage.compareTo(b.weightage));

        List<String> riskTopicIds = [];
        double currentMinutes = minutesNeeded.toDouble();
        int index = 0;
        
        while (currentMinutes / dailyGoalMinutes > daysUntilExam && index < topicsRemaining.length) {
          final t = topicsRemaining[index];
          riskTopicIds.add(t.id);
          currentMinutes -= avgMinutesPerTopic;
          index++;
        }

        if (riskTopicIds.isNotEmpty) {
          await _supabase
              .from(SupabaseService.topics)
              .update({'is_at_risk': true})
              .inFilter('id', riskTopicIds);
        }
      } else {
        // Clear risk if no longer high workload
        await _supabase
            .from(SupabaseService.topics)
            .update({'is_at_risk': false})
            .inFilter('id', topics.map((t) => t.id).toList());
      }
    } catch (e) {
      debugPrint('Risk calculation error: $e');
    }
  }

  // ── GEMINI PROMPT BUILDER ──

  String _buildPrompt(
    List<Exam> exams,
    Map<String, List<Topic>> topicsPerExam,
    int dailyGoalMinutes,
  ) {
    final todayDate = DateTime.now().toIso8601String().split('T').first;

    // Prepare a concise JSON for exams and topics
    List<Map<String, dynamic>> contextExams = [];
    for (var exam in exams) {
      final topics = topicsPerExam[exam.id] ?? [];
      contextExams.add({
        'id': exam.id,
        'name': exam.name,
        'daysUntilExam': exam.examDate.difference(DateTime.now()).inDays,
        'topics': topics.map((t) => {
          'id': t.id,
          'name': t.name,
          'weightage': t.weightage,
          'priority': t.priority,
          'timesStudied': t.timesStudied,
          'targetRevisions': t.targetRevisions,
          'timesRevised': t.timesRevised,
          'estimatedMinutes': t.estimatedMinutes,
          'isRevisionDue': t.nextRevisionDue != null && t.nextRevisionDue!.isBefore(DateTime.now().add(const Duration(days: 1))),
          'isNotStarted': t.timesStudied == 0,
          'status': t.status,
        }).toList(),
      });
    }

    final examsJson = jsonEncode(contextExams);

    return """
You are a smart study planner AI. Create an optimal study plan for TODAY only.

Student context:
- Daily study goal: $dailyGoalMinutes minutes
- Today: $todayDate

Active exams and topics:
$examsJson

Each topic has: id, name, weightage (%), priority (1=High/2=Med/3=Low),
timesStudied, targetRevisions, timesRevised, estimatedMinutes,
daysUntilExam, isRevisionDue, isNotStarted, status.

Rules for selecting today's topics:
1. Prioritize topics where isRevisionDue = true (revisions before new study)
2. Then select new topics: prefer high weightage + priority=1 + fewer daysUntilExam
3. Mix subjects — do not put all topics from same subject consecutively
4. Total estimatedMinutes must not exceed $dailyGoalMinutes * 1.2
5. Include at least 1 revision if any are due
6. For each topic, write a SHORT reason (max 12 words) why it is selected today
7. If a topic has daysUntilExam < 7, always include at least one of its topics

Respond ONLY in this exact JSON format, no other text:
{
  "plan_date": "$todayDate",
  "total_estimated_minutes": 0,
  "summary": "short 1-line summary of today's plan",
  "items": [
    {
      "topic_id": "uuid",
      "plan_type": "new_study",
      "reason": "High weightage, 44 days left, not started yet",
      "priority_score": 87.5,
      "estimated_minutes": 45,
      "display_order": 1
    }
  ]
}
""";
  }

  // ── FETCH TODAY'S PLAN ──

  Future<DailyPlan?> fetchTodaysPlan() async {
    try {
      final userId = _supabase.auth.currentUser?.id;
      if (userId == null) return null;

      final todayStr = DateTime.now().toIso8601String().split('T').first;

      final data = await _supabase
          .from(SupabaseService.dailyPlans)
          .select('*, daily_plan_items(*, topics(*))')
          .eq('user_id', userId)
          .eq('plan_date', todayStr)
          .maybeSingle();

      if (data == null) return null;

      // Map root plan
      DailyPlan plan = DailyPlan.fromJson(data);
      
      // Note: In local model DailyPlan, we might need to handle the List of items.
      // If models don't have nested List<DailyPlanItem>, we fetch them separately below.
      return plan;
    } catch (e) {
      debugPrint('Error fetching today\'s plan: $e');
      return null;
    }
  }

  Future<List<DailyPlanItem>> fetchPlanItems(String planId) async {
    try {
      final data = await _supabase
          .from(SupabaseService.dailyPlanItems)
          .select('*, topics(*)')
          .eq('daily_plan_id', planId)
          .order('display_order', ascending: true);

      return (data as List).map((json) => DailyPlanItem.fromJson(json)).toList();
    } catch (e) {
      throw Exception('Failed to fetch plan items: $e');
    }
  }

  // ── RESCHEDULE ──

  Future<DailyPlan> reschedulePlan() async {
    try {
      final userId = _supabase.auth.currentUser?.id;
      if (userId == null) throw const AuthException('User not logged in');
      
      final todayStr = DateTime.now().toIso8601String().split('T').first;

      // Mark current as skipped
      await _supabase
          .from(SupabaseService.dailyPlans)
          .update({'status': 'skipped'})
          .eq('user_id', userId)
          .eq('plan_date', todayStr);

      // Regenerate
      return await generateDailyPlan();
    } catch (e) {
      throw Exception('Failed to reschedule plan: $e');
    }
  }
}
