class SheetRow {
  final String id;
  final String sheetId;
  final int position;
  final Map<String, dynamic> data;
  final bool isExpanded;
  final String? notes;
  final DateTime createdAt;
  final DateTime updatedAt;
  final String? createdBy;

  SheetRow({
    required this.id,
    required this.sheetId,
    required this.position,
    required this.data,
    required this.isExpanded,
    this.notes,
    required this.createdAt,
    required this.updatedAt,
    this.createdBy,
  });

  factory SheetRow.fromJson(Map<String, dynamic> json) {
    return SheetRow(
      id: json['id'] as String,
      sheetId: json['sheet_id'] as String,
      position: json['position'] as int,
      data: Map<String, dynamic>.from(json['data'] as Map),
      isExpanded: json['is_expanded'] as bool,
      notes: json['notes'] as String?,
      createdAt: DateTime.parse(json['created_at'] as String),
      updatedAt: DateTime.parse(json['updated_at'] as String),
      createdBy: json['created_by'] as String?,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'sheet_id': sheetId,
      'position': position,
      'data': data,
      'is_expanded': isExpanded,
      'notes': notes,
      'created_at': createdAt.toIso8601String(),
      'updated_at': updatedAt.toIso8601String(),
      'created_by': createdBy,
    };
  }

  SheetRow copyWith({
    String? id,
    String? sheetId,
    int? position,
    Map<String, dynamic>? data,
    bool? isExpanded,
    String? notes,
    DateTime? createdAt,
    DateTime? updatedAt,
    String? createdBy,
  }) {
    return SheetRow(
      id: id ?? this.id,
      sheetId: sheetId ?? this.sheetId,
      position: position ?? this.position,
      data: data ?? this.data,
      isExpanded: isExpanded ?? this.isExpanded,
      notes: notes ?? this.notes,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      createdBy: createdBy ?? this.createdBy,
    );
  }
}
