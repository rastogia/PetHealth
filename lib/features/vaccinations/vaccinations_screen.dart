import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:pet_health/core/services/notification_service.dart';
import 'package:pet_health/data/providers/app_providers.dart';
import 'package:pet_health/shared/models/vaccination_record.dart';
import 'package:pet_health/shared/widgets/common_widgets.dart';
import 'package:uuid/uuid.dart';

class VaccinationsScreen extends ConsumerWidget {
  const VaccinationsScreen({super.key, required this.petId});

  final String petId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final vaccinesAsync = ref.watch(vaccinationsProvider(petId));
    final dateFmt = DateFormat.yMMMd();

    return AppScaffold(
      title: 'Vaccinations',
      floatingActionButton: FloatingActionButton(
        onPressed: () => _showForm(context, ref),
        child: const Icon(Icons.add),
      ),
      body: vaccinesAsync.when(
        loading: () => const LoadingView(),
        error: (e, _) => ErrorView(message: e.toString()),
        data: (records) {
          if (records.isEmpty) {
            return const EmptyState(
              icon: Icons.vaccines,
              title: 'No vaccinations yet',
              subtitle: 'Log vaccines to track due dates and get reminders.',
            );
          }
          return ListView.builder(
            itemCount: records.length,
            itemBuilder: (_, i) {
              final v = records[i];
              final due = v.nextDueDate != null ? 'Due ${dateFmt.format(v.nextDueDate!)}' : null;
              return RecordCard(
                title: v.vaccineName,
                subtitle: '${dateFmt.format(v.dateGiven)}${due != null ? ' · $due' : ''}',
                trailing: v.source == RecordSource.scanned
                    ? const Icon(Icons.document_scanner, size: 18)
                    : null,
                onTap: () => _showForm(context, ref, existing: v),
              );
            },
          );
        },
      ),
    );
  }

  Future<void> _showForm(
    BuildContext context,
    WidgetRef ref, {
    VaccinationRecord? existing,
  }) async {
    final nameCtrl = TextEditingController(text: existing?.vaccineName ?? '');
    final clinicCtrl = TextEditingController(text: existing?.vetClinicName ?? '');
    final notesCtrl = TextEditingController(text: existing?.notes ?? '');
    DateTime dateGiven = existing?.dateGiven ?? DateTime.now();
    DateTime? nextDue = existing?.nextDueDate;

    await showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      builder: (ctx) => Padding(
        padding: EdgeInsets.only(
          left: 16,
          right: 16,
          top: 16,
          bottom: MediaQuery.of(ctx).viewInsets.bottom + 16,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(existing == null ? 'Add vaccination' : 'Edit vaccination',
                style: Theme.of(ctx).textTheme.titleLarge),
            const SizedBox(height: 16),
            TextField(controller: nameCtrl, decoration: const InputDecoration(labelText: 'Vaccine name *')),
            const SizedBox(height: 12),
            TextField(controller: clinicCtrl, decoration: const InputDecoration(labelText: 'Clinic')),
            const SizedBox(height: 12),
            ListTile(
              contentPadding: EdgeInsets.zero,
              title: const Text('Date given'),
              subtitle: Text(DateFormat.yMMMd().format(dateGiven)),
              onTap: () async {
                final d = await showDatePicker(
                  context: ctx,
                  initialDate: dateGiven,
                  firstDate: DateTime(2000),
                  lastDate: DateTime.now().add(const Duration(days: 365)),
                );
                if (d != null) dateGiven = d;
              },
            ),
            ListTile(
              contentPadding: EdgeInsets.zero,
              title: const Text('Next due date'),
              subtitle: Text(nextDue != null ? DateFormat.yMMMd().format(nextDue!) : 'Not set'),
              onTap: () async {
                final d = await showDatePicker(
                  context: ctx,
                  initialDate: nextDue ?? DateTime.now().add(const Duration(days: 365)),
                  firstDate: DateTime.now(),
                  lastDate: DateTime.now().add(const Duration(days: 365 * 5)),
                );
                if (d != null) nextDue = d;
              },
            ),
            TextField(controller: notesCtrl, decoration: const InputDecoration(labelText: 'Notes'), maxLines: 2),
            const SizedBox(height: 16),
            Row(
              children: [
                if (existing != null)
                  TextButton(
                    onPressed: () async {
                      await ref.read(vaccinationRepositoryProvider).delete(existing.id);
                      ref.invalidate(vaccinationsProvider(petId));
                      if (ctx.mounted) Navigator.pop(ctx);
                    },
                    child: const Text('Delete', style: TextStyle(color: Colors.red)),
                  ),
                const Spacer(),
                FilledButton(
                  onPressed: () async {
                    if (nameCtrl.text.trim().isEmpty) return;
                    final record = VaccinationRecord(
                      id: existing?.id ?? const Uuid().v4(),
                      petId: petId,
                      vaccineName: nameCtrl.text.trim(),
                      dateGiven: dateGiven,
                      nextDueDate: nextDue,
                      vetClinicName: clinicCtrl.text.trim().isEmpty ? null : clinicCtrl.text.trim(),
                      notes: notesCtrl.text.trim().isEmpty ? null : notesCtrl.text.trim(),
                      source: existing?.source ?? RecordSource.manual,
                      ocrConfidence: existing?.ocrConfidence,
                    );
                    await ref.read(vaccinationRepositoryProvider).save(record);
                    if (nextDue != null && ref.read(notificationsEnabledProvider)) {
                      await NotificationService.instance.scheduleReminder(
                        id: record.id.hashCode,
                        title: 'Vaccination due: ${record.vaccineName}',
                        body: 'Due on ${DateFormat.yMMMd().format(nextDue!)}',
                        scheduledAt: nextDue!.subtract(const Duration(days: 3)),
                      );
                    }
                    ref.invalidate(vaccinationsProvider(petId));
                    ref.invalidate(remindersProvider);
                    if (ctx.mounted) Navigator.pop(ctx);
                  },
                  child: const Text('Save'),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
