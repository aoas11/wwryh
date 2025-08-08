import 'package:flutter/material.dart';
import 'package:sizer/sizer.dart';

import '../../../core/app_export.dart';

class ShareBottomSheetWidget extends StatefulWidget {
  final String noteTitle;
  final List<Map<String, dynamic>> collaborators;
  final Function(String email, String permission) onAddCollaborator;
  final Function(String userId) onRemoveCollaborator;
  final Function(String userId, String permission) onUpdatePermission;

  const ShareBottomSheetWidget({
    Key? key,
    required this.noteTitle,
    required this.collaborators,
    required this.onAddCollaborator,
    required this.onRemoveCollaborator,
    required this.onUpdatePermission,
  }) : super(key: key);

  @override
  State<ShareBottomSheetWidget> createState() => _ShareBottomSheetWidgetState();
}

class _ShareBottomSheetWidgetState extends State<ShareBottomSheetWidget> {
  final TextEditingController _emailController = TextEditingController();
  String _selectedPermission = 'Edit';

  @override
  void dispose() {
    _emailController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 80.h,
      decoration: BoxDecoration(
        color: AppTheme.lightTheme.colorScheme.surface,
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      child: Column(
        children: [
          // Handle bar
          Container(
            margin: EdgeInsets.only(top: 1.h),
            width: 12.w,
            height: 0.5.h,
            decoration: BoxDecoration(
              color: AppTheme.borderLight,
              borderRadius: BorderRadius.circular(2),
            ),
          ),

          // Header
          Container(
            padding: EdgeInsets.all(4.w),
            child: Row(
              children: [
                CustomIconWidget(
                  iconName: 'share',
                  color: AppTheme.primaryLight,
                  size: 24,
                ),
                SizedBox(width: 3.w),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Share Note',
                        style:
                            AppTheme.lightTheme.textTheme.titleLarge?.copyWith(
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      Text(
                        widget.noteTitle,
                        style:
                            AppTheme.lightTheme.textTheme.bodyMedium?.copyWith(
                          color: AppTheme.lightTheme.colorScheme.onSurface
                              .withValues(alpha: 0.7),
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ],
                  ),
                ),
                IconButton(
                  onPressed: () => Navigator.pop(context),
                  icon: CustomIconWidget(
                    iconName: 'close',
                    color: AppTheme.lightTheme.colorScheme.onSurface,
                    size: 20,
                  ),
                ),
              ],
            ),
          ),

          Divider(color: AppTheme.borderLight),

          // Add collaborator section
          Container(
            padding: EdgeInsets.all(4.w),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Add Collaborator',
                  style: AppTheme.lightTheme.textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
                ),
                SizedBox(height: 2.h),
                Row(
                  children: [
                    Expanded(
                      flex: 3,
                      child: TextField(
                        controller: _emailController,
                        decoration: InputDecoration(
                          hintText: 'Enter email address',
                          prefixIcon: Padding(
                            padding: EdgeInsets.all(3.w),
                            child: CustomIconWidget(
                              iconName: 'email',
                              color: AppTheme.lightTheme.colorScheme.onSurface
                                  .withValues(alpha: 0.5),
                              size: 20,
                            ),
                          ),
                        ),
                        keyboardType: TextInputType.emailAddress,
                      ),
                    ),
                    SizedBox(width: 2.w),
                    Expanded(
                      flex: 2,
                      child: DropdownButtonFormField<String>(
                        value: _selectedPermission,
                        decoration: InputDecoration(
                          contentPadding: EdgeInsets.symmetric(
                              horizontal: 3.w, vertical: 1.h),
                        ),
                        items: ['View', 'Edit'].map((permission) {
                          return DropdownMenuItem(
                            value: permission,
                            child: Row(
                              children: [
                                CustomIconWidget(
                                  iconName: permission == 'Edit'
                                      ? 'edit'
                                      : 'visibility',
                                  color: AppTheme.primaryLight,
                                  size: 16,
                                ),
                                SizedBox(width: 2.w),
                                Text(permission),
                              ],
                            ),
                          );
                        }).toList(),
                        onChanged: (value) {
                          if (value != null) {
                            setState(() {
                              _selectedPermission = value;
                            });
                          }
                        },
                      ),
                    ),
                  ],
                ),
                SizedBox(height: 2.h),
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: _addCollaborator,
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        CustomIconWidget(
                          iconName: 'person_add',
                          color: AppTheme.lightTheme.colorScheme.onPrimary,
                          size: 18,
                        ),
                        SizedBox(width: 2.w),
                        Text('Add Collaborator'),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),

          Divider(color: AppTheme.borderLight),

          // Current collaborators
          Expanded(
            child: Container(
              padding: EdgeInsets.all(4.w),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Current Collaborators (${widget.collaborators.length})',
                    style: AppTheme.lightTheme.textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  SizedBox(height: 2.h),
                  Expanded(
                    child: widget.collaborators.isEmpty
                        ? Center(
                            child: Column(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                CustomIconWidget(
                                  iconName: 'people_outline',
                                  color: AppTheme
                                      .lightTheme.colorScheme.onSurface
                                      .withValues(alpha: 0.3),
                                  size: 48,
                                ),
                                SizedBox(height: 2.h),
                                Text(
                                  'No collaborators yet',
                                  style: AppTheme
                                      .lightTheme.textTheme.bodyMedium
                                      ?.copyWith(
                                    color: AppTheme
                                        .lightTheme.colorScheme.onSurface
                                        .withValues(alpha: 0.5),
                                  ),
                                ),
                                Text(
                                  'Add someone to start collaborating!',
                                  style: AppTheme.lightTheme.textTheme.bodySmall
                                      ?.copyWith(
                                    color: AppTheme
                                        .lightTheme.colorScheme.onSurface
                                        .withValues(alpha: 0.5),
                                  ),
                                ),
                              ],
                            ),
                          )
                        : ListView.builder(
                            itemCount: widget.collaborators.length,
                            itemBuilder: (context, index) {
                              final collaborator = widget.collaborators[index];
                              return _buildCollaboratorItem(collaborator);
                            },
                          ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCollaboratorItem(Map<String, dynamic> collaborator) {
    return Container(
      margin: EdgeInsets.only(bottom: 2.h),
      padding: EdgeInsets.all(3.w),
      decoration: BoxDecoration(
        color: AppTheme.lightTheme.colorScheme.surface,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppTheme.borderLight),
      ),
      child: Row(
        children: [
          // Avatar
          CircleAvatar(
            radius: 6.w,
            backgroundColor: Color(collaborator['avatarColor'] as int),
            child: Text(
              (collaborator['name'] as String).substring(0, 1).toUpperCase(),
              style: AppTheme.lightTheme.textTheme.titleMedium?.copyWith(
                color: Colors.white,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
          SizedBox(width: 3.w),

          // User info
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  collaborator['name'] as String,
                  style: AppTheme.lightTheme.textTheme.titleSmall?.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
                ),
                Text(
                  collaborator['email'] as String,
                  style: AppTheme.lightTheme.textTheme.bodySmall?.copyWith(
                    color: AppTheme.lightTheme.colorScheme.onSurface
                        .withValues(alpha: 0.7),
                  ),
                ),
              ],
            ),
          ),

          // Permission dropdown
          DropdownButton<String>(
            value: collaborator['permission'] as String,
            underline: SizedBox(),
            items: ['View', 'Edit'].map((permission) {
              return DropdownMenuItem(
                value: permission,
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    CustomIconWidget(
                      iconName: permission == 'Edit' ? 'edit' : 'visibility',
                      color: AppTheme.primaryLight,
                      size: 14,
                    ),
                    SizedBox(width: 1.w),
                    Text(
                      permission,
                      style: AppTheme.lightTheme.textTheme.bodySmall,
                    ),
                  ],
                ),
              );
            }).toList(),
            onChanged: (value) {
              if (value != null) {
                widget.onUpdatePermission(collaborator['id'] as String, value);
              }
            },
          ),

          // Remove button
          IconButton(
            onPressed: () =>
                widget.onRemoveCollaborator(collaborator['id'] as String),
            icon: CustomIconWidget(
              iconName: 'remove_circle_outline',
              color: Colors.red.shade400,
              size: 20,
            ),
            tooltip: 'Remove collaborator',
          ),
        ],
      ),
    );
  }

  void _addCollaborator() {
    final email = _emailController.text.trim();
    if (email.isNotEmpty && email.contains('@')) {
      widget.onAddCollaborator(email, _selectedPermission);
      _emailController.clear();
      setState(() {
        _selectedPermission = 'Edit';
      });
    }
  }
}
