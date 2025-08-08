import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:sizer/sizer.dart';

import '../../core/app_export.dart';
import './widgets/collaboration_indicator_widget.dart';
import './widgets/comment_system_widget.dart';
import './widgets/rich_text_toolbar_widget.dart';
import './widgets/share_bottom_sheet_widget.dart';

class NoteEditor extends StatefulWidget {
  const NoteEditor({Key? key}) : super(key: key);

  @override
  State<NoteEditor> createState() => _NoteEditorState();
}

class _NoteEditorState extends State<NoteEditor> with TickerProviderStateMixin {
  final TextEditingController _titleController = TextEditingController();
  final TextEditingController _contentController = TextEditingController();
  final FocusNode _titleFocusNode = FocusNode();
  final FocusNode _contentFocusNode = FocusNode();

  // Rich text formatting states
  bool _isBold = false;
  bool _isItalic = false;
  bool _isBulletList = false;
  bool _isNumberedList = false;
  Color _selectedTextColor = Colors.black;

  // Collaboration states
  bool _isTyping = false;
  String? _typingUser;
  DateTime? _lastSaved;
  bool _hasUnsavedChanges = false;

  // Comment system
  bool _showComments = false;

  // Animation controllers
  late AnimationController _saveIndicatorController;
  late Animation<double> _saveIndicatorAnimation;

  // Mock data
  final List<Map<String, dynamic>> _activeUsers = [
    {
      'id': 'user1',
      'name': 'Sarah Chen',
      'color': 0xFFFF69B4,
      'isTyping': false,
    },
    {
      'id': 'user2',
      'name': 'Mike Johnson',
      'color': 0xFF87CEEB,
      'isTyping': true,
    },
  ];

  final List<Map<String, dynamic>> _collaborators = [
    {
      'id': 'collab1',
      'name': 'Sarah Chen',
      'email': 'sarah.chen@example.com',
      'permission': 'Edit',
      'avatarColor': 0xFFFF69B4,
    },
    {
      'id': 'collab2',
      'name': 'Mike Johnson',
      'email': 'mike.johnson@example.com',
      'permission': 'View',
      'avatarColor': 0xFF87CEEB,
    },
  ];

  final List<Map<String, dynamic>> _comments = [
    {
      'id': 'comment1',
      'content':
          'This section needs more detail about the Hello Kitty theme implementation.',
      'userName': 'Sarah Chen',
      'userColor': 0xFFFF69B4,
      'timestamp': DateTime.now().subtract(Duration(hours: 2)),
      'parentId': null,
    },
    {
      'id': 'comment2',
      'content':
          'I agree! Maybe we should add some examples of the kawaii design elements.',
      'userName': 'Mike Johnson',
      'userColor': 0xFF87CEEB,
      'timestamp': DateTime.now().subtract(Duration(hours: 1)),
      'parentId': 'comment1',
    },
  ];

  @override
  void initState() {
    super.initState();
    _initializeControllers();
    _setupAnimations();
    _loadNoteContent();
    _simulateCollaboration();
  }

  void _initializeControllers() {
    _titleController.text = 'Hello Kitty Bookkeeper - Feature Specifications';
    _contentController.text =
        '''Welcome to the Hello Kitty Bookkeeper collaborative note editor! 

This adorable yet professional bookkeeping application combines the charm of Hello Kitty with powerful spreadsheet functionality. Here are the key features we're implementing:

🎀 **Real-time Collaboration**
Multiple users can edit simultaneously with live cursor tracking and typing indicators.

📊 **Excel-style Spreadsheets** 
Full-featured grid with formulas, multiple column types, and professional calculations.

💖 **Hello Kitty Theme**
Soft pink palette, rounded corners, and cute icons throughout the interface.

📱 **Mobile-first Design**
Optimized for smartphones and tablets with responsive layouts.

Feel free to add your thoughts and suggestions using the comment system!''';

    _contentController.addListener(_onContentChanged);
    _titleController.addListener(_onTitleChanged);
  }

  void _setupAnimations() {
    _saveIndicatorController = AnimationController(
      duration: Duration(milliseconds: 500),
      vsync: this,
    );
    _saveIndicatorAnimation = Tween<double>(
      begin: 0.0,
      end: 1.0,
    ).animate(CurvedAnimation(
      parent: _saveIndicatorController,
      curve: Curves.easeInOut,
    ));
  }

  void _loadNoteContent() {
    // Simulate loading note content
    setState(() {
      _lastSaved = DateTime.now().subtract(Duration(minutes: 5));
    });
  }

  void _simulateCollaboration() {
    // Simulate real-time collaboration
    Future.delayed(Duration(seconds: 3), () {
      if (mounted) {
        setState(() {
          _isTyping = true;
          _typingUser = 'Mike Johnson';
        });

        Future.delayed(Duration(seconds: 5), () {
          if (mounted) {
            setState(() {
              _isTyping = false;
              _typingUser = null;
            });
          }
        });
      }
    });
  }

  @override
  void dispose() {
    _titleController.dispose();
    _contentController.dispose();
    _titleFocusNode.dispose();
    _contentFocusNode.dispose();
    _saveIndicatorController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.lightTheme.scaffoldBackgroundColor,
      body: SafeArea(
        child: Stack(
          children: [
            // Hello Kitty watermark background
            Positioned.fill(
              child: Opacity(
                opacity: 0.03,
                child: Center(
                  child: CustomIconWidget(
                    iconName: 'favorite',
                    color: AppTheme.primaryLight,
                    size: 200,
                  ),
                ),
              ),
            ),

            // Main content
            Column(
              children: [
                _buildHeader(),
                _buildCollaborationIndicator(),
                Expanded(
                  child: _buildEditor(),
                ),
                _buildRichTextToolbar(),
              ],
            ),

            // Comment system overlay
            if (_showComments)
              Positioned(
                right: 4.w,
                top: 15.h,
                child: CommentSystemWidget(
                  comments: _comments,
                  onAddComment: _addComment,
                  onDeleteComment: _deleteComment,
                  isVisible: _showComments,
                ),
              ),

            // Save indicator
            if (_hasUnsavedChanges)
              Positioned(
                top: 12.h,
                right: 4.w,
                child: AnimatedBuilder(
                  animation: _saveIndicatorAnimation,
                  builder: (context, child) {
                    return Opacity(
                      opacity: _saveIndicatorAnimation.value,
                      child: Container(
                        padding: EdgeInsets.symmetric(
                            horizontal: 3.w, vertical: 1.h),
                        decoration: BoxDecoration(
                          color: AppTheme.successLight,
                          borderRadius: BorderRadius.circular(20),
                          boxShadow: [
                            BoxShadow(
                              color: AppTheme.shadowLight,
                              blurRadius: 4,
                              offset: Offset(0, 2),
                            ),
                          ],
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            CustomIconWidget(
                              iconName: 'check_circle',
                              color: Colors.green.shade700,
                              size: 16,
                            ),
                            SizedBox(width: 1.w),
                            Text(
                              'Saved',
                              style: AppTheme.lightTheme.textTheme.labelSmall
                                  ?.copyWith(
                                color: Colors.green.shade700,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                ),
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildHeader() {
    return Container(
      padding: EdgeInsets.all(4.w),
      decoration: BoxDecoration(
        color: AppTheme.lightTheme.colorScheme.surface,
        boxShadow: [
          BoxShadow(
            color: AppTheme.shadowLight,
            blurRadius: 4,
            offset: Offset(0, 2),
          ),
        ],
      ),
      child: Row(
        children: [
          // Back button
          IconButton(
            onPressed: () => Navigator.pop(context),
            icon: CustomIconWidget(
              iconName: 'arrow_back',
              color: AppTheme.lightTheme.colorScheme.onSurface,
              size: 24,
            ),
          ),

          // Title editor
          Expanded(
            child: TextField(
              controller: _titleController,
              focusNode: _titleFocusNode,
              style: AppTheme.lightTheme.textTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.w600,
              ),
              decoration: InputDecoration(
                hintText: 'Note title...',
                border: InputBorder.none,
                contentPadding: EdgeInsets.symmetric(horizontal: 2.w),
              ),
              maxLines: 1,
              textInputAction: TextInputAction.done,
            ),
          ),

          // Action buttons
          Row(
            children: [
              // Comments toggle
              IconButton(
                onPressed: () {
                  setState(() {
                    _showComments = !_showComments;
                  });
                },
                icon: Stack(
                  children: [
                    CustomIconWidget(
                      iconName: 'comment',
                      color: _showComments
                          ? AppTheme.primaryLight
                          : AppTheme.lightTheme.colorScheme.onSurface,
                      size: 24,
                    ),
                    if (_comments.isNotEmpty)
                      Positioned(
                        right: 0,
                        top: 0,
                        child: Container(
                          padding: EdgeInsets.all(1),
                          decoration: BoxDecoration(
                            color: AppTheme.primaryLight,
                            borderRadius: BorderRadius.circular(8),
                          ),
                          constraints: BoxConstraints(
                            minWidth: 16,
                            minHeight: 16,
                          ),
                          child: Text(
                            '${_comments.length}',
                            style: AppTheme.lightTheme.textTheme.labelSmall
                                ?.copyWith(
                              color: Colors.white,
                              fontSize: 8.sp,
                            ),
                            textAlign: TextAlign.center,
                          ),
                        ),
                      ),
                  ],
                ),
              ),

              // Share button
              IconButton(
                onPressed: _showShareBottomSheet,
                icon: CustomIconWidget(
                  iconName: 'share',
                  color: AppTheme.lightTheme.colorScheme.onSurface,
                  size: 24,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildCollaborationIndicator() {
    return CollaborationIndicatorWidget(
      activeUsers: _activeUsers,
      isTyping: _isTyping,
      typingUser: _typingUser,
    );
  }

  Widget _buildEditor() {
    return Container(
      padding: EdgeInsets.all(4.w),
      child: TextField(
        controller: _contentController,
        focusNode: _contentFocusNode,
        style: AppTheme.lightTheme.textTheme.bodyLarge?.copyWith(
          color: _selectedTextColor,
          fontWeight: _isBold ? FontWeight.bold : FontWeight.normal,
          fontStyle: _isItalic ? FontStyle.italic : FontStyle.normal,
        ),
        decoration: InputDecoration(
          hintText: 'Start writing your note...',
          border: InputBorder.none,
          contentPadding: EdgeInsets.zero,
        ),
        maxLines: null,
        expands: true,
        textAlignVertical: TextAlignVertical.top,
        keyboardType: TextInputType.multiline,
        textInputAction: TextInputAction.newline,
      ),
    );
  }

  Widget _buildRichTextToolbar() {
    return RichTextToolbarWidget(
      isBold: _isBold,
      isItalic: _isItalic,
      isBulletList: _isBulletList,
      isNumberedList: _isNumberedList,
      selectedColor: _selectedTextColor,
      onBoldPressed: () {
        setState(() {
          _isBold = !_isBold;
        });
        _applyFormatting();
      },
      onItalicPressed: () {
        setState(() {
          _isItalic = !_isItalic;
        });
        _applyFormatting();
      },
      onBulletListPressed: () {
        setState(() {
          _isBulletList = !_isBulletList;
          if (_isBulletList) _isNumberedList = false;
        });
        _applyListFormatting();
      },
      onNumberedListPressed: () {
        setState(() {
          _isNumberedList = !_isNumberedList;
          if (_isNumberedList) _isBulletList = false;
        });
        _applyListFormatting();
      },
      onColorSelected: (color) {
        setState(() {
          _selectedTextColor = color;
        });
        _applyFormatting();
      },
      onUndoPressed: _undo,
      onRedoPressed: _redo,
    );
  }

  void _onContentChanged() {
    if (!_hasUnsavedChanges) {
      setState(() {
        _hasUnsavedChanges = true;
      });
    }

    // Auto-save after 2 seconds of inactivity
    Future.delayed(Duration(seconds: 2), () {
      if (mounted && _hasUnsavedChanges) {
        _autoSave();
      }
    });
  }

  void _onTitleChanged() {
    _onContentChanged();
  }

  void _autoSave() {
    setState(() {
      _hasUnsavedChanges = false;
      _lastSaved = DateTime.now();
    });

    _saveIndicatorController.forward().then((_) {
      Future.delayed(Duration(seconds: 2), () {
        if (mounted) {
          _saveIndicatorController.reverse();
        }
      });
    });

    // Simulate saving to backend
    HapticFeedback.lightImpact();
  }

  void _applyFormatting() {
    // In a real implementation, this would apply rich text formatting
    // For now, we just trigger a rebuild to show the formatting state
    HapticFeedback.selectionClick();
  }

  void _applyListFormatting() {
    final text = _contentController.text;
    final selection = _contentController.selection;

    if (selection.isValid) {
      final lines = text.split('\n');
      final currentLineIndex =
          text.substring(0, selection.start).split('\n').length - 1;

      if (currentLineIndex < lines.length) {
        String currentLine = lines[currentLineIndex];
        String newLine = currentLine;

        if (_isBulletList) {
          if (!currentLine.trimLeft().startsWith('• ')) {
            newLine = '• ${currentLine.trimLeft()}';
          }
        } else if (_isNumberedList) {
          if (!RegExp(r'^\d+\. ').hasMatch(currentLine.trimLeft())) {
            newLine = '1. ${currentLine.trimLeft()}';
          }
        } else {
          // Remove list formatting
          newLine =
              currentLine.replaceFirst(RegExp(r'^(\s*)(•|\d+\.)\s'), r'$1');
        }

        lines[currentLineIndex] = newLine;
        _contentController.text = lines.join('\n');
        _contentController.selection = TextSelection.collapsed(
          offset: selection.start + (newLine.length - currentLine.length),
        );
      }
    }

    HapticFeedback.selectionClick();
  }

  void _undo() {
    // In a real implementation, this would implement undo functionality
    HapticFeedback.selectionClick();
  }

  void _redo() {
    // In a real implementation, this would implement redo functionality
    HapticFeedback.selectionClick();
  }

  void _showShareBottomSheet() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => ShareBottomSheetWidget(
        noteTitle: _titleController.text.isEmpty
            ? 'Untitled Note'
            : _titleController.text,
        collaborators: _collaborators,
        onAddCollaborator: _addCollaborator,
        onRemoveCollaborator: _removeCollaborator,
        onUpdatePermission: _updateCollaboratorPermission,
      ),
    );
  }

  void _addCollaborator(String email, String permission) {
    setState(() {
      _collaborators.add({
        'id': 'collab_${DateTime.now().millisecondsSinceEpoch}',
        'name': email
            .split('@')[0]
            .replaceAll('.', ' ')
            .split(' ')
            .map((word) =>
                word.isEmpty ? '' : word[0].toUpperCase() + word.substring(1))
            .join(' '),
        'email': email,
        'permission': permission,
        'avatarColor': [
          0xFFFF69B4,
          0xFF87CEEB,
          0xFF98FB98,
          0xFFDDA0DD
        ][_collaborators.length % 4],
      });
    });

    HapticFeedback.lightImpact();
  }

  void _removeCollaborator(String userId) {
    setState(() {
      _collaborators.removeWhere((collab) => collab['id'] == userId);
    });

    HapticFeedback.lightImpact();
  }

  void _updateCollaboratorPermission(String userId, String permission) {
    setState(() {
      final index =
          _collaborators.indexWhere((collab) => collab['id'] == userId);
      if (index != -1) {
        _collaborators[index]['permission'] = permission;
      }
    });

    HapticFeedback.selectionClick();
  }

  void _addComment(String content, String? parentId) {
    setState(() {
      _comments.add({
        'id': 'comment_${DateTime.now().millisecondsSinceEpoch}',
        'content': content,
        'userName': 'You',
        'userColor': 0xFFFFB6C1,
        'timestamp': DateTime.now(),
        'parentId': parentId,
      });
    });

    HapticFeedback.lightImpact();
  }

  void _deleteComment(String commentId) {
    setState(() {
      _comments.removeWhere((comment) =>
          comment['id'] == commentId || comment['parentId'] == commentId);
    });

    HapticFeedback.lightImpact();
  }
}
