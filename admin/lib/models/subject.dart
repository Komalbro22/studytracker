import 'dart:ui';

class Subject {
  final String id;
  final String examId;
  final String userId;
  final String name;
  final String? colorHex;
  final double weightage;
  final int totalTopics;
  final int completedTopics;
  final double progress;
  final int displayOrder;
  final DateTime? createdAt;

  const Subject({
    required this.id,
    required this.examId,
    required this.userId,
    required this.name,
    this.colorHex,
    this.weightage = 0.0,
    this.totalTopics = 0,
    this.completedTopics = 0,
    this.progress = 0.0,
    this.displayOrder = 0,
    this.createdAt,
  });

  Color get color {
    if (colorHex == null || colorHex!.isEmpty) return const Color(0xFF6C63FF);
    final hex = colorHex!.replaceAll('#', '0xFF');
    return Color(int.tryParse(hex) ?? 0xFF6C63FF);
  }

  factory Subject.fromJson(Map<String, dynamic> json) {
    return Subject(
      id: json['id'] as String,
      examId: json['exam_id'] as String,
      userId: json['user_id'] as String,
      name: json['name'] as String,
      colorHex: json['color_hex'] as String?,
      weightage: (json['weightage'] as num?)?.toDouble() ?? 0.0,
      totalTopics: json['total_topics'] as int? ?? 0,
      completedTopics: json['completed_topics'] as int? ?? 0,
      progress: (json['progress'] as num?)?.toDouble() ?? 0.0,
      displayOrder: json['display_order'] as int? ?? 0,
      createdAt: json['created_at'] != null ? DateTime.tryParse(json['created_at']) : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'exam_id': examId,
      'user_id': userId,
      'name': name,
      'color_hex': colorHex,
      'weightage': weightage,
      'total_topics': totalTopics,
      'completed_topics': completedTopics,
      'progress': progress,
      'display_order': displayOrder,
      'created_at': createdAt?.toIso8601String(),
    };
  }

  Subject copyWith({
    String? id,
    String? examId,
    String? userId,
    String? name,
    String? colorHex,
    double? weightage,
    int? totalTopics,
    int? completedTopics,
    double? progress,
    int? displayOrder,
    DateTime? createdAt,
  }) {
    return Subject(
      id: id ?? this.id,
      examId: examId ?? this.examId,
      userId: userId ?? this.userId,
      name: name ?? this.name,
      colorHex: colorHex ?? this.colorHex,
      weightage: weightage ?? this.weightage,
      totalTopics: totalTopics ?? this.totalTopics,
      completedTopics: completedTopics ?? this.completedTopics,
      progress: progress ?? this.progress,
      displayOrder: displayOrder ?? this.displayOrder,
      createdAt: createdAt ?? this.createdAt,
    );
  }
}
