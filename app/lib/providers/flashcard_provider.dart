import 'package:flutter/material.dart';
import '../models/index.dart';
import '../services/flashcard_service.dart';

class FlashcardProvider extends ChangeNotifier {
  final FlashcardService _flashcardService = FlashcardService();

  List<Flashcard> _flashcards = [];
  List<Flashcard> _dueCards = [];
  List<Flashcard> _reviewSession = [];
  int _currentReviewIndex = 0;
  bool _isFlipped = false;
  int _sessionEasy = 0, _sessionMedium = 0, _sessionHard = 0;
  bool _isLoading = false;

  List<Flashcard> get flashcards => _flashcards;
  List<Flashcard> get dueCards => _dueCards;
  List<Flashcard> get reviewSession => _reviewSession;
  int get currentReviewIndex => _currentReviewIndex;
  bool get isFlipped => _isFlipped;
  bool get isLoading => _isLoading;
  bool get isReviewComplete => _reviewSession.isNotEmpty && _currentReviewIndex >= _reviewSession.length;

  Map<String, int> get sessionStats => {
    'easy': _sessionEasy,
    'medium': _sessionMedium,
    'hard': _sessionHard,
    'total': _sessionEasy + _sessionMedium + _sessionHard,
  };

  Future<void> fetchFlashcards({String? topicId, String? examId}) async {
    _isLoading = true;
    notifyListeners();
    try {
      _flashcards = await _flashcardService.fetchFlashcards(topicId: topicId, examId: examId);
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> fetchDueCards() async {
    _isLoading = true;
    notifyListeners();
    try {
      _dueCards = await _flashcardService.fetchDueCards();
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> addFlashcard({
    required String topicId,
    required String examId,
    required String frontText,
    required String backText,
  }) async {
    final card = await _flashcardService.createFlashcard(
      topicId: topicId,
      examId: examId,
      frontText: frontText,
      backText: backText,
    );
    _flashcards.insert(0, card);
    notifyListeners();
  }

  Future<void> deleteFlashcard(String flashcardId) async {
    await _flashcardService.deleteFlashcard(flashcardId);
    _flashcards.removeWhere((c) => c.id == flashcardId);
    notifyListeners();
  }

  Future<void> startReviewSession({String? subjectFilter}) async {
    _isLoading = true;
    notifyListeners();
    try {
      _reviewSession = await _flashcardService.startReviewSession(subjectFilter: subjectFilter);
      _currentReviewIndex = 0;
      _isFlipped = false;
      _sessionEasy = 0;
      _sessionMedium = 0;
      _sessionHard = 0;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  void flipCard() {
    _isFlipped = !_isFlipped;
    notifyListeners();
  }

  Future<void> rateCurrentCard(int rating) async {
    if (_currentReviewIndex >= _reviewSession.length) return;
    
    final card = _reviewSession[_currentReviewIndex];
    await _flashcardService.rateCard(flashcardId: card.id, rating: rating);
    
    if (rating >= 4) {
      _sessionEasy++;
    } else if (rating >= 3) {
      _sessionMedium++;
    } else {
      _sessionHard++;
    }

    _currentReviewIndex++;
    _isFlipped = false;
    notifyListeners();
  }

  void nextCard() {
    if (_currentReviewIndex < _reviewSession.length) {
      _currentReviewIndex++;
      _isFlipped = false;
      notifyListeners();
    }
  }
}
