import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:pet_health/core/config/app_config.dart';
import 'package:pet_health/core/database/database_helper.dart';
import 'package:pet_health/core/services/gemini_scan_service.dart';
import 'package:pet_health/core/services/pdf_export_service.dart';
import 'package:pet_health/core/services/supabase_sync_service.dart';
import 'package:pet_health/data/repositories/repositories.dart';
import 'package:pet_health/shared/models/allergy_condition.dart';
import 'package:pet_health/shared/models/medication_record.dart';
import 'package:pet_health/shared/models/pet.dart';
import 'package:pet_health/shared/models/reminder_item.dart';
import 'package:pet_health/shared/models/vaccination_record.dart';
import 'package:pet_health/shared/models/vet_visit_record.dart';
import 'package:pet_health/shared/models/weight_log.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

// --- Infrastructure ---

final databaseProvider = Provider<DatabaseHelper>((_) => DatabaseHelper.instance);

final petRepositoryProvider = Provider<PetRepository>(
  (ref) => PetRepository(ref.watch(databaseProvider)),
);

final vaccinationRepositoryProvider = Provider<VaccinationRepository>(
  (ref) => VaccinationRepository(ref.watch(databaseProvider)),
);

final medicationRepositoryProvider = Provider<MedicationRepository>(
  (ref) => MedicationRepository(ref.watch(databaseProvider)),
);

final vetVisitRepositoryProvider = Provider<VetVisitRepository>(
  (ref) => VetVisitRepository(ref.watch(databaseProvider)),
);

final allergyRepositoryProvider = Provider<AllergyRepository>(
  (ref) => AllergyRepository(ref.watch(databaseProvider)),
);

final weightRepositoryProvider = Provider<WeightRepository>(
  (ref) => WeightRepository(ref.watch(databaseProvider)),
);

final reminderServiceProvider = Provider<ReminderService>(
  (ref) => ReminderService(
    petRepo: ref.watch(petRepositoryProvider),
    vaccinationRepo: ref.watch(vaccinationRepositoryProvider),
    medicationRepo: ref.watch(medicationRepositoryProvider),
  ),
);

final geminiScanServiceProvider = Provider<GeminiScanService>(
  (_) => GeminiScanService(),
);

final pdfExportServiceProvider = Provider<PdfExportService>(
  (_) => PdfExportService(),
);

final supabaseSyncServiceProvider = Provider<SupabaseSyncService>(
  (ref) => SupabaseSyncService(ref.watch(databaseProvider)),
);

// --- Auth ---

class AuthState {
  const AuthState({this.userId, this.phone, this.isLoading = false});

  final String? userId;
  final String? phone;
  final bool isLoading;

  bool get isAuthenticated => userId != null;

  AuthState copyWith({String? userId, String? phone, bool? isLoading}) {
    return AuthState(
      userId: userId ?? this.userId,
      phone: phone ?? this.phone,
      isLoading: isLoading ?? this.isLoading,
    );
  }
}

class AuthNotifier extends StateNotifier<AuthState> {
  AuthNotifier(this._prefs) : super(const AuthState()) {
    _restore();
  }

  final SharedPreferences _prefs;
  static const _userIdKey = 'local_user_id';
  static const _phoneKey = 'user_phone';

  void _restore() {
    final userId = _prefs.getString(_userIdKey);
    final phone = _prefs.getString(_phoneKey);
    if (userId != null) {
      state = AuthState(userId: userId, phone: phone);
    }
  }

  Future<void> signInLocal() async {
    state = state.copyWith(isLoading: true);
    final userId = _prefs.getString(_userIdKey) ?? 'local-${DateTime.now().millisecondsSinceEpoch}';
    await _prefs.setString(_userIdKey, userId);
    state = AuthState(userId: userId);
  }

  Future<void> signInWithPhone(String phone) async {
    state = state.copyWith(isLoading: true);
    if (AppConfig.isSupabaseConfigured) {
      await Supabase.instance.client.auth.signInWithOtp(phone: phone);
      await _prefs.setString(_phoneKey, phone);
      state = AuthState(phone: phone, isLoading: false);
      return;
    }
    await signInLocal();
    await _prefs.setString(_phoneKey, phone);
    state = AuthState(userId: state.userId, phone: phone);
  }

  Future<void> verifyOtp(String phone, String otp) async {
    if (!AppConfig.isSupabaseConfigured) {
      await signInLocal();
      return;
    }
    final response = await Supabase.instance.client.auth.verifyOTP(
      phone: phone,
      token: otp,
      type: OtpType.sms,
    );
    final userId = response.user?.id;
    if (userId != null) {
      await _prefs.setString(_userIdKey, userId);
      state = AuthState(userId: userId, phone: phone);
    }
  }

  Future<void> signOut() async {
    if (AppConfig.isSupabaseConfigured) {
      await Supabase.instance.client.auth.signOut();
    }
    await _prefs.remove(_userIdKey);
    await _prefs.remove(_phoneKey);
    state = const AuthState();
  }
}

final sharedPreferencesProvider = Provider<SharedPreferences>((_) {
  throw UnimplementedError('SharedPreferences must be overridden at startup');
});

final authProvider = StateNotifierProvider<AuthNotifier, AuthState>((ref) {
  return AuthNotifier(ref.watch(sharedPreferencesProvider));
});

// --- Pets ---

final petsProvider = FutureProvider<List<Pet>>((ref) async {
  final userId = ref.watch(authProvider).userId;
  if (userId == null) return [];
  return ref.watch(petRepositoryProvider).getAll(userId);
});

final selectedPetIdProvider = StateProvider<String?>((_) => null);

final selectedPetProvider = FutureProvider<Pet?>((ref) async {
  final petId = ref.watch(selectedPetIdProvider);
  if (petId == null) return null;
  return ref.watch(petRepositoryProvider).getById(petId);
});

// --- Records by pet ---

final vaccinationsProvider = FutureProvider.family<List<VaccinationRecord>, String>(
  (ref, petId) => ref.watch(vaccinationRepositoryProvider).getByPet(petId),
);

final medicationsProvider = FutureProvider.family<List<MedicationRecord>, String>(
  (ref, petId) => ref.watch(medicationRepositoryProvider).getByPet(petId),
);

final vetVisitsProvider = FutureProvider.family<List<VetVisitRecord>, String>(
  (ref, petId) => ref.watch(vetVisitRepositoryProvider).getByPet(petId),
);

final allergiesProvider = FutureProvider.family<List<AllergyCondition>, String>(
  (ref, petId) => ref.watch(allergyRepositoryProvider).getByPet(petId),
);

final weightsProvider = FutureProvider.family<List<WeightLog>, String>(
  (ref, petId) => ref.watch(weightRepositoryProvider).getByPet(petId),
);

final remindersProvider = FutureProvider<List<ReminderItem>>((ref) async {
  final userId = ref.watch(authProvider).userId;
  if (userId == null) return [];
  return ref.watch(reminderServiceProvider).getUpcoming(userId);
});

// --- Settings ---

final notificationsEnabledProvider = StateNotifierProvider<BoolNotifier, bool>((ref) {
  return BoolNotifier(ref.watch(sharedPreferencesProvider), 'notifications_enabled', defaultValue: true);
});

final cloudBackupEnabledProvider = StateNotifierProvider<BoolNotifier, bool>((ref) {
  return BoolNotifier(ref.watch(sharedPreferencesProvider), 'cloud_backup_enabled', defaultValue: false);
});

class BoolNotifier extends StateNotifier<bool> {
  BoolNotifier(this._prefs, this._key, {required bool defaultValue})
      : super(_prefs.getBool(_key) ?? defaultValue);

  final SharedPreferences _prefs;
  final String _key;

  Future<void> set(bool value) async {
    state = value;
    await _prefs.setBool(_key, value);
  }
}
