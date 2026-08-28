import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:pet_health/core/services/notification_service.dart';
import 'package:pet_health/data/providers/app_providers.dart';
import 'package:pet_health/shared/models/medication_record.dart';
import 'package:pet_health/shared/models/vaccination_record.dart';
import 'package:pet_health/shared/widgets/common_widgets.dart';
import 'package:uuid/uuid.dart';

class MedicationsScreen extends ConsumerWidget {
  const MedicationsScreen({super.key, required this.petId});

  final String petId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final medsAsync = ref.watch(medicationsProvider(petId));

    return DefaultTabController(
      length: 2,
      child: AppScaffold(
        title: 'Medications',
        body: Column(
          children: [
            const TabBar(
              tabs: [
                Tab(text: 'Active'),
                Tab(text: 'Past'),
              ],
            ),
            Expanded(
              child: medsAsync.when(
                loading: () => const LoadingView(),
                error: (e, _) => ErrorView(message: e.toString()),
                data: (meds) => TabBarView(
                  children: [
                    _MedList(petId: petId, meds: meds.where((m) => m.isActive).toList()),
                    _MedList(petId: petId, meds: meds.where((m) => !m.isActive).toList(), showTaken: false),
                  ],
                ),
              ),
            ),
          ],
        ),
        floatingActionButton: FloatingActionButton(
          onPressed: () => _showForm(context, ref),
          child: const Icon(Icons.add),
        ),
      ),
    );
  }

  Future<void> _showForm(
    BuildContext context,
    WidgetRef ref, {
    MedicationRecord? existing,
  }) async {
    final nameCtrl = TextEditingController(text: existing?.medName ?? '');
    final dosageCtrl = TextEditingController(text: existing?.dosage ?? '');
    final freqCtrl = TextEditingController(text: existing?.frequency ?? '');
    final notesCtrl = TextEditingController(text: existing?.notes ?? '');
    DateTime startDate = existing?.startDate ?? DateTime.now();
    DateTime? endDate = existing?.endDate;
    TimeOfDay reminderTime = existing?.reminderTime != null
        ? TimeOfDay.fromDateTime(existing!.reminderTime!)
        : const TimeOfDay(hour: 9, minute: 0);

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
              Text(existing == null ? 'Add medication' : 'Edit medication',
                  style: Theme.of(ctx).textTheme.titleLarge),
              const SizedBox(height: 16),
              TextField(controller: nameCtrl, decoration: const InputDecoration(labelText: 'Medication *')),
              TextField(controller: dosageCtrl, decoration: const InputDecoration(labelText: 'Dosage *')),
              TextField(controller: freqCtrl, decoration: const InputDecoration(labelText: 'Frequency *')),
              ListTile(
                contentPadding: EdgeInsets.zero,
                title: const Text('Daily reminder'),
                subtitle: Text(reminderTime.format(ctx)),
                onTap: () async {
                  final t = await showTimePicker(context: ctx, initialTime: reminderTime);
                  if (t != null) setSheetState(() => reminderTime = t);
                },
              ),
              TextField(controller: notesCtrl, decoration: const InputDecoration(labelText: 'Notes'), maxLines: 2),
              const SizedBox(height: 16),
              FilledButton(
                onPressed: () async {
                  if (nameCtrl.text.trim().isEmpty) return;
                  final now = DateTime.now();
                  final reminder = DateTime(now.year, now.month, now.day,
                      reminderTime.hour, reminderTime.minute);
                  final record = MedicationRecord(
                    id: existing?.id ?? const Uuid().v4(),
                    petId: petId,
                    medName: nameCtrl.text.trim(),
                    dosage: dosageCtrl.text.trim(),
                    frequency: freqCtrl.text.trim(),
                    startDate: startDate,
                    endDate: endDate,
                    notes: notesCtrl.text.trim().isEmpty ? null : notesCtrl.text.trim(),
                    reminderTime: reminder,
                    source: existing?.source ?? RecordSource.manual,
                  );
                  await ref.read(medicationRepositoryProvider).save(record);
                  if (ref.read(notificationsEnabledProvider)) {
                    await NotificationService.instance.scheduleReminder(
                      id: record.id.hashCode,
                      title: 'Medication: ${record.medName}',
                      body: '${record.dosage} · ${record.frequency}',
                      scheduledAt: reminder,
                    );
                  }
                  ref.invalidate(medicationsProvider(petId));
                  ref.invalidate(remindersProvider);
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

class _MedList extends ConsumerWidget {
  const _MedList({required this.petId, required this.meds, this.showTaken = true});

  final String petId;
  final List<MedicationRecord> meds;
  final bool showTaken;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    if (meds.isEmpty) {
      return const EmptyState(
        icon: Icons.medication,
        title: 'No medications',
        subtitle: 'Track active and past medications here.',
      );
    }

    return ListView.builder(
      itemCount: meds.length,
      itemBuilder: (_, i) {
        final m = meds[i];
        return RecordCard(
          title: m.medName,
          subtitle: '${m.dosage} · ${m.frequency}',
          trailing: showTaken
              ? TextButton(
                  onPressed: () async {
                    await ref.read(medicationRepositoryProvider).markTaken(m);
                    ref.invalidate(medicationsProvider(petId));
                    if (context.mounted) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(content: Text('${m.medName} marked as taken')),
                      );
                    }
                  },
                  child: const Text('Taken'),
                )
              : null,
        );
      },
    );
  }
}
