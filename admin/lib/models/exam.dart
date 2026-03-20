class Exam {
  final String id;
  final String userId;
  final String? templateId;
  final String name;
  final DateTime examDate;
  final int targetRevisions;
  final int totalTopics;
  final int completedTopics;
  final double overallProgress;
  final bool isActive;
  final DateTime? createdAt;
  final DateTime? updatedAt;

  const Exam({
    required this.id,
    required this.userId,
    this.templateId,
    required this.name,
    required this.examDate,
    this.targetRevisions = 2,
    this.totalTopics = 0,
    this.completedTopics = 0,
    this.overallProgress = 0.0,
    this.isActive = true,
    this.createdAt,
    this.updatedAt,
  });

  factory Exam.fromJson(Map<String, dynamic> json) {
    return Exam(
      id: json['id'] as String,
      userId: json['user_id'] as String,
      templateId: json['template_id'] as String?,
      name: json['name'] as String,
      examDate: DateTime.parse(json['exam_date']),
      targetRevisions: json['target_revisions'] as int? ?? 2,
      totalTopics: json['total_topics'] as int? ?? 0,
      completedTopics: json['completed_topics'] as int? ?? 0,
      overallProgress: (json['overall_progress'] as num?)?.toDouble() ?? 0.0,
      isActive: json['is_active'] as bool? ?? true,
      createdAt: json['created_at'] != null ? DateTime.tryParse(json['created_at']) : null,
      updatedAt: json['updated_at'] != null ? DateTime.tryParse(json['updated_at']) : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'user_id': userId,
      'template_id': templateId,
      'name': name,
      'exam_date': examDate.toIso8601String().split('T').first,
      'target_revisions': targetRevisions,
      'total_topics': totalTopics,
      'completed_topics': completedTopics,
      'overall_progress': overallProgress,
      'is_active': isActive,
      'created_at': createdAt?.toIso8601String(),
      'updated_at': updatedAt?.toIso8601String(),
    };
  }

  Exam copyWith({
    String? id,
    String? userId,
    String? templateId,
    String? name,
    DateTime? examDate,
    int? targetRevisions,
    int? totalTopics,
    int? completedTopics,
    double? overallProgress,
    bool? isActive,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return Exam(
      id: id ?? this.id,
      userId: userId ?? this.userId,
      templateId: templateId ?? this.templateId,
      name: name ?? this.name,
      examDate: examDate ?? this.examDate,
      targetRevisions: targetRevisions ?? this.targetRevisions,
      totalTopics: totalTopics ?? this.totalTopics,
      completedTopics: completedTopics ?? this.completedTopics,
      overallProgress: overallProgress ?? this.overallProgress,
      isActive: isActive ?? this.isActive,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }
}
