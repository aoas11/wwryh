import 'package:flutter/material.dart';
import 'package:sizer/sizer.dart';

import '../../../core/app_export.dart';

class CommentSystemWidget extends StatefulWidget {
  final List<Map<String, dynamic>> comments;
  final Function(String content, String? parentId) onAddComment;
  final Function(String commentId) onDeleteComment;
  final bool isVisible;

  const CommentSystemWidget({
    Key? key,
    required this.comments,
    required this.onAddComment,
    required this.onDeleteComment,
    required this.isVisible,
  }) : super(key: key);

  @override
  State<CommentSystemWidget> createState() => _CommentSystemWidgetState();
}

class _CommentSystemWidgetState extends State<CommentSystemWidget> {
  final TextEditingController _commentController = TextEditingController();
  String? _replyingToId;

  @override
  void dispose() {
    _commentController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (!widget.isVisible) return SizedBox();

    return Container(
      width: 80.w,
      height: 70.h,
      decoration: BoxDecoration(
        color: AppTheme.lightTheme.colorScheme.surface,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: AppTheme.shadowLight,
            blurRadius: 8,
            offset: Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        children: [
          // Header
          Container(
            padding: EdgeInsets.all(4.w),
            decoration: BoxDecoration(
              color: AppTheme.primaryLight.withValues(alpha: 0.1),
              borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
            ),
            child: Row(
              children: [
                CustomIconWidget(
                  iconName: 'comment',
                  color: AppTheme.primaryLight,
                  size: 24,
                ),
                SizedBox(width: 3.w),
                Text(
                  'Comments (${widget.comments.length})',
                  style: AppTheme.lightTheme.textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w600,
                    color: AppTheme.primaryLight,
                  ),
                ),
              ],
            ),
          ),

          // Comments list
          Expanded(
            child: widget.comments.isEmpty
                ? Center(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        CustomIconWidget(
                          iconName: 'chat_bubble_outline',
                          color: AppTheme.lightTheme.colorScheme.onSurface
                              .withValues(alpha: 0.3),
                          size: 48,
                        ),
                        SizedBox(height: 2.h),
                        Text(
                          'No comments yet',
                          style: AppTheme.lightTheme.textTheme.bodyMedium
                              ?.copyWith(
                            color: AppTheme.lightTheme.colorScheme.onSurface
                                .withValues(alpha: 0.5),
                          ),
                        ),
                        Text(
                          'Start a conversation!',
                          style:
                              AppTheme.lightTheme.textTheme.bodySmall?.copyWith(
                            color: AppTheme.lightTheme.colorScheme.onSurface
                                .withValues(alpha: 0.5),
                          ),
                        ),
                      ],
                    ),
                  )
                : ListView.builder(
                    padding: EdgeInsets.all(4.w),
                    itemCount: widget.comments.length,
                    itemBuilder: (context, index) {
                      final comment = widget.comments[index];
                      return _buildCommentItem(comment);
                    },
                  ),
          ),

          // Add comment input
          Container(
            padding: EdgeInsets.all(4.w),
            decoration: BoxDecoration(
              color: AppTheme.lightTheme.colorScheme.surface,
              border: Border(
                top: BorderSide(color: AppTheme.borderLight),
              ),
            ),
            child: Column(
              children: [
                if (_replyingToId != null)
                  Container(
                    padding: EdgeInsets.all(2.w),
                    margin: EdgeInsets.only(bottom: 2.h),
                    decoration: BoxDecoration(
                      color: AppTheme.primaryLight.withValues(alpha: 0.1),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Row(
                      children: [
                        CustomIconWidget(
                          iconName: 'reply',
                          color: AppTheme.primaryLight,
                          size: 16,
                        ),
                        SizedBox(width: 2.w),
                        Expanded(
                          child: Text(
                            'Replying to comment...',
                            style: AppTheme.lightTheme.textTheme.bodySmall
                                ?.copyWith(
                              color: AppTheme.primaryLight,
                            ),
                          ),
                        ),
                        IconButton(
                          onPressed: () {
                            setState(() {
                              _replyingToId = null;
                            });
                          },
                          icon: CustomIconWidget(
                            iconName: 'close',
                            color: AppTheme.primaryLight,
                            size: 16,
                          ),
                        ),
                      ],
                    ),
                  ),
                Row(
                  children: [
                    Expanded(
                      child: TextField(
                        controller: _commentController,
                        decoration: InputDecoration(
                          hintText: _replyingToId != null
                              ? 'Write a reply...'
                              : 'Add a comment...',
                          prefixIcon: Padding(
                            padding: EdgeInsets.all(3.w),
                            child: CustomIconWidget(
                              iconName: 'chat_bubble_outline',
                              color: AppTheme.lightTheme.colorScheme.onSurface
                                  .withValues(alpha: 0.5),
                              size: 20,
                            ),
                          ),
                        ),
                        maxLines: null,
                        textInputAction: TextInputAction.send,
                        onSubmitted: (_) => _addComment(),
                      ),
                    ),
                    SizedBox(width: 2.w),
                    Container(
                      decoration: BoxDecoration(
                        color: AppTheme.primaryLight,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: IconButton(
                        onPressed: _addComment,
                        icon: CustomIconWidget(
                          iconName: 'send',
                          color: Colors.white,
                          size: 20,
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCommentItem(Map<String, dynamic> comment) {
    final bool isReply = comment['parentId'] != null;

    return Container(
      margin: EdgeInsets.only(
        bottom: 2.h,
        left: isReply ? 8.w : 0,
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Avatar
          CircleAvatar(
            radius: isReply ? 4.w : 5.w,
            backgroundColor: Color(comment['userColor'] as int),
            child: Text(
              (comment['userName'] as String).substring(0, 1).toUpperCase(),
              style: AppTheme.lightTheme.textTheme.labelSmall?.copyWith(
                color: Colors.white,
                fontWeight: FontWeight.w600,
                fontSize: isReply ? 10.sp : 12.sp,
              ),
            ),
          ),
          SizedBox(width: 3.w),

          // Comment bubble
          Expanded(
            child: Container(
              padding: EdgeInsets.all(3.w),
              decoration: BoxDecoration(
                color: isReply
                    ? AppTheme.lightTheme.colorScheme.surface
                        .withValues(alpha: 0.5)
                    : AppTheme.primaryLight.withValues(alpha: 0.1),
                borderRadius: BorderRadius.only(
                  topLeft: Radius.circular(4),
                  topRight: Radius.circular(16),
                  bottomLeft: Radius.circular(16),
                  bottomRight: Radius.circular(16),
                ),
                border: Border.all(
                  color: isReply
                      ? AppTheme.borderLight
                      : AppTheme.primaryLight.withValues(alpha: 0.3),
                ),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // User name and timestamp
                  Row(
                    children: [
                      Text(
                        comment['userName'] as String,
                        style:
                            AppTheme.lightTheme.textTheme.labelMedium?.copyWith(
                          fontWeight: FontWeight.w600,
                          color: AppTheme.primaryLight,
                        ),
                      ),
                      SizedBox(width: 2.w),
                      Text(
                        _formatTimestamp(comment['timestamp'] as DateTime),
                        style:
                            AppTheme.lightTheme.textTheme.labelSmall?.copyWith(
                          color: AppTheme.lightTheme.colorScheme.onSurface
                              .withValues(alpha: 0.5),
                        ),
                      ),
                      Spacer(),
                      PopupMenuButton<String>(
                        onSelected: (value) {
                          if (value == 'reply') {
                            setState(() {
                              _replyingToId = comment['id'] as String;
                            });
                          } else if (value == 'delete') {
                            widget.onDeleteComment(comment['id'] as String);
                          }
                        },
                        itemBuilder: (context) => [
                          if (!isReply)
                            PopupMenuItem(
                              value: 'reply',
                              child: Row(
                                children: [
                                  CustomIconWidget(
                                    iconName: 'reply',
                                    color: AppTheme.primaryLight,
                                    size: 16,
                                  ),
                                  SizedBox(width: 2.w),
                                  Text('Reply'),
                                ],
                              ),
                            ),
                          PopupMenuItem(
                            value: 'delete',
                            child: Row(
                              children: [
                                CustomIconWidget(
                                  iconName: 'delete_outline',
                                  color: Colors.red.shade400,
                                  size: 16,
                                ),
                                SizedBox(width: 2.w),
                                Text('Delete'),
                              ],
                            ),
                          ),
                        ],
                        child: CustomIconWidget(
                          iconName: 'more_vert',
                          color: AppTheme.lightTheme.colorScheme.onSurface
                              .withValues(alpha: 0.5),
                          size: 16,
                        ),
                      ),
                    ],
                  ),
                  SizedBox(height: 1.h),

                  // Comment content
                  Text(
                    comment['content'] as String,
                    style: AppTheme.lightTheme.textTheme.bodyMedium,
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  void _addComment() {
    final content = _commentController.text.trim();
    if (content.isNotEmpty) {
      widget.onAddComment(content, _replyingToId);
      _commentController.clear();
      setState(() {
        _replyingToId = null;
      });
    }
  }

  String _formatTimestamp(DateTime timestamp) {
    final now = DateTime.now();
    final difference = now.difference(timestamp);

    if (difference.inMinutes < 1) {
      return 'Just now';
    } else if (difference.inHours < 1) {
      return '${difference.inMinutes}m ago';
    } else if (difference.inDays < 1) {
      return '${difference.inHours}h ago';
    } else {
      return '${difference.inDays}d ago';
    }
  }
}
