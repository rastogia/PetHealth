import 'package:flutter_test/flutter_test.dart';
import 'package:pet_health/app/app.dart';
import 'package:pet_health/core/constants/app_strings.dart';

void main() {
  testWidgets('shows app name and empty pets state', (WidgetTester tester) async {
    await tester.pumpWidget(const PetHealthApp());

    expect(find.text(AppStrings.appName), findsOneWidget);
    expect(find.text(AppStrings.emptyPetsTitle), findsOneWidget);
    expect(find.text(AppStrings.addPet), findsOneWidget);
  });
}
