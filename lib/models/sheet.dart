class Sheet {
  final String id;
  final String name;
  final String? description;
  final String ownerId;
  final String visibility;
  final bool isArchived;
  final Map<String, dynamic> settings;
  final DateTime createdAt;
  final DateTime updatedAt;

  Sheet({
    required this.id,
    required this.name,
    this.description,
    required this.ownerId,
    required this.visibility,
    required this.isArchived,
    required this.settings,
    required this.createdAt,
    required this.updatedAt,
  });

  factory Sheet.fromJson(Map<String, dynamic> json) {
    return Sheet(
      id: json['id'] as String,
      name: json['name'] as String,
      description: json['description'] as String?,
      ownerId: json['owner_id'] as String,
      visibility: json['visibility'] as String,
      isArchived: json['is_archived'] as bool,
      settings: Map<String, dynamic>.from(json['settings'] as Map),
      createdAt: DateTime.parse(json['created_at'] as String),
      updatedAt: DateTime.parse(json['updated_at'] as String),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'description': description,
      'owner_id': ownerId,
      'visibility': visibility,
      'is_archived': isArchived,
      'settings': settings,
      'created_at': createdAt.toIso8601String(),
      'updated_at': updatedAt.toIso8601String(),
    };
  }

  Map<String, dynamic> toMap() {
    return toJson();
  }

  Sheet copyWith({
    String? id,
    String? name,
    String? description,
    String? ownerId,
    String? visibility,
    bool? isArchived,
    Map<String, dynamic>? settings,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return Sheet(
      id: id ?? this.id,
      name: name ?? this.name,
      description: description ?? this.description,
      ownerId: ownerId ?? this.ownerId,
      visibility: visibility ?? this.visibility,
      isArchived: isArchived ?? this.isArchived,
      settings: settings ?? this.settings,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }
}
