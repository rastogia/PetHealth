import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:pet_health/core/theme/app_colors.dart';
import 'package:pet_health/data/providers/app_providers.dart';
import 'package:pet_health/features/onboarding/add_pet_screen.dart';
import 'package:pet_health/shared/models/pet.dart';
import 'package:pet_health/shared/widgets/common_widgets.dart';

class PetProfileScreen extends ConsumerWidget {
  const PetProfileScreen({super.key, required this.petId});

  final String petId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final petAsync = ref.watch(FutureProvider((ref) => ref.watch(petRepositoryProvider).getById(petId)));
    final theme = Theme.of(context);
    final dateFmt = DateFormat.yMMMd();

    return petAsync.when(
      loading: () => const AppScaffold(title: 'Pet profile', body: LoadingView()),
      error: (e, _) => AppScaffold(title: 'Pet profile', body: ErrorView(message: e.toString())),
      data: (pet) {
        if (pet == null) {
          return const AppScaffold(title: 'Pet profile', body: ErrorView(message: 'Pet not found'));
        }

        return AppScaffold(
          title: pet.name,
          actions: [
            IconButton(
              icon: const Icon(Icons.edit),
              onPressed: () => Navigator.of(context).push(
                MaterialPageRoute(builder: (_) => AddPetScreen(petId: petId)),
              ),
            ),
          ],
          body: ListView(
            padding: const EdgeInsets.all(16),
            children: [
              Center(
                child: Column(
                  children: [
                    PetAvatar(photoPath: pet.photoPath, size: 120),
                    const SizedBox(height: 12),
                    Text(pet.species, style: theme.textTheme.bodyLarge),
                    if (pet.breed != null) Text(pet.breed!, style: theme.textTheme.bodyMedium),
                  ],
                ),
              ),
              const SizedBox(height: 24),
              _InfoRow(label: 'Sex', value: pet.sex.label),
              _InfoRow(label: 'Sterilized', value: pet.sterilized ? 'Yes' : 'No'),
              if (pet.dateOfBirth != null)
                _InfoRow(label: 'DOB', value: dateFmt.format(pet.dateOfBirth!)),
              if (pet.weightCurrent != null)
                _InfoRow(label: 'Weight', value: '${pet.weightCurrent} kg'),
              const SizedBox(height: 16),
              Text('Health records', style: theme.textTheme.titleLarge),
              const SizedBox(height: 8),
              _NavTile(icon: Icons.vaccines, label: 'Vaccinations', onTap: () => context.push('/pet/$petId/vaccinations')),
              _NavTile(icon: Icons.medication, label: 'Medications', onTap: () => context.push('/pet/$petId/medications')),
              _NavTile(icon: Icons.local_hospital, label: 'Vet visits', onTap: () => context.push('/pet/$petId/vet-visits')),
              _NavTile(icon: Icons.warning_amber, label: 'Allergies & conditions', onTap: () => context.push('/pet/$petId/allergies')),
              _NavTile(icon: Icons.monitor_weight, label: 'Weight tracker', onTap: () => context.push('/pet/$petId/weight')),
              const Divider(height: 32),
              _NavTile(icon: Icons.document_scanner, label: 'Scan document', onTap: () => context.push('/pet/$petId/scan')),
              _NavTile(icon: Icons.picture_as_pdf, label: 'Export PDF', onTap: () => context.push('/pet/$petId/export')),
            ],
          ),
        );
      },
    );
  }
}

class _InfoRow extends StatelessWidget {
  const _InfoRow({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: Theme.of(context).textTheme.bodyMedium),
          Text(value, style: const TextStyle(fontWeight: FontWeight.w600)),
        ],
      ),
    );
  }
}

class _NavTile extends StatelessWidget {
  const _NavTile({required this.icon, required this.label, required this.onTap});

  final IconData icon;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.only(bottom: 8),
      child: ListTile(
        leading: Icon(icon, color: AppColors.terracotta),
        title: Text(label),
        trailing: const Icon(Icons.chevron_right),
        onTap: onTap,
      ),
    );
  }
}
