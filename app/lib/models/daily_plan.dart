import 'daily_plan_item.dart';

class DailyPlan {
  final String id;
  final String userId;
  final DateTime planDate;
  final DateTime? generatedAt;
  final String? aiPromptUsed;
  final Map<String, dynamic>? aiResponseRaw;
  final String status;
  final int totalEstimatedMinutes;
  final int actualMinutes;
  final double completionRate;
  final DateTime? createdAt;
  
  // Nested relation
  final List<DailyPlanItem>? items;

  const DailyPlan({
    required this.id,
    required this.userId,
    required this.planDate,
    this.generatedAt,
    this.aiPromptUsed,
    this.aiResponseRaw,
    this.status = 'active',
    this.totalEstimatedMinutes = 0,
    this.actualMinutes = 0,
    this.completionRate = 0.0,
    this.createdAt,
    this.items,
  });

  factory DailyPlan.fromJson(Map<String, dynamic> json) {
    return DailyPlan(
      id: json['id'] as String,
      userId: json['user_id'] as String,
      planDate: DateTime.parse(json['plan_date']),
      generatedAt: json['generated_at'] != null ? DateTime.tryParse(json['generated_at']) : null,
      aiPromptUsed: json['ai_prompt_used'] as String?,
      aiResponseRaw: json['ai_response_raw'] as Map<String, dynamic>?,
      status: json['status'] as String? ?? 'active',
      totalEstimatedMinutes: json['total_estimated_minutes'] as int? ?? 0,
      actualMinutes: json['actual_minutes'] as int? ?? 0,
      completionRate: (json['completion_rate'] as num?)?.toDouble() ?? 0.0,
      createdAt: json['created_at'] != null ? DateTime.tryParse(json['created_at']) : null,
      items: json['daily_plan_items'] != null 
          ? (json['daily_plan_items'] as List).map((i) => DailyPlanItem.fromJson(i)).toList()
          : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'user_id': userId,
      'plan_date': planDate.toIso8601String().split('T').first,
      'generated_at': generatedAt?.toIso8601String(),
      'ai_prompt_used': aiPromptUsed,
      'ai_response_raw': aiResponseRaw,
      'status': status,
      'total_estimated_minutes': totalEstimatedMinutes,
      'actual_minutes': actualMinutes,
      'completion_rate': completionRate,
      'created_at': createdAt?.toIso8601String(),
    };
  }

  DailyPlan copyWith({
    String? id,
    String? userId,
    DateTime? planDate,
    DateTime? generatedAt,
    String? aiPromptUsed,
    Map<String, dynamic>? aiResponseRaw,
    String? status,
    int? totalEstimatedMinutes,
    int? actualMinutes,
    double? completionRate,
    DateTime? createdAt,
    List<DailyPlanItem>? items,
  }) {
    return DailyPlan(
      id: id ?? this.id,
      userId: userId ?? this.userId,
      planDate: planDate ?? this.planDate,
      generatedAt: generatedAt ?? this.generatedAt,
      aiPromptUsed: aiPromptUsed ?? this.aiPromptUsed,
      aiResponseRaw: aiResponseRaw ?? this.aiResponseRaw,
      status: status ?? this.status,
      totalEstimatedMinutes: totalEstimatedMinutes ?? this.totalEstimatedMinutes,
      actualMinutes: actualMinutes ?? this.actualMinutes,
      completionRate: completionRate ?? this.completionRate,
      createdAt: createdAt ?? this.createdAt,
      items: items ?? this.items,
    );
  }
}
