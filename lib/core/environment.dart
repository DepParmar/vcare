import 'package:flutter_dotenv/flutter_dotenv.dart';

/// Environment configuration class for accessing environment variables
class Environment {
  /// Private constructor to prevent instantiation
  Environment._();

  /// The Supabase URL from environment variables
  static String get supabaseUrl {
    return dotenv.env['SUPABASE_URL'] ?? 
      throw Exception('SUPABASE_URL not found in .env file');
  }

  /// The Supabase anonymous key from environment variables
  static String get supabaseAnonKey {
    return dotenv.env['SUPABASE_ANON_KEY'] ?? 
      throw Exception('SUPABASE_ANON_KEY not found in .env file');
  }

  /// The Supabase service role key from environment variables (for admin operations)
  static String get supabaseServiceRoleKey {
    return dotenv.env['SUPABASE_SERVICE_ROLE_KEY'] ?? 
      throw Exception('SUPABASE_SERVICE_ROLE_KEY not found in .env file');
  }

  /// Load environment variables from .env file
  static Future<void> load() async {
    await dotenv.load();
  }
}