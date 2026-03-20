class Profile {
  final String id;
  final String? fullName;
  final String? avatarUrl;
  final bool isAdmin;
  final int dailyStudyGoalMinutes;
  final int currentStreak;
  final int longestStreak;
  final int totalStudyMinutes;
  final DateTime? lastStudiedDate;
  final String? pushToken;
  final String? timezone;
  final DateTime? createdAt;
  final DateTime? updatedAt;
  final String? status;
  final int experiencePoints;

  const Profile({
    required this.id,
    this.fullName,
    this.avatarUrl,
    this.isAdmin = false,
    this.dailyStudyGoalMinutes = 180,
    this.currentStreak = 0,
    this.longestStreak = 0,
    this.totalStudyMinutes = 0,
    this.lastStudiedDate,
    this.pushToken,
    this.timezone,
    this.createdAt,
    this.updatedAt,
    this.status = 'Active',
    this.experiencePoints = 0,
  });

  factory Profile.fromJson(Map<String, dynamic> json) {
    return Profile(
      id: json['id'] as String,
      fullName: json['full_name'] as String?,
      avatarUrl: json['avatar_url'] as String?,
      isAdmin: json['is_admin'] as bool? ?? false,
      dailyStudyGoalMinutes: json['daily_study_goal_minutes'] as int? ?? 180,
      currentStreak: json['current_streak'] as int? ?? 0,
      longestStreak: json['longest_streak'] as int? ?? 0,
      totalStudyMinutes: json['total_study_minutes'] as int? ?? 0,
      lastStudiedDate: json['last_studied_date'] != null ? DateTime.tryParse(json['last_studied_date']) : null,
      pushToken: json['push_token'] as String?,
      timezone: json['timezone'] as String?,
      createdAt: json['created_at'] != null ? DateTime.tryParse(json['created_at']) : null,
      updatedAt: json['updated_at'] != null ? DateTime.tryParse(json['updated_at']) : null,
      status: json['status'] as String? ?? 'Active',
      experiencePoints: json['experience_points'] as int? ?? 0,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'full_name': fullName,
      'avatar_url': avatarUrl,
      'is_admin': isAdmin,
      'daily_study_goal_minutes': dailyStudyGoalMinutes,
      'current_streak': currentStreak,
      'longest_streak': longestStreak,
      'total_study_minutes': totalStudyMinutes,
      'last_studied_date': lastStudiedDate?.toIso8601String(),
      'push_token': pushToken,
      'timezone': timezone,
      'created_at': createdAt?.toIso8601String(),
      'updated_at': updatedAt?.toIso8601String(),
    };
  }

  Profile copyWith({
    String? id,
    String? fullName,
    String? avatarUrl,
    bool? isAdmin,
    int? dailyStudyGoalMinutes,
    int? currentStreak,
    int? longestStreak,
    int? totalStudyMinutes,
    DateTime? lastStudiedDate,
    String? pushToken,
    String? timezone,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return Profile(
      id: id ?? this.id,
      fullName: fullName ?? this.fullName,
      avatarUrl: avatarUrl ?? this.avatarUrl,
      isAdmin: isAdmin ?? this.isAdmin,
      dailyStudyGoalMinutes: dailyStudyGoalMinutes ?? this.dailyStudyGoalMinutes,
      currentStreak: currentStreak ?? this.currentStreak,
      longestStreak: longestStreak ?? this.longestStreak,
      totalStudyMinutes: totalStudyMinutes ?? this.totalStudyMinutes,
      lastStudiedDate: lastStudiedDate ?? this.lastStudiedDate,
      pushToken: pushToken ?? this.pushToken,
      timezone: timezone ?? this.timezone,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }
}
