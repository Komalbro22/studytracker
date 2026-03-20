import 'topic.dart';

class DailyPlanItem {
  final String id;
  final String dailyPlanId;
  final String userId;
  final String topicId;
  final String examId;
  final String? planType;
  final String? reason;
  final double? priorityScore;
  final int? estimatedMinutes;
  final bool isCompleted;
  final DateTime? completedAt;
  final int displayOrder;
  final DateTime? createdAt;
  
  // Joined relation object
  final Topic? topic;

  const DailyPlanItem({
    required this.id,
    required this.dailyPlanId,
    required this.userId,
    required this.topicId,
    required this.examId,
    this.planType,
    this.reason,
    this.priorityScore,
    this.estimatedMinutes,
    this.isCompleted = false,
    this.completedAt,
    this.displayOrder = 0,
    this.createdAt,
    this.topic,
  });

  factory DailyPlanItem.fromJson(Map<String, dynamic> json) {
    return DailyPlanItem(
      id: json['id'] as String,
      dailyPlanId: json['daily_plan_id'] as String,
      userId: json['user_id'] as String,
      topicId: json['topic_id'] as String,
      examId: json['exam_id'] as String? ?? '',
      planType: json['plan_type'] as String?,
      reason: json['reason'] as String?,
      priorityScore: (json['priority_score'] as num?)?.toDouble(),
      estimatedMinutes: json['estimated_minutes'] as int?,
      isCompleted: json['is_completed'] as bool? ?? false,
      completedAt: json['completed_at'] != null ? DateTime.tryParse(json['completed_at']) : null,
      displayOrder: json['display_order'] as int? ?? 0,
      createdAt: json['created_at'] != null ? DateTime.tryParse(json['created_at']) : null,
      topic: json['topics'] != null ? Topic.fromJson(json['topics']) : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'daily_plan_id': dailyPlanId,
      'user_id': userId,
      'topic_id': topicId,
      'exam_id': examId,
      'plan_type': planType,
      'reason': reason,
      'priority_score': priorityScore,
      'estimated_minutes': estimatedMinutes,
      'is_completed': isCompleted,
      'completed_at': completedAt?.toIso8601String(),
      'display_order': displayOrder,
      'created_at': createdAt?.toIso8601String(),
      // not writing joined topic back to this level
    };
  }

  DailyPlanItem copyWith({
    String? id,
    String? dailyPlanId,
    String? userId,
    String? topicId,
    String? examId,
    String? planType,
    String? reason,
    double? priorityScore,
    int? estimatedMinutes,
    bool? isCompleted,
    DateTime? completedAt,
    int? displayOrder,
    DateTime? createdAt,
    Topic? topic,
  }) {
    return DailyPlanItem(
      id: id ?? this.id,
      dailyPlanId: dailyPlanId ?? this.dailyPlanId,
      userId: userId ?? this.userId,
      topicId: topicId ?? this.topicId,
      examId: examId ?? this.examId,
      planType: planType ?? this.planType,
      reason: reason ?? this.reason,
      priorityScore: priorityScore ?? this.priorityScore,
      estimatedMinutes: estimatedMinutes ?? this.estimatedMinutes,
      isCompleted: isCompleted ?? this.isCompleted,
      completedAt: completedAt ?? this.completedAt,
      displayOrder: displayOrder ?? this.displayOrder,
      createdAt: createdAt ?? this.createdAt,
      topic: topic ?? this.topic,
    );
  }
}
