import 'package:flutter/foundation.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../models/index.dart';
import 'supabase_service.dart';

class FlashcardService {
  final SupabaseClient _supabase = SupabaseService.client;

  // ── CRUD ──

  Future<List<Flashcard>> fetchFlashcards({String? topicId, String? examId}) async {
    try {
      final userId = _supabase.auth.currentUser?.id;
      if (userId == null) throw const AuthException('User not logged in');

      var query = _supabase.from(SupabaseService.flashcards).select();

      if (topicId != null) {
        query = query.eq('topic_id', topicId);
      } else if (examId != null) {
        query = query.eq('exam_id', examId);
      } else {
        query = query.eq('user_id', userId);
      }

      final data = await query.order('created_at', ascending: false);
      return (data as List).map((json) => Flashcard.fromJson(json)).toList();
    } catch (e) {
      throw Exception('Failed to fetch flashcards: $e');
    }
  }

  Future<List<Flashcard>> fetchDueCards() async {
    try {
      final userId = _supabase.auth.currentUser?.id;
      if (userId == null) throw const AuthException('User not logged in');

      final todayStr = DateTime.now().toIso8601String().split('T').first;

      final data = await _supabase
          .from(SupabaseService.flashcards)
          .select()
          .eq('user_id', userId)
          .lte('next_review_due', todayStr)
          .order('next_review_due', ascending: true);

      return (data as List).map((json) => Flashcard.fromJson(json)).toList();
    } catch (e) {
      throw Exception('Failed to fetch due flashcards: $e');
    }
  }

  Future<int> fetchDueCardCount() async {
    try {
      final userId = _supabase.auth.currentUser?.id;
      if (userId == null) return 0;

      final todayStr = DateTime.now().toIso8601String().split('T').first;

      final res = await _supabase
          .from(SupabaseService.flashcards)
          .select('id')
          .eq('user_id', userId)
          .lte('next_review_due', todayStr);
      
      return (res as List).length;
    } catch (e) {
      debugPrint('Error fetching due card count: $e');
      return 0;
    }
  }

  Future<Flashcard> createFlashcard({
    required String topicId,
    required String examId,
    required String frontText,
    required String backText,
  }) async {
    try {
      final userId = _supabase.auth.currentUser?.id;
      if (userId == null) throw const AuthException('User not logged in');

      final todayStr = DateTime.now().toIso8601String().split('T').first;

      final data = await _supabase
          .from(SupabaseService.flashcards)
          .insert({
            'user_id': userId,
            'topic_id': topicId,
            'exam_id': examId,
            'front_text': frontText,
            'back_text': backText,
            'next_review_due': todayStr,
            'ease_factor': 2.5,
            'interval_days': 1,
            'times_reviewed': 0,
            'difficulty': 'medium',
          })
          .select()
          .single();

      return Flashcard.fromJson(data);
    } catch (e) {
      throw Exception('Failed to create flashcard: $e');
    }
  }

  Future<Flashcard> updateFlashcard(
    String flashcardId, {
    String? frontText,
    String? backText,
  }) async {
    try {
      Map<String, dynamic> updates = {};
      if (frontText != null) updates['front_text'] = frontText;
      if (backText != null) updates['back_text'] = backText;
      updates['updated_at'] = DateTime.now().toIso8601String();

      final data = await _supabase
          .from(SupabaseService.flashcards)
          .update(updates)
          .eq('id', flashcardId)
          .select()
          .single();

      return Flashcard.fromJson(data);
    } catch (e) {
      throw Exception('Failed to update flashcard: $e');
    }
  }

  Future<void> deleteFlashcard(String flashcardId) async {
    try {
      await _supabase.from(SupabaseService.flashcards).delete().eq('id', flashcardId);
    } catch (e) {
      throw Exception('Failed to delete flashcard: $e');
    }
  }

  // ── SM-2 SPACED REPETITION ──

  Future<Flashcard> rateCard({
    required String flashcardId,
    required int rating, // 0 = Hard, 3 = Ok, 5 = Easy
  }) async {
    try {
      // 1. Fetch current card
      final res = await _supabase
          .from(SupabaseService.flashcards)
          .select()
          .eq('id', flashcardId)
          .single();
      
      final card = Flashcard.fromJson(res);

      double newEaseFactor = card.easeFactor;
      int newInterval = card.intervalDays;
      int timesReviewed = card.timesReviewed;

      if (rating < 3) {
        // Fail: review again tomorrow
        newInterval = 1;
        // Ease factor unchanged on fail per requirement
      } else {
        // Success
        if (timesReviewed == 0) {
          newInterval = 1;
        } else if (timesReviewed == 1) {
          newInterval = 6;
        } else {
          newInterval = (card.intervalDays * card.easeFactor).round();
        }

        // Update ease factor (SM-2 formula)
        // EF = EF + (0.1 - (5 - q) * (0.08 + (5 - q) * 0.02))
        final q = rating;
        newEaseFactor = card.easeFactor + (0.1 - (5 - q) * (0.08 + (5 - q) * 0.02));
        if (newEaseFactor < 1.3) newEaseFactor = 1.3;
      }

      String newDifficulty = 'medium';
      if (rating <= 1) {
        newDifficulty = 'hard';
      } else if (rating <= 3) {
        newDifficulty = 'medium';
      } else {
        newDifficulty = 'easy';
      }

      final nextReviewDue = DateTime.now().add(Duration(days: newInterval));
      final todayStr = nextReviewDue.toIso8601String().split('T').first;

      final data = await _supabase
          .from(SupabaseService.flashcards)
          .update({
            'ease_factor': newEaseFactor,
            'interval_days': newInterval,
            'times_reviewed': timesReviewed + 1,
            'last_reviewed_at': DateTime.now().toIso8601String(),
            'next_review_due': todayStr,
            'difficulty': newDifficulty,
            'updated_at': DateTime.now().toIso8601String(),
          })
          .eq('id', flashcardId)
          .select()
          .single();

      return Flashcard.fromJson(data);
    } catch (e) {
      throw Exception('Failed to rate flashcard: $e');
    }
  }

  // ── REVIEW SESSION ──

  Future<List<Flashcard>> startReviewSession({String? subjectFilter}) async {
    try {
      final userId = _supabase.auth.currentUser?.id;
      if (userId == null) throw const AuthException('User not logged in');

      final todayStr = DateTime.now().toIso8601String().split('T').first;

      if (subjectFilter != null) {
        // We join with topics to filter by subject_id
        // Join requirement: flashcards -> topics
        final data = await _supabase
            .from(SupabaseService.flashcards)
            .select('*, topics!inner(subject_id)')
            .eq('user_id', userId)
            .lte('next_review_due', todayStr)
            .eq('topics.subject_id', subjectFilter);
        
        List<Flashcard> cards = (data as List).map((json) => Flashcard.fromJson(json)).toList();
        cards.shuffle();
        return cards;
      } else {
        final data = await _supabase
            .from(SupabaseService.flashcards)
            .select()
            .eq('user_id', userId)
            .lte('next_review_due', todayStr);
            
        List<Flashcard> cards = (data as List).map((json) => Flashcard.fromJson(json)).toList();
        cards.shuffle();
        return cards;
      }
    } catch (e) {
      throw Exception('Failed to start review session: $e');
    }
  }

  Map<String, int> getSessionStats(List<Flashcard> reviewedCards) {
    int easy = 0;
    int medium = 0;
    int hard = 0;

    for (var card in reviewedCards) {
      if (card.difficulty == 'easy') easy++;
      if (card.difficulty == 'medium') medium++;
      if (card.difficulty == 'hard') hard++;
    }

    return {
      'easy': easy,
      'medium': medium,
      'hard': hard,
      'total': reviewedCards.length,
    };
  }
}
