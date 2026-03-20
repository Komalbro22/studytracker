class Template {
  final String id;
  final String? createdBy;
  final String name;
  final String? examCategory;
  final String? description;
  final int subjectCount;
  final int topicCount;
  final bool isOfficial;
  final bool isPublic;
  final bool isFeatured;
  final int useCount;
  final double rating;
  final String status;
  final String? authorName;
  final DateTime? createdAt;
  final DateTime? updatedAt;

  const Template({
    required this.id,
    this.createdBy,
    this.authorName,
    required this.name,
    this.examCategory,
    this.description,
    this.subjectCount = 0,
    this.topicCount = 0,
    this.isOfficial = false,
    this.isPublic = true,
    this.isFeatured = false,
    this.useCount = 0,
    this.rating = 0.0,
    this.status = 'published',
    this.createdAt,
    this.updatedAt,
  });

  factory Template.fromJson(Map<String, dynamic> json) {
    return Template(
      id: json['id'] as String,
      createdBy: json['created_by'] as String?,
      authorName: json['author_name'] as String?,
      name: json['name'] as String,
      examCategory: json['exam_category'] as String?,
      description: json['description'] as String?,
      subjectCount: json['subject_count'] as int? ?? 0,
      topicCount: json['topic_count'] as int? ?? 0,
      isOfficial: json['is_official'] as bool? ?? false,
      isPublic: json['is_public'] as bool? ?? true,
      isFeatured: json['is_featured'] as bool? ?? false,
      useCount: json['use_count'] as int? ?? 0,
      rating: (json['rating'] as num?)?.toDouble() ?? 0.0,
      status: json['status'] as String? ?? 'published',
      createdAt: json['created_at'] != null ? DateTime.tryParse(json['created_at']) : null,
      updatedAt: json['updated_at'] != null ? DateTime.tryParse(json['updated_at']) : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'created_by': createdBy,
      'author_name': authorName,
      'name': name,
      'exam_category': examCategory,
      'description': description,
      'subject_count': subjectCount,
      'topic_count': topicCount,
      'is_official': isOfficial,
      'is_public': isPublic,
      'is_featured': isFeatured,
      'use_count': useCount,
      'rating': rating,
      'status': status,
      'created_at': createdAt?.toIso8601String(),
      'updated_at': updatedAt?.toIso8601String(),
    };
  }

  Template copyWith({
    String? id,
    String? createdBy,
    String? authorName,
    String? name,
    String? examCategory,
    String? description,
    int? subjectCount,
    int? topicCount,
    bool? isOfficial,
    bool? isPublic,
    bool? isFeatured,
    int? useCount,
    double? rating,
    String? status,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return Template(
      id: id ?? this.id,
      createdBy: createdBy ?? this.createdBy,
      authorName: authorName ?? this.authorName,
      name: name ?? this.name,
      examCategory: examCategory ?? this.examCategory,
      description: description ?? this.description,
      subjectCount: subjectCount ?? this.subjectCount,
      topicCount: topicCount ?? this.topicCount,
      isOfficial: isOfficial ?? this.isOfficial,
      isPublic: isPublic ?? this.isPublic,
      isFeatured: isFeatured ?? this.isFeatured,
      useCount: useCount ?? this.useCount,
      rating: rating ?? this.rating,
      status: status ?? this.status,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }
}
