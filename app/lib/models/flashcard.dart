class Flashcard {
  final String id;
  final String userId;
  final String topicId;
  final String examId;
  final String frontText;
  final String backText;
  final String difficulty;
  final int timesReviewed;
  final DateTime? lastReviewedAt;
  final DateTime? nextReviewDue;
  final double easeFactor;
  final int intervalDays;
  final DateTime? createdAt;

  const Flashcard({
    required this.id,
    required this.userId,
    required this.topicId,
    required this.examId,
    required this.frontText,
    required this.backText,
    this.difficulty = 'medium',
    this.timesReviewed = 0,
    this.lastReviewedAt,
    this.nextReviewDue,
    this.easeFactor = 2.5,
    this.intervalDays = 1,
    this.createdAt,
  });

  factory Flashcard.fromJson(Map<String, dynamic> json) {
    return Flashcard(
      id: json['id'] as String,
      userId: json['user_id'] as String,
      topicId: json['topic_id'] as String,
      examId: json['exam_id'] as String,
      frontText: json['front_text'] as String,
      backText: json['back_text'] as String,
      difficulty: json['difficulty'] as String? ?? 'medium',
      timesReviewed: json['times_reviewed'] as int? ?? 0,
      lastReviewedAt: json['last_reviewed_at'] != null ? DateTime.tryParse(json['last_reviewed_at']) : null,
      nextReviewDue: json['next_review_due'] != null ? DateTime.tryParse(json['next_review_due']) : null,
      easeFactor: (json['ease_factor'] as num?)?.toDouble() ?? 2.5,
      intervalDays: json['interval_days'] as int? ?? 1,
      createdAt: json['created_at'] != null ? DateTime.tryParse(json['created_at']) : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'user_id': userId,
      'topic_id': topicId,
      'exam_id': examId,
      'front_text': frontText,
      'back_text': backText,
      'difficulty': difficulty,
      'times_reviewed': timesReviewed,
      'last_reviewed_at': lastReviewedAt?.toIso8601String(),
      'next_review_due': nextReviewDue?.toIso8601String().split('T').first,
      'ease_factor': easeFactor,
      'interval_days': intervalDays,
      'created_at': createdAt?.toIso8601String(),
    };
  }

  Flashcard copyWith({
    String? id,
    String? userId,
    String? topicId,
    String? examId,
    String? frontText,
    String? backText,
    String? difficulty,
    int? timesReviewed,
    DateTime? lastReviewedAt,
    DateTime? nextReviewDue,
    double? easeFactor,
    int? intervalDays,
    DateTime? createdAt,
  }) {
    return Flashcard(
      id: id ?? this.id,
      userId: userId ?? this.userId,
      topicId: topicId ?? this.topicId,
      examId: examId ?? this.examId,
      frontText: frontText ?? this.frontText,
      backText: backText ?? this.backText,
      difficulty: difficulty ?? this.difficulty,
      timesReviewed: timesReviewed ?? this.timesReviewed,
      lastReviewedAt: lastReviewedAt ?? this.lastReviewedAt,
      nextReviewDue: nextReviewDue ?? this.nextReviewDue,
      easeFactor: easeFactor ?? this.easeFactor,
      intervalDays: intervalDays ?? this.intervalDays,
      createdAt: createdAt ?? this.createdAt,
    );
  }
}
