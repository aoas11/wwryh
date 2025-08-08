import 'package:flutter/material.dart';
import 'package:sizer/sizer.dart';

import '../../models/sheet.dart';
import '../../models/user_profile.dart';
import '../../services/auth_service.dart';
import '../../services/sheet_service.dart';
import './widgets/activity_feed_widget.dart';
import './widgets/empty_state_widget.dart';
import './widgets/offline_indicator_widget.dart';
import './widgets/search_bar_widget.dart';
import './widgets/sheet_card_widget.dart';
import './widgets/user_header_widget.dart';

class SheetListDashboard extends StatefulWidget {
  const SheetListDashboard({Key? key}) : super(key: key);

  @override
  State<SheetListDashboard> createState() => _SheetListDashboardState();
}

class _SheetListDashboardState extends State<SheetListDashboard> {
  List<Sheet> _sheets = [];
  List<Sheet> _filteredSheets = [];
  UserProfile? _currentUser;
  bool _isLoading = true;
  String? _error;
  String _searchQuery = '';
  bool _isOffline = false;

  @override
  void initState() {
    super.initState();
    _checkAuthenticationAndLoad();
  }

  Future<void> _checkAuthenticationAndLoad() async {
    // Check authentication before proceeding
    if (!AuthService.instance.isAuthenticated) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        Navigator.pushReplacementNamed(context, '/login');
      });
      return;
    }

    _loadUserProfile();
    _loadSheets();
  }

  Future<void> _loadUserProfile() async {
    try {
      final user = await AuthService.instance.getCurrentUserProfile();
      setState(() {
        _currentUser = user;
      });
    } catch (error) {
      print('Failed to load user data: $error');
    }
  }

  Future<void> _loadSheets() async {
    try {
      setState(() {
        _isLoading = true;
        _error = null;
      });

      final sheets = await SheetService.instance.getUserSheets();

      setState(() {
        _sheets = sheets;
        _filteredSheets = sheets;
        _isLoading = false;
      });
    } catch (error) {
      setState(() {
        _error = error.toString();
        _isLoading = false;
      });
    }
  }

  void _filterSheets(String query) {
    setState(() {
      _searchQuery = query;
      if (query.isEmpty) {
        _filteredSheets = _sheets;
      } else {
        _filteredSheets = _sheets.where((sheet) {
          return sheet.name.toLowerCase().contains(query.toLowerCase()) ||
              (sheet.description?.toLowerCase().contains(query.toLowerCase()) ??
                  false);
        }).toList();
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
        body: SafeArea(
            child: Column(children: [
          // User header
          UserHeaderWidget(
              user: _currentUser?.toMap() ?? {}, onSettingsTap: () {}),

          // Offline indicator
          if (_isOffline) OfflineIndicatorWidget(isOffline: _isOffline),

          // Search bar
          Padding(
              padding: EdgeInsets.symmetric(horizontal: 4.w, vertical: 2.h),
              child: SearchBarWidget(
                  onSearchChanged: _filterSheets,
                  hintText: 'Search your spreadsheets...')),

          // Main content
          Expanded(
              child: _isLoading
                  ? _buildLoadingView()
                  : _error != null
                      ? _buildErrorView()
                      : _filteredSheets.isEmpty
                          ? _buildEmptyState()
                          : _buildSheetsList()),

          // Activity feed section
          if (!_isLoading && _sheets.isNotEmpty)
            Container(
                height: 15.h,
                padding: EdgeInsets.symmetric(horizontal: 4.w),
                child: ActivityFeedWidget(activities: [])),
        ])),
        floatingActionButton: FloatingActionButton.extended(
            onPressed: _createNewSheet,
            foregroundColor: Colors.white,
            icon: Icon(Icons.add),
            label: Text('New Sheet')));
  }

  Widget _buildLoadingView() {
    return Center(
        child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
      // Hello Kitty loading animation
      Container(
          width: 100,
          height: 100,
          decoration: BoxDecoration(borderRadius: BorderRadius.circular(50)),
          child: Icon(Icons.pets, size: 50)),
      SizedBox(height: 16),
      Text('Loading your spreadsheets...'),
    ]));
  }

  Widget _buildErrorView() {
    return Center(
        child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
      Icon(Icons.error_outline, size: 64),
      SizedBox(height: 16),
      Text('Oops! Something went wrong'),
      SizedBox(height: 8),
      Padding(
          padding: EdgeInsets.symmetric(horizontal: 8.w),
          child: Text(_error ?? 'Unknown error occurred',
              textAlign: TextAlign.center)),
      SizedBox(height: 24),
      ElevatedButton.icon(
          onPressed: _loadSheets,
          style: ElevatedButton.styleFrom(
              foregroundColor: Colors.white,
              padding: EdgeInsets.symmetric(horizontal: 24, vertical: 12)),
          icon: Icon(Icons.refresh),
          label: Text('Try Again')),
    ]));
  }

  Widget _buildEmptyState() {
    return EmptyStateWidget(onCreateSheet: _createNewSheet);
  }

  Widget _buildSheetsList() {
    return RefreshIndicator(
        onRefresh: _loadSheets,
        child: ListView.builder(
            padding: EdgeInsets.symmetric(horizontal: 4.w),
            itemCount: _filteredSheets.length,
            itemBuilder: (context, index) {
              final sheet = _filteredSheets[index];
              return Padding(
                  padding: EdgeInsets.only(bottom: 2.h),
                  child: SheetCardWidget(
                      sheet: sheet.toMap(),
                      onTap: () => _openSheet(sheet),
                      onShare: () => _shareSheet(sheet),
                      onDuplicate: () => _duplicateSheet(sheet),
                      onDelete: () => _deleteSheet(sheet),
                      onExport: () => _exportSheet(sheet),
                      onArchive: () {},
                      onPermissions: () {},
                      onRename: () {}));
            }));
  }

  void _clearSearch() {
    setState(() {
      _searchQuery = '';
      _filteredSheets = _sheets;
    });
  }

  Future<void> _createNewSheet() async {
    try {
      // Show loading dialog
      showDialog(
          context: context,
          barrierDismissible: false,
          builder: (context) => AlertDialog(
                  content: Row(children: [
                CircularProgressIndicator(),
                SizedBox(width: 16),
                Text('Creating new sheet...'),
              ])));

      final newSheet = await SheetService.instance.createSheet(
          name: 'Untitled Sheet',
          description: 'New Hello Kitty Bookkeeper spreadsheet');

      Navigator.pop(context); // Close loading dialog

      // Navigate to the new sheet
      Navigator.pushNamed(context, '/spreadsheet', arguments: newSheet.id);
    } catch (error) {
      Navigator.pop(context); // Close loading dialog

      ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Failed to create sheet: $error')));
    }
  }

  void _openSheet(Sheet sheet) {
    Navigator.pushNamed(context, '/spreadsheet', arguments: sheet.id);
  }

  void _shareSheet(Sheet sheet) {
    // Show share dialog - implement later
    showDialog(
        context: context,
        builder: (context) => AlertDialog(
                title: Text('Share Sheet'),
                content: Text('Share functionality coming soon! 💕'),
                actions: [
                  TextButton(
                      onPressed: () => Navigator.pop(context),
                      child: Text('OK')),
                ]));
  }

  Future<void> _duplicateSheet(Sheet sheet) async {
    try {
      // Show loading
      showDialog(
          context: context,
          barrierDismissible: false,
          builder: (context) => AlertDialog(
                  content: Row(children: [
                CircularProgressIndicator(),
                SizedBox(width: 16),
                Text('Duplicating sheet...'),
              ])));

      final duplicatedSheet = await SheetService.instance.createSheet(
          name: '${sheet.name} (Copy)',
          description: sheet.description,
          visibility: 'private');

      Navigator.pop(context); // Close loading dialog

      // Reload sheets to show the new one
      await _loadSheets();

      ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Sheet duplicated successfully! 💕')));
    } catch (error) {
      Navigator.pop(context); // Close loading dialog

      ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Failed to duplicate sheet: $error')));
    }
  }

  Future<void> _deleteSheet(Sheet sheet) async {
    // Show confirmation dialog
    final confirmed = await showDialog<bool>(
        context: context,
        builder: (context) => AlertDialog(
                title: Text('Delete Sheet'),
                content: Text(
                    'Are you sure you want to delete "${sheet.name}"? This action cannot be undone.'),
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
        await SheetService.instance.deleteSheet(sheet.id);
        await _loadSheets();

        ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('Sheet deleted successfully')));
      } catch (error) {
        ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('Failed to delete sheet: $error')));
      }
    }
  }

  void _exportSheet(Sheet sheet) {
    Navigator.pushNamed(context, '/export', arguments: sheet);
  }

  void _showNotifications() {
    showDialog(
        context: context,
        builder: (context) => AlertDialog(
                title: Text('Notifications'),
                content: Text('No new notifications! 💕'),
                actions: [
                  TextButton(
                      onPressed: () => Navigator.pop(context),
                      child: Text('OK')),
                ]));
  }
}