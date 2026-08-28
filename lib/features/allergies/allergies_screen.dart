import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:pet_health/core/theme/app_colors.dart';
import 'package:pet_health/data/providers/app_providers.dart';
import 'package:pet_health/shared/models/allergy_condition.dart';
import 'package:pet_health/shared/widgets/common_widgets.dart';
import 'package:uuid/uuid.dart';

class AllergiesScreen extends ConsumerWidget {
  const AllergiesScreen({super.key, required this.petId});

  final String petId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final itemsAsync = ref.watch(allergiesProvider(petId));

    return AppScaffold(
      title: 'Allergies & conditions',
      floatingActionButton: FloatingActionButton(
        onPressed: () => _showForm(context, ref),
        child: const Icon(Icons.add),
      ),
      body: itemsAsync.when(
        loading: () => const LoadingView(),
        error: (e, _) => ErrorView(message: e.toString()),
        data: (items) {
          if (items.isEmpty) {
            return const EmptyState(
              icon: Icons.warning_amber,
              title: 'Nothing listed yet',
              subtitle: 'Add allergies and chronic conditions for quick reference.',
            );
          }
          return Padding(
            padding: const EdgeInsets.all(16),
            child: Wrap(
            spacing: 8,
            runSpacing: 8,
            children: items.map((item) {
              return InputChip(
                label: Text(item.label),
                avatar: Icon(
                  item.type == AllergyConditionType.allergy
                      ? Icons.no_food
                      : Icons.healing,
                  size: 18,
                  color: AppColors.terracotta,
                ),
                onPressed: () => _showForm(context, ref, existing: item),
                onDeleted: () async {
                  await ref.read(allergyRepositoryProvider).delete(item.id);
                  ref.invalidate(allergiesProvider(petId));
                },
              );
            }).toList(),
            ),
          );
        },
      ),
    );
  }

  Future<void> _showForm(
    BuildContext context,
    WidgetRef ref, {
    AllergyCondition? existing,
  }) async {
    final labelCtrl = TextEditingController(text: existing?.label ?? '');
    final notesCtrl = TextEditingController(text: existing?.notes ?? '');
    var type = existing?.type ?? AllergyConditionType.allergy;

    await showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setSheetState) => Padding(
          padding: EdgeInsets.only(
            left: 16, right: 16, top: 16,
            bottom: MediaQuery.of(ctx).viewInsets.bottom + 16,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(existing == null ? 'Add item' : 'Edit item',
                  style: Theme.of(ctx).textTheme.titleLarge),
              const SizedBox(height: 16),
              SegmentedButton<AllergyConditionType>(
                segments: const [
                  ButtonSegment(value: AllergyConditionType.allergy, label: Text('Allergy')),
                  ButtonSegment(value: AllergyConditionType.condition, label: Text('Condition')),
                ],
                selected: {type},
                onSelectionChanged: (s) => setSheetState(() => type = s.first),
              ),
              const SizedBox(height: 16),
              TextField(controller: labelCtrl, decoration: const InputDecoration(labelText: 'Label *')),
              TextField(controller: notesCtrl, decoration: const InputDecoration(labelText: 'Notes'), maxLines: 2),
              const SizedBox(height: 16),
              FilledButton(
                onPressed: () async {
                  if (labelCtrl.text.trim().isEmpty) return;
                  final item = AllergyCondition(
                    id: existing?.id ?? const Uuid().v4(),
                    petId: petId,
                    type: type,
                    label: labelCtrl.text.trim(),
                    notes: notesCtrl.text.trim().isEmpty ? null : notesCtrl.text.trim(),
                  );
                  await ref.read(allergyRepositoryProvider).save(item);
                  ref.invalidate(allergiesProvider(petId));
                  if (ctx.mounted) Navigator.pop(ctx);
                },
                child: const Text('Save'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
