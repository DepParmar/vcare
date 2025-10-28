import 'package:flutter_dotenv/flutter_dotenv.dart';

/// Environment configuration class for accessing environment variables
class Environment {
  /// Private constructor to prevent instantiation
  Environment._();

  /// The Supabase URL from environment variables
  static String get supabaseUrl {
    final url = dotenv.env['SUPABASE_URL'];
    if (url == null) {
      throw Exception('SUPABASE_URL not found in .env file');
    }
    return url;
  }

  /// The Supabase anonymous key from environment variables
  static String get supabaseAnonKey {
    final key = dotenv.env['SUPABASE_ANON_KEY'];
    if (key == null) {
      throw Exception('SUPABASE_ANON_KEY not found in .env file');
    }
    return key;
  }

  /// The Supabase service role key from environment variables (for admin operations)
  static String get supabaseServiceRoleKey {
    final key = dotenv.env['SUPABASE_SERVICE_ROLE_KEY'];
    if (key == null) {
      throw Exception('SUPABASE_SERVICE_ROLE_KEY not found in .env file');
    }
    return key;
  }

  /// Load environment variables from .env file
  static Future<void> load() async {
    await dotenv.load();
  }
}