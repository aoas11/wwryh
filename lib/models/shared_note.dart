class SharedNote {
  final String id;
  final String title;
  final String content;
  final String createdBy;
  final String? sheetId;
  final bool isPinned;
  final bool isArchived;
  final DateTime createdAt;
  final DateTime updatedAt;

  SharedNote({
    required this.id,
    required this.title,
    required this.content,
    required this.createdBy,
    this.sheetId,
    required this.isPinned,
    required this.isArchived,
    required this.createdAt,
    required this.updatedAt,
  });

  factory SharedNote.fromJson(Map<String, dynamic> json) {
    return SharedNote(
      id: json['id'] as String,
      title: json['title'] as String,
      content: json['content'] as String,
      createdBy: json['created_by'] as String,
      sheetId: json['sheet_id'] as String?,
      isPinned: json['is_pinned'] as bool,
      isArchived: json['is_archived'] as bool,
      createdAt: DateTime.parse(json['created_at'] as String),
      updatedAt: DateTime.parse(json['updated_at'] as String),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'title': title,
      'content': content,
      'created_by': createdBy,
      'sheet_id': sheetId,
      'is_pinned': isPinned,
      'is_archived': isArchived,
      'created_at': createdAt.toIso8601String(),
      'updated_at': updatedAt.toIso8601String(),
    };
  }

  SharedNote copyWith({
    String? id,
    String? title,
    String? content,
    String? createdBy,
    String? sheetId,
    bool? isPinned,
    bool? isArchived,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return SharedNote(
      id: id ?? this.id,
      title: title ?? this.title,
      content: content ?? this.content,
      createdBy: createdBy ?? this.createdBy,
      sheetId: sheetId ?? this.sheetId,
      isPinned: isPinned ?? this.isPinned,
      isArchived: isArchived ?? this.isArchived,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }
}
