import 'package:flutter_dotenv/flutter_dotenv.dart';

abstract final class AppConfig {
  static bool _loaded = false;
  static bool _dotenvReady = false;

  static Future<void> load() async {
    if (_loaded) return;
    try {
      await dotenv.load(fileName: '.env');
      _dotenvReady = true;
    } catch (_) {
      // .env is optional — local-only mode works without it
    }
    _loaded = true;
  }

  static String? get supabaseUrl => _env('SUPABASE_URL');
  static String? get supabaseAnonKey => _env('SUPABASE_ANON_KEY');
  static String? get geminiApiKey => _env('GEMINI_API_KEY');

  static bool get isSupabaseConfigured =>
      supabaseUrl != null &&
      supabaseAnonKey != null &&
      supabaseUrl!.isNotEmpty &&
      supabaseAnonKey!.isNotEmpty &&
      !supabaseUrl!.contains('your-project');

  static bool get isGeminiConfigured =>
      geminiApiKey != null &&
      geminiApiKey!.isNotEmpty &&
      geminiApiKey != 'your-gemini-api-key';

  static String? _env(String key) {
    if (!_dotenvReady) return null;
    final value = dotenv.maybeGet(key);
    if (value == null || value.isEmpty) return null;
    return value;
  }
}
