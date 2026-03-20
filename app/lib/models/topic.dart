import 'chapter.dart';
import 'subject.dart';
import 'exam.dart';

class Topic {
  final String id;
  final String chapterId;
  final String subjectId;
  final String examId;
  final String userId;
  final String name;
  final double weightage;
  final int priority;
  final String status;
  final int timesStudied;
  final int timesRevised;
  final int targetRevisions;
  final DateTime? lastStudiedAt;
  final DateTime? lastRevisedAt;
  final DateTime? nextRevisionDue;
  final int estimatedMinutes;
  final bool isAtRisk;
  final int displayOrder;
  final DateTime? createdAt;
  final DateTime? updatedAt;
  
  // Relation objects
  final Chapter? chapter;
  final Subject? subject;
  final Exam? exam;

  const Topic({
    required this.id,
    required this.chapterId,
    required this.subjectId,
    required this.examId,
    required this.userId,
    required this.name,
    this.weightage = 0.0,
    this.priority = 2,
    this.status = 'not_started',
    this.timesStudied = 0,
    this.timesRevised = 0,
    this.targetRevisions = 2,
    this.lastStudiedAt,
    this.lastRevisedAt,
    this.nextRevisionDue,
    this.estimatedMinutes = 45,
    this.isAtRisk = false,
    this.displayOrder = 0,
    this.createdAt,
    this.updatedAt,
    this.chapter,
    this.subject,
    this.exam,
  });

  factory Topic.fromJson(Map<String, dynamic> json) {
    return Topic(
      id: json['id'] as String,
      chapterId: json['chapter_id'] as String,
      subjectId: json['subject_id'] as String,
      examId: json['exam_id'] as String,
      userId: json['user_id'] as String,
      name: json['name'] as String,
      weightage: (json['weightage'] as num?)?.toDouble() ?? 0.0,
      priority: json['priority'] as int? ?? 2,
      status: json['status'] as String? ?? 'not_started',
      timesStudied: json['times_studied'] as int? ?? 0,
      timesRevised: json['times_revised'] as int? ?? 0,
      targetRevisions: json['target_revisions'] as int? ?? 2,
      lastStudiedAt: json['last_studied_at'] != null ? DateTime.tryParse(json['last_studied_at']) : null,
      lastRevisedAt: json['last_revised_at'] != null ? DateTime.tryParse(json['last_revised_at']) : null,
      nextRevisionDue: json['next_revision_due'] != null ? DateTime.tryParse(json['next_revision_due']) : null,
      estimatedMinutes: json['estimated_minutes'] as int? ?? 45,
      isAtRisk: json['is_at_risk'] as bool? ?? false,
      displayOrder: json['display_order'] as int? ?? 0,
      createdAt: json['created_at'] != null ? DateTime.tryParse(json['created_at']) : null,
      updatedAt: json['updated_at'] != null ? DateTime.tryParse(json['updated_at']) : null,
      chapter: json['chapters'] != null ? Chapter.fromJson(json['chapters']) : null,
      subject: json['subjects'] != null ? Subject.fromJson(json['subjects']) : null,
      exam: json['exams'] != null ? Exam.fromJson(json['exams']) : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'chapter_id': chapterId,
      'subject_id': subjectId,
      'exam_id': examId,
      'user_id': userId,
      'name': name,
      'weightage': weightage,
      'priority': priority,
      'status': status,
      'times_studied': timesStudied,
      'times_revised': timesRevised,
      'target_revisions': targetRevisions,
      'last_studied_at': lastStudiedAt?.toIso8601String(),
      'last_revised_at': lastRevisedAt?.toIso8601String(),
      'next_revision_due': nextRevisionDue?.toIso8601String().split('T').first,
      'estimated_minutes': estimatedMinutes,
      'is_at_risk': isAtRisk,
      'display_order': displayOrder,
      'created_at': createdAt?.toIso8601String(),
      'updated_at': updatedAt?.toIso8601String(),
    };
  }

  Topic copyWith({
    String? id,
    String? chapterId,
    String? subjectId,
    String? examId,
    String? userId,
    String? name,
    double? weightage,
    int? priority,
    String? status,
    int? timesStudied,
    int? timesRevised,
    int? targetRevisions,
    DateTime? lastStudiedAt,
    DateTime? lastRevisedAt,
    DateTime? nextRevisionDue,
    int? estimatedMinutes,
    bool? isAtRisk,
    int? displayOrder,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return Topic(
      id: id ?? this.id,
      chapterId: chapterId ?? this.chapterId,
      subjectId: subjectId ?? this.subjectId,
      examId: examId ?? this.examId,
      userId: userId ?? this.userId,
      name: name ?? this.name,
      weightage: weightage ?? this.weightage,
      priority: priority ?? this.priority,
      status: status ?? this.status,
      timesStudied: timesStudied ?? this.timesStudied,
      timesRevised: timesRevised ?? this.timesRevised,
      targetRevisions: targetRevisions ?? this.targetRevisions,
      lastStudiedAt: lastStudiedAt ?? this.lastStudiedAt,
      lastRevisedAt: lastRevisedAt ?? this.lastRevisedAt,
      nextRevisionDue: nextRevisionDue ?? this.nextRevisionDue,
      estimatedMinutes: estimatedMinutes ?? this.estimatedMinutes,
      isAtRisk: isAtRisk ?? this.isAtRisk,
      displayOrder: displayOrder ?? this.displayOrder,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }
}
