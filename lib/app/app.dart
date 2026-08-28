import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:pet_health/app/router.dart';
import 'package:pet_health/core/constants/app_strings.dart';
import 'package:pet_health/core/theme/app_theme.dart';

class PetHealthApp extends ConsumerWidget {
  const PetHealthApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final router = ref.watch(routerProvider);

    return MaterialApp.router(
      title: AppStrings.appName,
      theme: AppTheme.light,
      routerConfig: router,
      debugShowCheckedModeBanner: false,
    );
  }
}
