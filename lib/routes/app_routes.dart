import 'package:flutter/material.dart';
import '../presentation/login_screen/login_screen.dart';
import '../presentation/sheet_list_dashboard/sheet_list_dashboard.dart';
import '../presentation/spreadsheet_view/spreadsheet_view.dart';
import '../presentation/column_configuration/column_configuration.dart';
import '../presentation/shared_notes/shared_notes.dart';
import '../presentation/note_editor/note_editor.dart';
import '../presentation/export_options/export_options.dart';
import '../presentation/user_profile_settings/user_profile_settings.dart';

class AppRoutes {
  // Route constants - Fixed naming consistency
  static const String loginScreen = '/login';
  static const String sheetListDashboard = '/dashboard';
  static const String spreadsheetView = '/spreadsheet';
  static const String columnConfiguration = '/column-config';
  static const String sharedNotes = '/shared-notes';
  static const String noteEditor = '/note-editor';
  static const String exportOptions = '/export';
  static const String userProfileSettings = '/profile';

  // Alias for backward compatibility
  static const String login = loginScreen;

  // Initial route
  static const String initial = loginScreen;

  // Routes map - Fixed argument handling and constructor usage
  static Map<String, WidgetBuilder> get routes {
    return {
      loginScreen: (context) => const LoginScreen(),
      sheetListDashboard: (context) => const SheetListDashboard(),
      spreadsheetView: (context) {
        // Safe argument extraction for spreadsheet view
        final args = ModalRoute.of(context)?.settings.arguments;
        final sheetId = args is String ? args : null;
        return SpreadsheetView(sheetId: sheetId);
      },
      columnConfiguration: (context) {
        // Column configuration doesn't require arguments based on widget analysis
        return const ColumnConfiguration();
      },
      sharedNotes: (context) => const SharedNotes(),
      noteEditor: (context) {
        // Note editor doesn't require arguments based on widget analysis
        return const NoteEditor();
      },
      exportOptions: (context) {
        // Export options doesn't require arguments based on widget analysis
        return const ExportOptions();
      },
      userProfileSettings: (context) => const UserProfileSettings(),
    };
  }

  // Helper method for safe navigation with arguments
  static Future<T?> pushNamed<T extends Object?>(
    BuildContext context,
    String routeName, {
    Object? arguments,
  }) {
    try {
      return Navigator.pushNamed<T>(
        context,
        routeName,
        arguments: arguments,
      );
    } catch (e) {
      debugPrint('Navigation error for route $routeName: $e');
      // Return to dashboard if navigation fails
      return Navigator.pushNamedAndRemoveUntil<T>(
        context,
        sheetListDashboard,
        (route) => false,
      );
    }
  }

  // Helper method for safe replacement navigation
  static Future<T?> pushReplacementNamed<T extends Object?, TO extends Object?>(
    BuildContext context,
    String routeName, {
    Object? arguments,
    TO? result,
  }) {
    try {
      return Navigator.pushReplacementNamed<T, TO>(
        context,
        routeName,
        arguments: arguments,
        result: result,
      );
    } catch (e) {
      debugPrint('Navigation replacement error for route $routeName: $e');
      return Navigator.pushNamedAndRemoveUntil<T>(
        context,
        sheetListDashboard,
        (route) => false,
      );
    }
  }

  // Helper method to validate route exists
  static bool isValidRoute(String routeName) {
    return routes.containsKey(routeName);
  }

  // Helper method to get all available routes
  static List<String> getAllRoutes() {
    return routes.keys.toList();
  }
}