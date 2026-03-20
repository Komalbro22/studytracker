class StudySession {
  final String id;
  final String userId;
  final String? topicId;
  final String? examId;
  final DateTime? startedAt;
  final DateTime? endedAt;
  final int? durationMinutes;
  final String sessionType;
  final String? notes;
  final int pomodoroCount;
  final DateTime? createdAt;

  const StudySession({
    required this.id,
    required this.userId,
    this.topicId,
    this.examId,
    this.startedAt,
    this.endedAt,
    this.durationMinutes,
    this.sessionType = 'study',
    this.notes,
    this.pomodoroCount = 0,
    this.createdAt,
  });

  factory StudySession.fromJson(Map<String, dynamic> json) {
    return StudySession(
      id: json['id'] as String,
      userId: json['user_id'] as String,
      topicId: json['topic_id'] as String?,
      examId: json['exam_id'] as String?,
      startedAt: json['started_at'] != null ? DateTime.tryParse(json['started_at']) : null,
      endedAt: json['ended_at'] != null ? DateTime.tryParse(json['ended_at']) : null,
      durationMinutes: json['duration_minutes'] as int?,
      sessionType: json['session_type'] as String? ?? 'study',
      notes: json['notes'] as String?,
      pomodoroCount: json['pomodoro_count'] as int? ?? 0,
      createdAt: json['created_at'] != null ? DateTime.tryParse(json['created_at']) : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'user_id': userId,
      'topic_id': topicId,
      'exam_id': examId,
      'started_at': startedAt?.toIso8601String(),
      'ended_at': endedAt?.toIso8601String(),
      'duration_minutes': durationMinutes,
      'session_type': sessionType,
      'notes': notes,
      'pomodoro_count': pomodoroCount,
      'created_at': createdAt?.toIso8601String(),
    };
  }

  StudySession copyWith({
    String? id,
    String? userId,
    String? topicId,
    String? examId,
    DateTime? startedAt,
    DateTime? endedAt,
    int? durationMinutes,
    String? sessionType,
    String? notes,
    int? pomodoroCount,
    DateTime? createdAt,
  }) {
    return StudySession(
      id: id ?? this.id,
      userId: userId ?? this.userId,
      topicId: topicId ?? this.topicId,
      examId: examId ?? this.examId,
      startedAt: startedAt ?? this.startedAt,
      endedAt: endedAt ?? this.endedAt,
      durationMinutes: durationMinutes ?? this.durationMinutes,
      sessionType: sessionType ?? this.sessionType,
      notes: notes ?? this.notes,
      pomodoroCount: pomodoroCount ?? this.pomodoroCount,
      createdAt: createdAt ?? this.createdAt,
    );
  }
}
