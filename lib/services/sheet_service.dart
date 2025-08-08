import 'package:supabase_flutter/supabase_flutter.dart';
import '../services/supabase_service.dart';
import '../services/auth_service.dart';
import '../models/sheet.dart';
import '../models/sheet_column.dart';
import '../models/sheet_row.dart';

class SheetService {
  static SheetService? _instance;
  static SheetService get instance => _instance ??= SheetService._();

  SheetService._();

  SupabaseClient get _client => SupabaseService.instance.client;

  /// Get all sheets for current user
  Future<List<Sheet>> getUserSheets() async {
    try {
      final userId = AuthService.instance.userId;
      if (userId == null) throw Exception('No authenticated user');

      final response = await _client
          .from('sheets')
          .select()
          .or('owner_id.eq.$userId,sheet_collaborators!inner.user_id.eq.$userId')
          .eq('is_archived', false)
          .order('updated_at', ascending: false);

      return response.map<Sheet>((json) => Sheet.fromJson(json)).toList();
    } catch (error) {
      throw Exception('Failed to get sheets: $error');
    }
  }

  /// Get sheet by ID
  Future<Sheet> getSheet(String sheetId) async {
    try {
      final response =
          await _client.from('sheets').select().eq('id', sheetId).single();

      return Sheet.fromJson(response);
    } catch (error) {
      throw Exception('Failed to get sheet: $error');
    }
  }

  /// Create new sheet
  Future<Sheet> createSheet({
    required String name,
    String? description,
    String visibility = 'private',
  }) async {
    try {
      final userId = AuthService.instance.userId;
      if (userId == null) throw Exception('No authenticated user');

      final response = await _client
          .from('sheets')
          .insert({
            'name': name,
            'description': description,
            'owner_id': userId,
            'visibility': visibility,
            'settings': {},
          })
          .select()
          .single();

      return Sheet.fromJson(response);
    } catch (error) {
      throw Exception('Failed to create sheet: $error');
    }
  }

  /// Update sheet
  Future<Sheet> updateSheet(
    String sheetId, {
    String? name,
    String? description,
    String? visibility,
    Map<String, dynamic>? settings,
  }) async {
    try {
      Map<String, dynamic> updates = {
        'updated_at': DateTime.now().toIso8601String(),
      };

      if (name != null) updates['name'] = name;
      if (description != null) updates['description'] = description;
      if (visibility != null) updates['visibility'] = visibility;
      if (settings != null) updates['settings'] = settings;

      final response = await _client
          .from('sheets')
          .update(updates)
          .eq('id', sheetId)
          .select()
          .single();

      return Sheet.fromJson(response);
    } catch (error) {
      throw Exception('Failed to update sheet: $error');
    }
  }

  /// Delete sheet
  Future<void> deleteSheet(String sheetId) async {
    try {
      await _client.from('sheets').delete().eq('id', sheetId);
    } catch (error) {
      throw Exception('Failed to delete sheet: $error');
    }
  }

  /// Get sheet columns
  Future<List<SheetColumn>> getSheetColumns(String sheetId) async {
    try {
      final response = await _client
          .from('sheet_columns')
          .select()
          .eq('sheet_id', sheetId)
          .order('position', ascending: true);

      return response
          .map<SheetColumn>((json) => SheetColumn.fromJson(json))
          .toList();
    } catch (error) {
      throw Exception('Failed to get sheet columns: $error');
    }
  }

  /// Create sheet column
  Future<SheetColumn> createColumn({
    required String sheetId,
    required String name,
    required String columnType,
    required int position,
    int width = 150,
    bool isVisible = true,
    bool isRequired = false,
    Map<String, dynamic>? settings,
    String? formula,
  }) async {
    try {
      final response = await _client
          .from('sheet_columns')
          .insert({
            'sheet_id': sheetId,
            'name': name,
            'column_type': columnType,
            'position': position,
            'width': width,
            'is_visible': isVisible,
            'is_required': isRequired,
            'settings': settings ?? {},
            'formula': formula,
          })
          .select()
          .single();

      return SheetColumn.fromJson(response);
    } catch (error) {
      throw Exception('Failed to create column: $error');
    }
  }

  /// Update sheet column
  Future<SheetColumn> updateColumn(
    String columnId, {
    String? name,
    String? columnType,
    int? position,
    int? width,
    bool? isVisible,
    bool? isRequired,
    Map<String, dynamic>? settings,
    String? formula,
  }) async {
    try {
      Map<String, dynamic> updates = {
        'updated_at': DateTime.now().toIso8601String(),
      };

      if (name != null) updates['name'] = name;
      if (columnType != null) updates['column_type'] = columnType;
      if (position != null) updates['position'] = position;
      if (width != null) updates['width'] = width;
      if (isVisible != null) updates['is_visible'] = isVisible;
      if (isRequired != null) updates['is_required'] = isRequired;
      if (settings != null) updates['settings'] = settings;
      if (formula != null) updates['formula'] = formula;

      final response = await _client
          .from('sheet_columns')
          .update(updates)
          .eq('id', columnId)
          .select()
          .single();

      return SheetColumn.fromJson(response);
    } catch (error) {
      throw Exception('Failed to update column: $error');
    }
  }

  /// Delete sheet column
  Future<void> deleteColumn(String columnId) async {
    try {
      await _client.from('sheet_columns').delete().eq('id', columnId);
    } catch (error) {
      throw Exception('Failed to delete column: $error');
    }
  }

  /// Get sheet rows
  Future<List<SheetRow>> getSheetRows(String sheetId) async {
    try {
      final response = await _client
          .from('sheet_rows')
          .select()
          .eq('sheet_id', sheetId)
          .order('position', ascending: true);

      return response.map<SheetRow>((json) => SheetRow.fromJson(json)).toList();
    } catch (error) {
      throw Exception('Failed to get sheet rows: $error');
    }
  }

  /// Create sheet row
  Future<SheetRow> createRow({
    required String sheetId,
    required int position,
    required Map<String, dynamic> data,
    String? notes,
  }) async {
    try {
      final userId = AuthService.instance.userId;
      if (userId == null) throw Exception('No authenticated user');

      final response = await _client
          .from('sheet_rows')
          .insert({
            'sheet_id': sheetId,
            'position': position,
            'data': data,
            'notes': notes,
            'created_by': userId,
          })
          .select()
          .single();

      return SheetRow.fromJson(response);
    } catch (error) {
      throw Exception('Failed to create row: $error');
    }
  }

  /// Update sheet row
  Future<SheetRow> updateRow(
    String rowId, {
    int? position,
    Map<String, dynamic>? data,
    bool? isExpanded,
    String? notes,
  }) async {
    try {
      Map<String, dynamic> updates = {
        'updated_at': DateTime.now().toIso8601String(),
      };

      if (position != null) updates['position'] = position;
      if (data != null) updates['data'] = data;
      if (isExpanded != null) updates['is_expanded'] = isExpanded;
      if (notes != null) updates['notes'] = notes;

      final response = await _client
          .from('sheet_rows')
          .update(updates)
          .eq('id', rowId)
          .select()
          .single();

      return SheetRow.fromJson(response);
    } catch (error) {
      throw Exception('Failed to update row: $error');
    }
  }

  /// Delete sheet row
  Future<void> deleteRow(String rowId) async {
    try {
      await _client.from('sheet_rows').delete().eq('id', rowId);
    } catch (error) {
      throw Exception('Failed to delete row: $error');
    }
  }

  /// Duplicate sheet row
  Future<SheetRow> duplicateRow(String rowId) async {
    try {
      final userId = AuthService.instance.userId;
      if (userId == null) throw Exception('No authenticated user');

      // First get the original row
      final originalRow =
          await _client.from('sheet_rows').select().eq('id', rowId).single();

      // Get the next position
      final maxPositionResponse = await _client
          .from('sheet_rows')
          .select('position')
          .eq('sheet_id', originalRow['sheet_id'])
          .order('position', ascending: false)
          .limit(1);

      final nextPosition = maxPositionResponse.isNotEmpty
          ? (maxPositionResponse.first['position'] as int) + 1
          : 1;

      // Create duplicate row
      final response = await _client
          .from('sheet_rows')
          .insert({
            'sheet_id': originalRow['sheet_id'],
            'position': nextPosition,
            'data': originalRow['data'],
            'notes': originalRow['notes'],
            'created_by': userId,
          })
          .select()
          .single();

      return SheetRow.fromJson(response);
    } catch (error) {
      throw Exception('Failed to duplicate row: $error');
    }
  }

  /// Subscribe to sheet changes for real-time collaboration
  RealtimeChannel subscribeToSheetChanges(
    String sheetId, {
    required Function(PostgresChangePayload) onRowInsert,
    required Function(PostgresChangePayload) onRowUpdate,
    required Function(PostgresChangePayload) onRowDelete,
    required Function(PostgresChangePayload) onColumnUpdate,
  }) {
    return _client
        .channel('sheet-$sheetId')
        .onPostgresChanges(
          event: PostgresChangeEvent.insert,
          schema: 'public',
          table: 'sheet_rows',
          filter: PostgresChangeFilter(
            type: PostgresChangeFilterType.eq,
            column: 'sheet_id',
            value: sheetId,
          ),
          callback: onRowInsert,
        )
        .onPostgresChanges(
          event: PostgresChangeEvent.update,
          schema: 'public',
          table: 'sheet_rows',
          filter: PostgresChangeFilter(
            type: PostgresChangeFilterType.eq,
            column: 'sheet_id',
            value: sheetId,
          ),
          callback: onRowUpdate,
        )
        .onPostgresChanges(
          event: PostgresChangeEvent.delete,
          schema: 'public',
          table: 'sheet_rows',
          filter: PostgresChangeFilter(
            type: PostgresChangeFilterType.eq,
            column: 'sheet_id',
            value: sheetId,
          ),
          callback: onRowDelete,
        )
        .onPostgresChanges(
          event: PostgresChangeEvent.update,
          schema: 'public',
          table: 'sheet_columns',
          filter: PostgresChangeFilter(
            type: PostgresChangeFilterType.eq,
            column: 'sheet_id',
            value: sheetId,
          ),
          callback: onColumnUpdate,
        )
        .subscribe();
  }
}
