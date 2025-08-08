import 'package:flutter/material.dart';
import 'package:sizer/sizer.dart';

import '../../core/app_export.dart';
import './widgets/avatar_selector_widget.dart';
import './widgets/profile_header_widget.dart';
import './widgets/settings_item_widget.dart';
import './widgets/settings_section_widget.dart';
import './widgets/toggle_setting_widget.dart';

class UserProfileSettings extends StatefulWidget {
  const UserProfileSettings({Key? key}) : super(key: key);

  @override
  State<UserProfileSettings> createState() => _UserProfileSettingsState();
}

class _UserProfileSettingsState extends State<UserProfileSettings>
    with TickerProviderStateMixin {
  late TabController _tabController;

  // User profile data
  String _username = "Sarah Johnson";
  String _email = "sarah.johnson@email.com";
  String _selectedAvatar =
      "https://images.unsplash.com/photo-1494790108755-2616b612b786?w=200&h=200&fit=crop&crop=face";

  // App preferences
  bool _soundEffectsEnabled = true;
  bool _hapticFeedbackEnabled = true;
  String _selectedTheme = "Light";
  String _defaultCurrency = "USD (\$)";

  // Collaboration settings
  String _defaultPermissions = "Editor";
  bool _notificationsEnabled = true;
  String _autoSaveFrequency = "Every 30 seconds";

  // Privacy settings
  bool _dataSharing = false;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this, initialIndex: 2);
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  void _showAvatarSelector() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => AvatarSelectorWidget(
        selectedAvatar: _selectedAvatar,
        onAvatarSelected: (String newAvatar) {
          setState(() {
            _selectedAvatar = newAvatar;
          });
        },
      ),
    );
  }

  void _showThemeSelector() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Row(
          children: [
            CustomIconWidget(
              iconName: 'palette',
              color: AppTheme.primaryLight,
              size: 24,
            ),
            SizedBox(width: 2.w),
            Text('Choose Theme'),
          ],
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            RadioListTile<String>(
              title: Row(
                children: [
                  CustomIconWidget(
                    iconName: 'wb_sunny',
                    color: Colors.orange,
                    size: 20,
                  ),
                  SizedBox(width: 2.w),
                  Text('Light Theme'),
                ],
              ),
              value: 'Light',
              groupValue: _selectedTheme,
              onChanged: (value) {
                setState(() {
                  _selectedTheme = value!;
                });
                Navigator.pop(context);
              },
            ),
            RadioListTile<String>(
              title: Row(
                children: [
                  CustomIconWidget(
                    iconName: 'nights_stay',
                    color: AppTheme.primaryLight,
                    size: 20,
                  ),
                  SizedBox(width: 2.w),
                  Text('Dark Theme'),
                ],
              ),
              value: 'Dark',
              groupValue: _selectedTheme,
              onChanged: (value) {
                setState(() {
                  _selectedTheme = value!;
                });
                Navigator.pop(context);
              },
            ),
          ],
        ),
      ),
    );
  }

  void _showCurrencySelector() {
    final List<String> currencies = [
      "USD (\$)",
      "EUR (€)",
      "GBP (£)",
      "JPY (¥)",
      "CAD (C\$)",
      "AUD (A\$)",
      "CHF (Fr)",
      "CNY (¥)",
      "INR (₹)",
      "KRW (₩)",
    ];

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Row(
          children: [
            CustomIconWidget(
              iconName: 'attach_money',
              color: AppTheme.primaryLight,
              size: 24,
            ),
            SizedBox(width: 2.w),
            Text('Default Currency'),
          ],
        ),
        content: SizedBox(
          width: double.maxFinite,
          child: ListView.builder(
            shrinkWrap: true,
            itemCount: currencies.length,
            itemBuilder: (context, index) {
              final currency = currencies[index];
              return RadioListTile<String>(
                title: Text(currency),
                value: currency,
                groupValue: _defaultCurrency,
                onChanged: (value) {
                  setState(() {
                    _defaultCurrency = value!;
                  });
                  Navigator.pop(context);
                },
              );
            },
          ),
        ),
      ),
    );
  }

  void _showPermissionsSelector() {
    final List<String> permissions = [
      "Viewer",
      "Editor",
      "Admin",
    ];

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Row(
          children: [
            CustomIconWidget(
              iconName: 'group',
              color: AppTheme.primaryLight,
              size: 24,
            ),
            SizedBox(width: 2.w),
            Text('Default Permissions'),
          ],
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: permissions
              .map((permission) => RadioListTile<String>(
                    title: Text(permission),
                    value: permission,
                    groupValue: _defaultPermissions,
                    onChanged: (value) {
                      setState(() {
                        _defaultPermissions = value!;
                      });
                      Navigator.pop(context);
                    },
                  ))
              .toList(),
        ),
      ),
    );
  }

  void _showAutoSaveSelector() {
    final List<String> frequencies = [
      "Every 10 seconds",
      "Every 30 seconds",
      "Every minute",
      "Every 5 minutes",
      "Manual only",
    ];

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Row(
          children: [
            CustomIconWidget(
              iconName: 'save',
              color: AppTheme.primaryLight,
              size: 24,
            ),
            SizedBox(width: 2.w),
            Text('Auto-Save Frequency'),
          ],
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: frequencies
              .map((frequency) => RadioListTile<String>(
                    title: Text(frequency),
                    value: frequency,
                    groupValue: _autoSaveFrequency,
                    onChanged: (value) {
                      setState(() {
                        _autoSaveFrequency = value!;
                      });
                      Navigator.pop(context);
                    },
                  ))
              .toList(),
        ),
      ),
    );
  }

  void _showLogoutConfirmation() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Row(
          children: [
            CustomIconWidget(
              iconName: 'waving_hand',
              color: AppTheme.primaryLight,
              size: 24,
            ),
            SizedBox(width: 2.w),
            Text('Logout'),
          ],
        ),
        content:
            Text('Are you sure you want to logout? Hello Kitty will miss you!'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(context);
              Navigator.pushReplacementNamed(context, '/login-screen');
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: AppTheme.primaryLight,
            ),
            child: Text('Logout'),
          ),
        ],
      ),
    );
  }

  void _showDeleteAccountWarning() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Row(
          children: [
            CustomIconWidget(
              iconName: 'warning',
              color: AppTheme.errorLight,
              size: 24,
            ),
            SizedBox(width: 2.w),
            Text('Delete Account'),
          ],
        ),
        content: Text(
          'This action cannot be undone. All your data will be permanently deleted. Hello Kitty is very sad about this decision.',
          style: TextStyle(color: AppTheme.errorLight),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(context);
              // Handle account deletion
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: AppTheme.errorLight,
            ),
            child: Text('Delete Account'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.backgroundLight,
      appBar: AppBar(
        backgroundColor: AppTheme.primaryLight,
        foregroundColor: AppTheme.onPrimaryLight,
        title: Row(
          children: [
            CustomIconWidget(
              iconName: 'settings',
              color: AppTheme.onPrimaryLight,
              size: 24,
            ),
            SizedBox(width: 2.w),
            Text(
              'Settings',
              style: AppTheme.lightTheme.textTheme.titleLarge?.copyWith(
                color: AppTheme.onPrimaryLight,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
        bottom: TabBar(
          controller: _tabController,
          labelColor: AppTheme.onPrimaryLight,
          unselectedLabelColor: AppTheme.onPrimaryLight.withValues(alpha: 0.7),
          indicatorColor: AppTheme.onPrimaryLight,
          tabs: [
            Tab(
              icon: CustomIconWidget(
                iconName: 'dashboard',
                color: AppTheme.onPrimaryLight,
                size: 20,
              ),
              text: 'Dashboard',
            ),
            Tab(
              icon: CustomIconWidget(
                iconName: 'note',
                color: AppTheme.onPrimaryLight,
                size: 20,
              ),
              text: 'Notes',
            ),
            Tab(
              icon: CustomIconWidget(
                iconName: 'person',
                color: AppTheme.onPrimaryLight,
                size: 20,
              ),
              text: 'Profile',
            ),
          ],
        ),
      ),
      body: TabBarView(
        controller: _tabController,
        children: [
          // Dashboard Tab (placeholder)
          Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                CustomIconWidget(
                  iconName: 'dashboard',
                  color: AppTheme.primaryLight,
                  size: 64,
                ),
                SizedBox(height: 2.h),
                Text(
                  'Dashboard',
                  style: AppTheme.lightTheme.textTheme.headlineSmall,
                ),
                SizedBox(height: 1.h),
                ElevatedButton(
                  onPressed: () =>
                      Navigator.pushNamed(context, '/sheet-list-dashboard'),
                  child: Text('Go to Dashboard'),
                ),
              ],
            ),
          ),
          // Notes Tab (placeholder)
          Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                CustomIconWidget(
                  iconName: 'note',
                  color: AppTheme.primaryLight,
                  size: 64,
                ),
                SizedBox(height: 2.h),
                Text(
                  'Shared Notes',
                  style: AppTheme.lightTheme.textTheme.headlineSmall,
                ),
                SizedBox(height: 1.h),
                ElevatedButton(
                  onPressed: () =>
                      Navigator.pushNamed(context, '/shared-notes'),
                  child: Text('View Notes'),
                ),
              ],
            ),
          ),
          // Profile Tab (main content)
          SafeArea(
            child: SingleChildScrollView(
              padding: EdgeInsets.symmetric(vertical: 2.h),
              child: Column(
                children: [
                  // Profile Header
                  ProfileHeaderWidget(
                    username: _username,
                    email: _email,
                    avatarUrl: _selectedAvatar,
                    onEditProfile: () {
                      // Handle edit profile
                    },
                    onAvatarTap: _showAvatarSelector,
                  ),

                  // Account Section
                  SettingsSectionWidget(
                    title: 'Account',
                    icon: CustomIconWidget(
                      iconName: 'account_circle',
                      color: AppTheme.primaryLight,
                      size: 24,
                    ),
                    children: [
                      SettingsItemWidget(
                        title: 'Change Avatar',
                        subtitle: 'Customize your Hello Kitty look',
                        leadingIcon: CustomIconWidget(
                          iconName: 'face',
                          color: AppTheme.primaryLight,
                          size: 20,
                        ),
                        onTap: _showAvatarSelector,
                      ),
                      SettingsItemWidget(
                        title: 'Update Email',
                        subtitle: _email,
                        leadingIcon: CustomIconWidget(
                          iconName: 'email',
                          color: AppTheme.primaryLight,
                          size: 20,
                        ),
                        onTap: () {
                          // Handle email update
                        },
                      ),
                      SettingsItemWidget(
                        title: 'Change Password',
                        subtitle: 'Keep your account secure',
                        leadingIcon: CustomIconWidget(
                          iconName: 'lock',
                          color: AppTheme.primaryLight,
                          size: 20,
                        ),
                        onTap: () {
                          // Handle password change
                        },
                      ),
                      SettingsItemWidget(
                        title: 'Subscription Status',
                        subtitle: 'Hello Kitty Premium',
                        leadingIcon: CustomIconWidget(
                          iconName: 'star',
                          color: Colors.amber,
                          size: 20,
                        ),
                        trailing: Container(
                          padding: EdgeInsets.symmetric(
                              horizontal: 2.w, vertical: 0.5.h),
                          decoration: BoxDecoration(
                            color: Colors.amber.withValues(alpha: 0.2),
                            borderRadius: BorderRadius.circular(12.0),
                          ),
                          child: Text(
                            'PREMIUM',
                            style: AppTheme.lightTheme.textTheme.labelSmall
                                ?.copyWith(
                              color: Colors.amber.shade700,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                        showDivider: false,
                      ),
                    ],
                  ),

                  // App Preferences Section
                  SettingsSectionWidget(
                    title: 'App Preferences',
                    icon: CustomIconWidget(
                      iconName: 'tune',
                      color: AppTheme.primaryLight,
                      size: 24,
                    ),
                    children: [
                      ToggleSettingWidget(
                        title: 'Hello Kitty Sound Effects',
                        subtitle: 'Cute sounds for interactions',
                        value: _soundEffectsEnabled,
                        onChanged: (value) {
                          setState(() {
                            _soundEffectsEnabled = value;
                          });
                        },
                        leadingIcon: CustomIconWidget(
                          iconName: 'volume_up',
                          color: AppTheme.primaryLight,
                          size: 20,
                        ),
                      ),
                      ToggleSettingWidget(
                        title: 'Haptic Feedback',
                        subtitle: 'Feel the Hello Kitty magic',
                        value: _hapticFeedbackEnabled,
                        onChanged: (value) {
                          setState(() {
                            _hapticFeedbackEnabled = value;
                          });
                        },
                        leadingIcon: CustomIconWidget(
                          iconName: 'vibration',
                          color: AppTheme.primaryLight,
                          size: 20,
                        ),
                      ),
                      SettingsItemWidget(
                        title: 'Theme',
                        subtitle: _selectedTheme,
                        leadingIcon: CustomIconWidget(
                          iconName: _selectedTheme == 'Light'
                              ? 'wb_sunny'
                              : 'nights_stay',
                          color: AppTheme.primaryLight,
                          size: 20,
                        ),
                        onTap: _showThemeSelector,
                      ),
                      SettingsItemWidget(
                        title: 'Default Currency',
                        subtitle: _defaultCurrency,
                        leadingIcon: CustomIconWidget(
                          iconName: 'attach_money',
                          color: AppTheme.primaryLight,
                          size: 20,
                        ),
                        onTap: _showCurrencySelector,
                        showDivider: false,
                      ),
                    ],
                  ),

                  // Collaboration Section
                  SettingsSectionWidget(
                    title: 'Collaboration',
                    icon: CustomIconWidget(
                      iconName: 'group',
                      color: AppTheme.primaryLight,
                      size: 24,
                    ),
                    children: [
                      SettingsItemWidget(
                        title: 'Default Permissions',
                        subtitle: _defaultPermissions,
                        leadingIcon: CustomIconWidget(
                          iconName: 'security',
                          color: AppTheme.primaryLight,
                          size: 20,
                        ),
                        onTap: _showPermissionsSelector,
                      ),
                      ToggleSettingWidget(
                        title: 'Notification Preferences',
                        subtitle: 'Hello Kitty will notify you',
                        value: _notificationsEnabled,
                        onChanged: (value) {
                          setState(() {
                            _notificationsEnabled = value;
                          });
                        },
                        leadingIcon: CustomIconWidget(
                          iconName: 'notifications',
                          color: AppTheme.primaryLight,
                          size: 20,
                        ),
                      ),
                      SettingsItemWidget(
                        title: 'Auto-Save Frequency',
                        subtitle: _autoSaveFrequency,
                        leadingIcon: CustomIconWidget(
                          iconName: 'save',
                          color: AppTheme.primaryLight,
                          size: 20,
                        ),
                        onTap: _showAutoSaveSelector,
                        showDivider: false,
                      ),
                    ],
                  ),

                  // Data Management Section
                  SettingsSectionWidget(
                    title: 'Data Management',
                    icon: CustomIconWidget(
                      iconName: 'storage',
                      color: AppTheme.primaryLight,
                      size: 24,
                    ),
                    children: [
                      SettingsItemWidget(
                        title: 'Export All Data',
                        subtitle: 'Download your Hello Kitty data',
                        leadingIcon: CustomIconWidget(
                          iconName: 'download',
                          color: AppTheme.primaryLight,
                          size: 20,
                        ),
                        onTap: () =>
                            Navigator.pushNamed(context, '/export-options'),
                      ),
                      SettingsItemWidget(
                        title: 'Import from Excel',
                        subtitle: 'Bring your data to Hello Kitty',
                        leadingIcon: CustomIconWidget(
                          iconName: 'upload',
                          color: AppTheme.primaryLight,
                          size: 20,
                        ),
                        onTap: () {
                          // Handle import
                        },
                      ),
                      SettingsItemWidget(
                        title: 'Clear Cache',
                        subtitle: 'Free up storage space',
                        leadingIcon: CustomIconWidget(
                          iconName: 'clear',
                          color: AppTheme.primaryLight,
                          size: 20,
                        ),
                        onTap: () {
                          // Handle clear cache
                        },
                      ),
                      SettingsItemWidget(
                        title: 'Backup Settings',
                        subtitle: 'Hello Kitty cloud backup',
                        leadingIcon: CustomIconWidget(
                          iconName: 'cloud_upload',
                          color: AppTheme.primaryLight,
                          size: 20,
                        ),
                        onTap: () {
                          // Handle backup
                        },
                        showDivider: false,
                      ),
                    ],
                  ),

                  // Privacy Section
                  SettingsSectionWidget(
                    title: 'Privacy',
                    icon: CustomIconWidget(
                      iconName: 'privacy_tip',
                      color: AppTheme.primaryLight,
                      size: 24,
                    ),
                    children: [
                      ToggleSettingWidget(
                        title: 'Data Sharing',
                        subtitle: 'Share usage data to improve Hello Kitty',
                        value: _dataSharing,
                        onChanged: (value) {
                          setState(() {
                            _dataSharing = value;
                          });
                        },
                        leadingIcon: CustomIconWidget(
                          iconName: 'share',
                          color: AppTheme.primaryLight,
                          size: 20,
                        ),
                      ),
                      SettingsItemWidget(
                        title: 'Delete Account',
                        subtitle: 'Permanently remove your account',
                        leadingIcon: CustomIconWidget(
                          iconName: 'delete_forever',
                          color: AppTheme.errorLight,
                          size: 20,
                        ),
                        onTap: _showDeleteAccountWarning,
                        showDivider: false,
                      ),
                    ],
                  ),

                  // Support Section
                  SettingsSectionWidget(
                    title: 'Support',
                    icon: CustomIconWidget(
                      iconName: 'help',
                      color: AppTheme.primaryLight,
                      size: 24,
                    ),
                    children: [
                      SettingsItemWidget(
                        title: 'Help Center',
                        subtitle: 'Get help with Hello Kitty Bookkeeper',
                        leadingIcon: CustomIconWidget(
                          iconName: 'help_center',
                          color: AppTheme.primaryLight,
                          size: 20,
                        ),
                        onTap: () {
                          // Handle help center
                        },
                      ),
                      SettingsItemWidget(
                        title: 'Contact Support',
                        subtitle: 'Hello Kitty support team',
                        leadingIcon: CustomIconWidget(
                          iconName: 'headset_mic',
                          color: AppTheme.primaryLight,
                          size: 20,
                        ),
                        onTap: () {
                          // Handle contact support
                        },
                      ),
                      SettingsItemWidget(
                        title: 'Rate App',
                        subtitle: 'Show Hello Kitty some love',
                        leadingIcon: CustomIconWidget(
                          iconName: 'star_rate',
                          color: Colors.amber,
                          size: 20,
                        ),
                        onTap: () {
                          // Handle rate app
                        },
                      ),
                      SettingsItemWidget(
                        title: 'About',
                        subtitle: 'Hello Kitty Bookkeeper v1.0.0',
                        leadingIcon: CustomIconWidget(
                          iconName: 'info',
                          color: AppTheme.primaryLight,
                          size: 20,
                        ),
                        onTap: () {
                          // Handle about
                        },
                        showDivider: false,
                      ),
                    ],
                  ),

                  // Logout Button
                  Container(
                    width: double.infinity,
                    margin: EdgeInsets.all(4.w),
                    child: ElevatedButton.icon(
                      onPressed: _showLogoutConfirmation,
                      icon: CustomIconWidget(
                        iconName: 'logout',
                        color: AppTheme.onPrimaryLight,
                        size: 20,
                      ),
                      label: Text(
                        'Logout',
                        style:
                            AppTheme.lightTheme.textTheme.labelLarge?.copyWith(
                          color: AppTheme.onPrimaryLight,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppTheme.primaryLight,
                        foregroundColor: AppTheme.onPrimaryLight,
                        padding: EdgeInsets.symmetric(vertical: 2.h),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12.0),
                        ),
                      ),
                    ),
                  ),

                  SizedBox(height: 4.h),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
