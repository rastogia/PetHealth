import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:pet_health/data/providers/app_providers.dart';
import 'package:pet_health/features/allergies/allergies_screen.dart';
import 'package:pet_health/features/auth/auth_screen.dart';
import 'package:pet_health/features/export/export_screen.dart';
import 'package:pet_health/features/home/home_screen.dart';
import 'package:pet_health/features/medications/medications_screen.dart';
import 'package:pet_health/features/onboarding/add_pet_screen.dart';
import 'package:pet_health/features/pets/pet_profile_screen.dart';
import 'package:pet_health/features/reminders/reminders_screen.dart';
import 'package:pet_health/features/scan/scan_screen.dart';
import 'package:pet_health/features/settings/settings_screen.dart';
import 'package:pet_health/features/vaccinations/vaccinations_screen.dart';
import 'package:pet_health/features/vet_visits/vet_visits_screen.dart';
import 'package:pet_health/features/weight/weight_screen.dart';

final routerProvider = Provider<GoRouter>((ref) {
  final auth = ref.watch(authProvider);

  return GoRouter(
    initialLocation: '/',
    redirect: (context, state) {
      final isAuth = auth.isAuthenticated;
      final path = state.matchedLocation;
      final isAuthRoute = path == '/auth';

      if (!isAuth && !isAuthRoute) return '/auth';
      if (isAuth && isAuthRoute) return '/';
      return null;
    },
    routes: [
      GoRoute(path: '/auth', builder: (_, __) => const AuthScreen()),
      GoRoute(path: '/', builder: (_, __) => const HomeScreen()),
      GoRoute(path: '/add-pet', builder: (_, __) => const AddPetScreen()),
      GoRoute(
        path: '/pet/:id',
        builder: (_, state) => PetProfileScreen(petId: state.pathParameters['id']!),
      ),
      GoRoute(
        path: '/pet/:id/vaccinations',
        builder: (_, state) => VaccinationsScreen(petId: state.pathParameters['id']!),
      ),
      GoRoute(
        path: '/pet/:id/medications',
        builder: (_, state) => MedicationsScreen(petId: state.pathParameters['id']!),
      ),
      GoRoute(
        path: '/pet/:id/vet-visits',
        builder: (_, state) => VetVisitsScreen(petId: state.pathParameters['id']!),
      ),
      GoRoute(
        path: '/pet/:id/allergies',
        builder: (_, state) => AllergiesScreen(petId: state.pathParameters['id']!),
      ),
      GoRoute(
        path: '/pet/:id/weight',
        builder: (_, state) => WeightScreen(petId: state.pathParameters['id']!),
      ),
      GoRoute(
        path: '/pet/:id/export',
        builder: (_, state) => ExportScreen(petId: state.pathParameters['id']!),
      ),
      GoRoute(
        path: '/pet/:id/scan',
        builder: (_, state) => ScanScreen(petId: state.pathParameters['id']!),
      ),
      GoRoute(path: '/reminders', builder: (_, __) => const RemindersScreen()),
      GoRoute(path: '/settings', builder: (_, __) => const SettingsScreen()),
    ],
  );
});
