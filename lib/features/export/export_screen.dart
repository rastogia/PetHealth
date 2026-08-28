import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:pet_health/data/providers/app_providers.dart';
import 'package:pet_health/shared/widgets/common_widgets.dart';

class ExportScreen extends ConsumerWidget {
  const ExportScreen({super.key, required this.petId});

  final String petId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return AppScaffold(
      title: 'Export record',
      body: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Generate a PDF summary of this pet\'s health records to share with a vet, '
              'boarding facility, or during travel.',
              style: Theme.of(context).textTheme.bodyLarge,
            ),
            const SizedBox(height: 32),
            FilledButton.icon(
              onPressed: () => _export(context, ref),
              icon: const Icon(Icons.picture_as_pdf),
              label: const Text('Generate & share PDF'),
            ),
            const SizedBox(height: 16),
            Text(
              'Includes vaccinations, active medications, allergies, recent vet visits, and latest weight.',
              style: Theme.of(context).textTheme.bodyMedium,
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _export(BuildContext context, WidgetRef ref) async {
    try {
      final pet = await ref.read(petRepositoryProvider).getById(petId);
      if (pet == null) return;

      final vaccinations = await ref.read(vaccinationRepositoryProvider).getByPet(petId);
      final medications = await ref.read(medicationRepositoryProvider).getByPet(petId);
      final visits = await ref.read(vetVisitRepositoryProvider).getByPet(petId);
      final allergies = await ref.read(allergyRepositoryProvider).getByPet(petId);
      final weights = await ref.read(weightRepositoryProvider).getByPet(petId);

      await ref.read(pdfExportServiceProvider).sharePetSummary(
            pet: pet,
            vaccinations: vaccinations,
            medications: medications,
            visits: visits,
            allergies: allergies,
            weights: weights,
          );
    } catch (e) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Export failed: $e')),
        );
      }
    }
  }
}
