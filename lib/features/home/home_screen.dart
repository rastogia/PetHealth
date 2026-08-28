import 'package:flutter/material.dart';
import 'package:pet_health/core/constants/app_strings.dart';
import 'package:pet_health/core/theme/app_colors.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(
        title: const Text(AppStrings.appName),
      ),
      body: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              AppStrings.tagline,
              style: theme.textTheme.bodyLarge?.copyWith(
                color: AppColors.warmGray,
              ),
            ),
            const Spacer(),
            Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(
                    Icons.pets,
                    size: 72,
                    color: AppColors.terracottaLight,
                  ),
                  const SizedBox(height: 24),
                  Text(
                    AppStrings.emptyPetsTitle,
                    style: theme.textTheme.headlineMedium,
                  ),
                  const SizedBox(height: 8),
                  Text(
                    AppStrings.emptyPetsSubtitle,
                    textAlign: TextAlign.center,
                    style: theme.textTheme.bodyMedium,
                  ),
                ],
              ),
            ),
            const Spacer(),
          ],
        ),
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () {
          // Phase 2: navigate to add-pet onboarding
        },
        icon: const Icon(Icons.add),
        label: const Text(AppStrings.addPet),
      ),
    );
  }
}
