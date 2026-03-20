class Chapter {
  final String id;
  final String subjectId;
  final String examId;
  final String userId;
  final String name;
  final double weightage;
  final int displayOrder;
  final int totalTopics;
  final int completedTopics;
  final double progress;
  final DateTime? createdAt;

  const Chapter({
    required this.id,
    required this.subjectId,
    required this.examId,
    required this.userId,
    required this.name,
    this.weightage = 0.0,
    this.displayOrder = 0,
    this.totalTopics = 0,
    this.completedTopics = 0,
    this.progress = 0.0,
    this.createdAt,
  });

  factory Chapter.fromJson(Map<String, dynamic> json) {
    return Chapter(
      id: json['id'] as String,
      subjectId: json['subject_id'] as String,
      examId: json['exam_id'] as String,
      userId: json['user_id'] as String,
      name: json['name'] as String,
      weightage: (json['weightage'] as num?)?.toDouble() ?? 0.0,
      displayOrder: json['display_order'] as int? ?? 0,
      totalTopics: json['total_topics'] as int? ?? 0,
      completedTopics: json['completed_topics'] as int? ?? 0,
      progress: (json['progress'] as num?)?.toDouble() ?? 0.0,
      createdAt: json['created_at'] != null ? DateTime.tryParse(json['created_at']) : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'subject_id': subjectId,
      'exam_id': examId,
      'user_id': userId,
      'name': name,
      'weightage': weightage,
      'display_order': displayOrder,
      'total_topics': totalTopics,
      'completed_topics': completedTopics,
      'progress': progress,
      'created_at': createdAt?.toIso8601String(),
    };
  }

  Chapter copyWith({
    String? id,
    String? subjectId,
    String? examId,
    String? userId,
    String? name,
    double? weightage,
    int? displayOrder,
    int? totalTopics,
    int? completedTopics,
    double? progress,
    DateTime? createdAt,
  }) {
    return Chapter(
      id: id ?? this.id,
      subjectId: subjectId ?? this.subjectId,
      examId: examId ?? this.examId,
      userId: userId ?? this.userId,
      name: name ?? this.name,
      weightage: weightage ?? this.weightage,
      displayOrder: displayOrder ?? this.displayOrder,
      totalTopics: totalTopics ?? this.totalTopics,
      completedTopics: completedTopics ?? this.completedTopics,
      progress: progress ?? this.progress,
      createdAt: createdAt ?? this.createdAt,
    );
  }
}
