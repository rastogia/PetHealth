import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:pet_health/app/app.dart';
import 'package:pet_health/core/config/app_config.dart';
import 'package:pet_health/core/services/notification_service.dart';
import 'package:pet_health/data/providers/app_providers.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await AppConfig.load();

  if (AppConfig.isSupabaseConfigured) {
    await Supabase.initialize(
      url: AppConfig.supabaseUrl!,
      anonKey: AppConfig.supabaseAnonKey!,
    );
  }

  await NotificationService.instance.initialize();
  final prefs = await SharedPreferences.getInstance();

  runApp(
    ProviderScope(
      overrides: [
        sharedPreferencesProvider.overrideWithValue(prefs),
      ],
      child: const PetHealthApp(),
    ),
  );
}
