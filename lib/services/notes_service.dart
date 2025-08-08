import 'package:supabase_flutter/supabase_flutter.dart';
import '../services/supabase_service.dart';
import '../services/auth_service.dart';
import '../models/shared_note.dart';

class NotesService {
  static NotesService? _instance;
  static NotesService get instance => _instance ??= NotesService._();

  NotesService._();

  SupabaseClient get _client => SupabaseService.instance.client;

  /// Get all shared notes for current user
  Future<List<SharedNote>> getUserNotes() async {
    try {
      final userId = AuthService.instance.userId;
      if (userId == null) throw Exception('No authenticated user');

      final response = await _client
          .from('shared_notes')
          .select()
          .or('created_by.eq.$userId,note_collaborators.user_id.eq.$userId')
          .eq('is_archived', false)
          .order('is_pinned', ascending: false)
          .order('updated_at', ascending: false);

      return response
          .map<SharedNote>((json) => SharedNote.fromJson(json))
          .toList();
    } catch (error) {
      throw Exception('Failed to get notes: $error');
    }
  }

  /// Get notes for specific sheet
  Future<List<SharedNote>> getSheetNotes(String sheetId) async {
    try {
      final userId = AuthService.instance.userId;
      if (userId == null) throw Exception('No authenticated user');

      final response = await _client
          .from('shared_notes')
          .select()
          .eq('sheet_id', sheetId)
          .or('created_by.eq.$userId,note_collaborators.user_id.eq.$userId')
          .eq('is_archived', false)
          .order('is_pinned', ascending: false)
          .order('updated_at', ascending: false);

      return response
          .map<SharedNote>((json) => SharedNote.fromJson(json))
          .toList();
    } catch (error) {
      throw Exception('Failed to get sheet notes: $error');
    }
  }

  /// Create new shared note
  Future<SharedNote> createNote({
    required String title,
    required String content,
    String? sheetId,
    List<String>? collaboratorIds,
  }) async {
    try {
      final userId = AuthService.instance.userId;
      if (userId == null) throw Exception('No authenticated user');

      final response = await _client
          .from('shared_notes')
          .insert({
            'title': title,
            'content': content,
            'created_by': userId,
            'sheet_id': sheetId,
          })
          .select()
          .single();

      final note = SharedNote.fromJson(response);

      // Add collaborators if provided
      if (collaboratorIds != null && collaboratorIds.isNotEmpty) {
        await addNoteCollaborators(note.id, collaboratorIds);
      }

      return note;
    } catch (error) {
      throw Exception('Failed to create note: $error');
    }
  }

  /// Update shared note
  Future<SharedNote> updateNote(
    String noteId, {
    String? title,
    String? content,
    bool? isPinned,
    bool? isArchived,
  }) async {
    try {
      Map<String, dynamic> updates = {
        'updated_at': DateTime.now().toIso8601String(),
      };

      if (title != null) updates['title'] = title;
      if (content != null) updates['content'] = content;
      if (isPinned != null) updates['is_pinned'] = isPinned;
      if (isArchived != null) updates['is_archived'] = isArchived;

      final response = await _client
          .from('shared_notes')
          .update(updates)
          .eq('id', noteId)
          .select()
          .single();

      return SharedNote.fromJson(response);
    } catch (error) {
      throw Exception('Failed to update note: $error');
    }
  }

  /// Delete shared note
  Future<void> deleteNote(String noteId) async {
    try {
      await _client.from('shared_notes').delete().eq('id', noteId);
    } catch (error) {
      throw Exception('Failed to delete note: $error');
    }
  }

  /// Add collaborators to note
  Future<void> addNoteCollaborators(String noteId, List<String> userIds,
      {bool canEdit = false}) async {
    try {
      final collaborators = userIds
          .map((userId) => {
                'note_id': noteId,
                'user_id': userId,
                'can_edit': canEdit,
              })
          .toList();

      await _client.from('note_collaborators').insert(collaborators);
    } catch (error) {
      throw Exception('Failed to add note collaborators: $error');
    }
  }

  /// Remove collaborator from note
  Future<void> removeNoteCollaborator(String noteId, String userId) async {
    try {
      await _client
          .from('note_collaborators')
          .delete()
          .eq('note_id', noteId)
          .eq('user_id', userId);
    } catch (error) {
      throw Exception('Failed to remove note collaborator: $error');
    }
  }

  /// Get note collaborators
  Future<List<Map<String, dynamic>>> getNoteCollaborators(String noteId) async {
    try {
      final response = await _client
          .from('note_collaborators')
          .select('*, user_profiles(*)')
          .eq('note_id', noteId);

      return response.cast<Map<String, dynamic>>();
    } catch (error) {
      throw Exception('Failed to get note collaborators: $error');
    }
  }

  /// Search notes
  Future<List<SharedNote>> searchNotes(String query) async {
    try {
      final userId = AuthService.instance.userId;
      if (userId == null) throw Exception('No authenticated user');

      final response = await _client
          .from('shared_notes')
          .select()
          .or('created_by.eq.$userId,note_collaborators.user_id.eq.$userId')
          .or('title.ilike.%$query%,content.ilike.%$query%')
          .eq('is_archived', false)
          .order('updated_at', ascending: false);

      return response
          .map<SharedNote>((json) => SharedNote.fromJson(json))
          .toList();
    } catch (error) {
      throw Exception('Failed to search notes: $error');
    }
  }

  /// Subscribe to note changes for real-time collaboration
  RealtimeChannel subscribeToNoteChanges(
    String noteId, {
    required Function(PostgresChangePayload) onNoteUpdate,
  }) {
    return _client
        .channel('note-$noteId')
        .onPostgresChanges(
          event: PostgresChangeEvent.update,
          schema: 'public',
          table: 'shared_notes',
          filter: PostgresChangeFilter(
            type: PostgresChangeFilterType.eq,
            column: 'id',
            value: noteId,
          ),
          callback: onNoteUpdate,
        )
        .subscribe();
  }
}