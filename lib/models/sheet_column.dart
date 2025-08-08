class SheetColumn {
  final String id;
  final String sheetId;
  final String name;
  final String columnType;
  final int position;
  final int width;
  final bool isVisible;
  final bool isRequired;
  final Map<String, dynamic> settings;
  final String? formula;
  final DateTime createdAt;
  final DateTime updatedAt;

  SheetColumn({
    required this.id,
    required this.sheetId,
    required this.name,
    required this.columnType,
    required this.position,
    required this.width,
    required this.isVisible,
    required this.isRequired,
    required this.settings,
    this.formula,
    required this.createdAt,
    required this.updatedAt,
  });

  factory SheetColumn.fromJson(Map<String, dynamic> json) {
    return SheetColumn(
      id: json['id'] as String,
      sheetId: json['sheet_id'] as String,
      name: json['name'] as String,
      columnType: json['column_type'] as String,
      position: json['position'] as int,
      width: json['width'] as int,
      isVisible: json['is_visible'] as bool,
      isRequired: json['is_required'] as bool,
      settings: Map<String, dynamic>.from(json['settings'] as Map),
      formula: json['formula'] as String?,
      createdAt: DateTime.parse(json['created_at'] as String),
      updatedAt: DateTime.parse(json['updated_at'] as String),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'sheet_id': sheetId,
      'name': name,
      'column_type': columnType,
      'position': position,
      'width': width,
      'is_visible': isVisible,
      'is_required': isRequired,
      'settings': settings,
      'formula': formula,
      'created_at': createdAt.toIso8601String(),
      'updated_at': updatedAt.toIso8601String(),
    };
  }

  SheetColumn copyWith({
    String? id,
    String? sheetId,
    String? name,
    String? columnType,
    int? position,
    int? width,
    bool? isVisible,
    bool? isRequired,
    Map<String, dynamic>? settings,
    String? formula,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return SheetColumn(
      id: id ?? this.id,
      sheetId: sheetId ?? this.sheetId,
      name: name ?? this.name,
      columnType: columnType ?? this.columnType,
      position: position ?? this.position,
      width: width ?? this.width,
      isVisible: isVisible ?? this.isVisible,
      isRequired: isRequired ?? this.isRequired,
      settings: settings ?? this.settings,
      formula: formula ?? this.formula,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }
}
