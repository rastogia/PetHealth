import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:image_picker/image_picker.dart';
import 'package:intl/intl.dart';
import 'package:pet_health/data/providers/app_providers.dart';
import 'package:pet_health/shared/models/vet_visit_record.dart';
import 'package:pet_health/shared/widgets/common_widgets.dart';
import 'package:uuid/uuid.dart';

class VetVisitsScreen extends ConsumerWidget {
  const VetVisitsScreen({super.key, required this.petId});

  final String petId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final visitsAsync = ref.watch(vetVisitsProvider(petId));
    final dateFmt = DateFormat.yMMMd();

    return AppScaffold(
      title: 'Vet visits',
      floatingActionButton: FloatingActionButton(
        onPressed: () => _showForm(context, ref),
        child: const Icon(Icons.add),
      ),
      body: visitsAsync.when(
        loading: () => const LoadingView(),
        error: (e, _) => ErrorView(message: e.toString()),
        data: (visits) {
          if (visits.isEmpty) {
            return const EmptyState(
              icon: Icons.local_hospital,
              title: 'No vet visits logged',
              subtitle: 'Keep a timeline of checkups and treatments.',
            );
          }
          return ListView.builder(
            itemCount: visits.length,
            itemBuilder: (_, i) {
              final v = visits[i];
              return RecordCard(
                title: v.reason ?? v.clinicName ?? 'Vet visit',
                subtitle: '${dateFmt.format(v.visitDate)}${v.clinicName != null ? ' · ${v.clinicName}' : ''}',
                trailing: v.attachmentPaths.isNotEmpty
                    ? const Icon(Icons.attach_file, size: 18)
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
    VetVisitRecord? existing,
  }) async {
    final reasonCtrl = TextEditingController(text: existing?.reason ?? '');
    final clinicCtrl = TextEditingController(text: existing?.clinicName ?? '');
    final notesCtrl = TextEditingController(text: existing?.notes ?? '');
    DateTime visitDate = existing?.visitDate ?? DateTime.now();
    var attachments = List<String>.from(existing?.attachmentPaths ?? []);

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
              Text(existing == null ? 'Log vet visit' : 'Edit visit',
                  style: Theme.of(ctx).textTheme.titleLarge),
              const SizedBox(height: 16),
              TextField(controller: reasonCtrl, decoration: const InputDecoration(labelText: 'Reason for visit')),
              TextField(controller: clinicCtrl, decoration: const InputDecoration(labelText: 'Clinic name')),
              ListTile(
                contentPadding: EdgeInsets.zero,
                title: const Text('Visit date'),
                subtitle: Text(DateFormat.yMMMd().format(visitDate)),
                onTap: () async {
                  final d = await showDatePicker(
                    context: ctx,
                    initialDate: visitDate,
                    firstDate: DateTime(2000),
                    lastDate: DateTime.now(),
                  );
                  if (d != null) setSheetState(() => visitDate = d);
                },
              ),
              TextField(controller: notesCtrl, decoration: const InputDecoration(labelText: 'Notes'), maxLines: 3),
              TextButton.icon(
                onPressed: () async {
                  final file = await ImagePicker().pickImage(source: ImageSource.gallery);
                  if (file != null) setSheetState(() => attachments.add(file.path));
                },
                icon: const Icon(Icons.attach_file),
                label: Text('Attachments (${attachments.length})'),
              ),
              const SizedBox(height: 16),
              FilledButton(
                onPressed: () async {
                  final record = VetVisitRecord(
                    id: existing?.id ?? const Uuid().v4(),
                    petId: petId,
                    visitDate: visitDate,
                    clinicName: clinicCtrl.text.trim().isEmpty ? null : clinicCtrl.text.trim(),
                    reason: reasonCtrl.text.trim().isEmpty ? null : reasonCtrl.text.trim(),
                    notes: notesCtrl.text.trim().isEmpty ? null : notesCtrl.text.trim(),
                    attachmentPaths: attachments,
                  );
                  await ref.read(vetVisitRepositoryProvider).save(record);
                  ref.invalidate(vetVisitsProvider(petId));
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
