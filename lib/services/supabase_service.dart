import 'package:supabase_flutter/supabase_flutter.dart';
import 'dart:convert';
import 'package:flutter/services.dart';

class SupabaseService {
  static SupabaseService? _instance;
  static SupabaseService get instance => _instance ??= SupabaseService._();

  SupabaseService._();

  static String supabaseUrl = '';
  static String supabaseAnonKey = '';

  // Initialize Supabase - call this in main()
  static Future<void> initialize() async {
    try {
      // Try to load from env.json first
      final String jsonString = await rootBundle.loadString('env.json');
      final Map<String, dynamic> config = json.decode(jsonString);

      supabaseUrl = config['SUPABASE_URL'] ?? '';
      supabaseAnonKey = config['SUPABASE_ANON_KEY'] ?? '';

      // Fallback to dart-define if env.json doesn't have valid values
      if (supabaseUrl.isEmpty ||
          supabaseUrl.contains('your-') ||
          supabaseUrl.contains('Real value exists')) {
        supabaseUrl =
            const String.fromEnvironment('SUPABASE_URL', defaultValue: '');
      }
      if (supabaseAnonKey.isEmpty ||
          supabaseAnonKey.contains('your-') ||
          supabaseAnonKey.contains('Real value exists')) {
        supabaseAnonKey =
            const String.fromEnvironment('SUPABASE_ANON_KEY', defaultValue: '');
      }
    } catch (e) {
      // If env.json loading fails, use dart-define
      supabaseUrl =
          const String.fromEnvironment('SUPABASE_URL', defaultValue: '');
      supabaseAnonKey =
          const String.fromEnvironment('SUPABASE_ANON_KEY', defaultValue: '');
    }

    if (supabaseUrl.isEmpty || supabaseAnonKey.isEmpty) {
      throw Exception(
          'SUPABASE_URL and SUPABASE_ANON_KEY must be defined in env.json or using --dart-define.');
    }

    await Supabase.initialize(
      url: supabaseUrl,
      anonKey: supabaseAnonKey,
    );
  }

  // Get Supabase client
  SupabaseClient get client => Supabase.instance.client;
}
