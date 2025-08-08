import 'package:flutter/material.dart';
import 'package:sizer/sizer.dart';

import '../../models/shared_note.dart';
import '../../services/auth_service.dart';
import '../../services/notes_service.dart';
import './widgets/activity_feed_widget.dart';
import './widgets/empty_state_widget.dart';
import './widgets/filter_chips_widget.dart';
import './widgets/note_card_widget.dart';
import './widgets/search_bar_widget.dart';

class SharedNotes extends StatefulWidget {
  const SharedNotes({Key? key}) : super(key: key);

  @override
  State<SharedNotes> createState() => _SharedNotesState();
}

class _SharedNotesState extends State<SharedNotes>
    with TickerProviderStateMixin {
  List<SharedNote> _allNotes = [];
  List<SharedNote> _filteredNotes = [];
  bool _isLoading = true;
  String? _error;
  String _searchQuery = '';
  String _selectedFilter =
      'All Shared Notes'; // 'All Shared Notes', 'Notes Shared With Me', 'My Notes'
  late TabController _tabController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);
    _loadNotes();
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  Future<void> _loadNotes() async {
    try {
      setState(() {
        _isLoading = true;
        _error = null;
      });

      final notes = await NotesService.instance.getUserNotes();

      setState(() {
        _allNotes = notes;
        _filteredNotes = notes;
        _isLoading = false;
      });

      _applyFilter();
    } catch (error) {
      setState(() {
        _error = error.toString();
        _isLoading = false;
      });
    }
  }

  void _onSearchChanged(String query) {
    setState(() {
      _searchQuery = query;
    });
    _applyFilter();
  }

  void _onFilterChanged(String filter) {
    setState(() {
      _selectedFilter = filter;
    });
    _applyFilter();
  }

  void _applyFilter() {
    List<SharedNote> filtered = _allNotes;

    // Apply search filter
    if (_searchQuery.isNotEmpty) {
      filtered = filtered.where((note) {
        return note.title.toLowerCase().contains(_searchQuery.toLowerCase()) ||
            note.content.toLowerCase().contains(_searchQuery.toLowerCase());
      }).toList();
    }

    // Apply category filter
    final currentUserId = AuthService.instance.userId;
    if (currentUserId != null) {
      switch (_selectedFilter) {
        case 'My Notes':
          filtered = filtered
              .where((note) => note.createdBy == currentUserId)
              .toList();
          break;
        case 'Notes Shared With Me':
          filtered = filtered
              .where((note) => note.createdBy != currentUserId)
              .toList();
          break;
        case 'All Shared Notes':
        default:
          // Show all notes
          break;
      }
    }

    setState(() {
      _filteredNotes = filtered;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
        appBar: AppBar(
            foregroundColor: Colors.white,
            title: Row(children: [
              Icon(Icons.note_alt, size: 24),
              SizedBox(width: 8),
              Text('Shared Notes'),
            ]),
            bottom: TabBar(
                controller: _tabController,
                indicatorColor: Colors.white,
                labelColor: Colors.white,
                unselectedLabelColor: Colors.white70,
                onTap: (index) {
                  final filters = [
                    'All Shared Notes',
                    'My Notes',
                    'Notes Shared With Me'
                  ];
                  _onFilterChanged(filters[index]);
                },
                tabs: [
                  Tab(text: 'All'),
                  Tab(text: 'Mine'),
                  Tab(text: 'Shared'),
                ])),
        body: Column(children: [
          // Search bar
          Padding(
              padding: EdgeInsets.all(4.w),
              child: SearchBarWidget(
                  searchQuery: _searchQuery,
                  onSearchChanged: _onSearchChanged)),

          // Filter chips
          FilterChipsWidget(
              selectedFilter: _selectedFilter,
              onFilterChanged: _onFilterChanged),

          // Main content
          Expanded(
              child: _isLoading
                  ? _buildLoadingView()
                  : _error != null
                      ? _buildErrorView()
                      : _filteredNotes.isEmpty
                          ? _buildEmptyState()
                          : _buildNotesList()),

          // Activity feed for recent note activities
          if (!_isLoading && _allNotes.isNotEmpty)
            Container(height: 12.h, child: ActivityFeedWidget(activities: [])),
        ]),
        floatingActionButton: FloatingActionButton.extended(
            onPressed: _createNewNote,
            foregroundColor: Colors.white,
            icon: Icon(Icons.add),
            label: Text('New Note')));
  }

  Widget _buildLoadingView() {
    return Center(
        child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
      Container(
          width: 80,
          height: 80,
          decoration: BoxDecoration(borderRadius: BorderRadius.circular(40)),
          child: Icon(Icons.note_alt, size: 40)),
      SizedBox(height: 16),
      Text('Loading your notes...'),
    ]));
  }

  Widget _buildErrorView() {
    return Center(
        child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
      Icon(Icons.error_outline, size: 64),
      SizedBox(height: 16),
      Text('Failed to load notes'),
      SizedBox(height: 8),
      Padding(
          padding: EdgeInsets.symmetric(horizontal: 8.w),
          child: Text(_error ?? 'Unknown error occurred',
              textAlign: TextAlign.center)),
      SizedBox(height: 24),
      ElevatedButton.icon(
          onPressed: _loadNotes,
          style: ElevatedButton.styleFrom(foregroundColor: Colors.white),
          icon: Icon(Icons.refresh),
          label: Text('Try Again')),
    ]));
  }

  Widget _buildEmptyState() {
    return EmptyStateWidget(onCreateNote: _createNewNote);
  }

  Widget _buildNotesList() {
    return RefreshIndicator(
        onRefresh: _loadNotes,
        child: ListView.builder(
            padding: EdgeInsets.symmetric(horizontal: 4.w),
            itemCount: _filteredNotes.length,
            itemBuilder: (context, index) {
              final note = _filteredNotes[index];
              return Padding(
                  padding: EdgeInsets.only(bottom: 2.h),
                  child: NoteCardWidget(
                      note: {
                        'id': note.id,
                        'title': note.title,
                        'content': note.content,
                        'isPinned': note.isPinned,
                        'isArchived': note.isArchived,
                        'createdAt': note.createdAt,
                        'updatedAt': note.updatedAt,
                        'createdBy': note.createdBy,
                        'sheetId': note.sheetId,
                      },
                      onTap: () => _openNote(note),
                      onPin: () => _toggleNotePin(note),
                      onArchive: () => _archiveNote(note),
                      onDelete: () => _deleteNote(note),
                      onShare: () => _shareNote(note)));
            }));
  }

  void _clearSearch() {
    setState(() {
      _searchQuery = '';
    });
    _applyFilter();
  }

  void _createNewNote() {
    Navigator.pushNamed(context, '/note-editor',
        arguments: {'noteId': null, 'sheetId': null}).then((_) => _loadNotes());
  }

  void _openNote(SharedNote note) {
    Navigator.pushNamed(context, '/note-editor',
            arguments: {'noteId': note.id, 'sheetId': note.sheetId})
        .then((_) => _loadNotes());
  }

  Future<void> _toggleNotePin(SharedNote note) async {
    try {
      await NotesService.instance.updateNote(note.id, isPinned: !note.isPinned);

      await _loadNotes();

      ScaffoldMessenger.of(context).showSnackBar(SnackBar(
          content: Text(note.isPinned ? 'Note unpinned' : 'Note pinned! 📌')));
    } catch (error) {
      ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Failed to update note: $error')));
    }
  }

  Future<void> _archiveNote(SharedNote note) async {
    try {
      await NotesService.instance.updateNote(note.id, isArchived: true);

      await _loadNotes();

      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text('Note archived')));
    } catch (error) {
      ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Failed to archive note: $error')));
    }
  }

  Future<void> _deleteNote(SharedNote note) async {
    final confirmed = await showDialog<bool>(
        context: context,
        builder: (context) => AlertDialog(
                title: Text('Delete Note'),
                content: Text(
                    'Are you sure you want to delete "${note.title}"? This action cannot be undone.'),
                actions: [
                  TextButton(
                      onPressed: () => Navigator.pop(context, false),
                      child: Text('Cancel')),
                  TextButton(
                      onPressed: () => Navigator.pop(context, true),
                      style: TextButton.styleFrom(),
                      child: Text('Delete')),
                ]));

    if (confirmed == true) {
      try {
        await NotesService.instance.deleteNote(note.id);
        await _loadNotes();

        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text('Note deleted')));
      } catch (error) {
        ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('Failed to delete note: $error')));
      }
    }
  }

  void _shareNote(SharedNote note) {
    // Show share dialog - simplified version
    showDialog(
        context: context,
        builder: (context) => AlertDialog(
                title: Text('Share Note'),
                content: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Share "${note.title}" with other users:'),
                      SizedBox(height: 16),
                      Text('Note sharing functionality coming soon! 💕'),
                    ]),
                actions: [
                  TextButton(
                      onPressed: () => Navigator.pop(context),
                      child: Text('OK')),
                ]));
  }
}
