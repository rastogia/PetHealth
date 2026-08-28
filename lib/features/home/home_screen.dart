import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:pet_health/core/constants/app_strings.dart';
import 'package:pet_health/core/theme/app_colors.dart';
import 'package:pet_health/data/providers/app_providers.dart';
import 'package:pet_health/shared/widgets/common_widgets.dart';

class HomeScreen extends ConsumerWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final petsAsync = ref.watch(petsProvider);
    final remindersAsync = ref.watch(remindersProvider);
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(
        title: const Text(AppStrings.appName),
        actions: [
          IconButton(
            icon: Badge(
              isLabelVisible: remindersAsync.maybeWhen(
                data: (r) => r.isNotEmpty,
                orElse: () => false,
              ),
              child: const Icon(Icons.notifications_outlined),
            ),
            onPressed: () => context.push('/reminders'),
          ),
          IconButton(
            icon: const Icon(Icons.settings_outlined),
            onPressed: () => context.push('/settings'),
          ),
        ],
      ),
      body: petsAsync.when(
        loading: () => const LoadingView(),
        error: (e, _) => ErrorView(message: e.toString(), onRetry: () => ref.invalidate(petsProvider)),
        data: (pets) {
          if (pets.isEmpty) {
            return Padding(
              padding: const EdgeInsets.all(24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(AppStrings.tagline, style: theme.textTheme.bodyLarge?.copyWith(color: AppColors.warmGray)),
                  const Spacer(),
                  const EmptyState(
                    icon: Icons.pets,
                    title: AppStrings.emptyPetsTitle,
                    subtitle: AppStrings.emptyPetsSubtitle,
                  ),
                  const Spacer(),
                ],
              ),
            );
          }

          final dueCount = remindersAsync.maybeWhen(
            data: (r) => r.where((i) => i.isDueSoon || i.isOverdue).length,
            orElse: () => 0,
          );

          return RefreshIndicator(
            onRefresh: () async {
              ref.invalidate(petsProvider);
              ref.invalidate(remindersProvider);
            },
            child: ListView(
              padding: const EdgeInsets.all(16),
              children: [
                if (dueCount > 0)
                  Card(
                    color: AppColors.forestGreen.withOpacity(0.1),
                    child: ListTile(
                      leading: const Icon(Icons.event, color: AppColors.forestGreen),
                      title: Text('$dueCount upcoming reminder${dueCount == 1 ? '' : 's'}'),
                      trailing: const Icon(Icons.chevron_right),
                      onTap: () => context.push('/reminders'),
                    ),
                  ),
                const SizedBox(height: 8),
                Text('Your pets', style: theme.textTheme.titleLarge),
                const SizedBox(height: 8),
                ...pets.map((pet) {
                  return Card(
                    margin: const EdgeInsets.only(bottom: 12),
                    child: InkWell(
                      borderRadius: BorderRadius.circular(16),
                      onTap: () => context.push('/pet/${pet.id}'),
                      child: Padding(
                        padding: const EdgeInsets.all(16),
                        child: Row(
                          children: [
                            PetAvatar(photoPath: pet.photoPath, size: 64),
                            const SizedBox(width: 16),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(pet.name, style: theme.textTheme.titleLarge),
                                  Text(
                                    '${pet.species}${pet.breed != null ? ' · ${pet.breed}' : ''}',
                                    style: theme.textTheme.bodyMedium,
                                  ),
                                  if (pet.weightCurrent != null)
                                    Text(
                                      '${pet.weightCurrent} kg',
                                      style: theme.textTheme.bodyMedium,
                                    ),
                                ],
                              ),
                            ),
                            const Icon(Icons.chevron_right),
                          ],
                        ),
                      ),
                    ),
                  );
                }),
              ],
            ),
          );
        },
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => context.push('/add-pet'),
        icon: const Icon(Icons.add),
        label: const Text(AppStrings.addPet),
      ),
    );
  }
}
