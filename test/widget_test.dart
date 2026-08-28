import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:pet_health/app/app.dart';
import 'package:pet_health/core/config/app_config.dart';
import 'package:pet_health/core/constants/app_strings.dart';
import 'package:pet_health/data/providers/app_providers.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    await AppConfig.load();
  });

  testWidgets('shows auth screen when not signed in', (WidgetTester tester) async {
    final prefs = await SharedPreferences.getInstance();

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          sharedPreferencesProvider.overrideWithValue(prefs),
        ],
        child: const PetHealthApp(),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Get started'), findsOneWidget);
  });

  testWidgets('shows home empty state after sign in', (WidgetTester tester) async {
    final prefs = await SharedPreferences.getInstance();

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          sharedPreferencesProvider.overrideWithValue(prefs),
          petsProvider.overrideWith((ref) async => []),
          remindersProvider.overrideWith((ref) async => []),
        ],
        child: const PetHealthApp(),
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.text('Get started'));
    await tester.pumpAndSettle();

    expect(find.text(AppStrings.emptyPetsTitle), findsOneWidget);
    expect(find.text(AppStrings.addPet), findsOneWidget);
  });
}
