import 'dart:io';

import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:image_picker/image_picker.dart';
import 'package:intl/intl.dart';
import 'package:pet_health/core/config/app_config.dart';
import 'package:pet_health/data/providers/app_providers.dart';
import 'package:pet_health/shared/models/medication_record.dart';
import 'package:pet_health/shared/models/scan_result.dart';
import 'package:pet_health/shared/models/vaccination_record.dart';
import 'package:pet_health/shared/models/vet_visit_record.dart';
import 'package:pet_health/shared/widgets/common_widgets.dart';
import 'package:uuid/uuid.dart';

class ScanScreen extends ConsumerStatefulWidget {
  const ScanScreen({super.key, required this.petId});

  final String petId;

  @override
  ConsumerState<ScanScreen> createState() => _ScanScreenState();
}

class _ScanScreenState extends ConsumerState<ScanScreen> {
  ScanDocumentType _docType = ScanDocumentType.vaccination;
  ScanResult? _result;
  File? _file;
  bool _loading = false;
  String? _error;

  static const _disclaimer =
      'Scanned documents are processed by a third-party AI service to extract '
      'details automatically. You review and confirm before saving.';

  Future<void> _pickImage(ImageSource source) async {
    final picker = ImagePicker();
    final picked = await picker.pickImage(source: source);
    if (picked != null) await _process(File(picked.path));
  }

  Future<void> _pickPdf() async {
    final result = await FilePicker.platform.pickFiles(type: FileType.custom, allowedExtensions: ['pdf', 'jpg', 'jpeg', 'png']);
    if (result?.files.single.path != null) {
      await _process(File(result!.files.single.path!));
    }
  }

  Future<void> _process(File file) async {
    setState(() {
      _loading = true;
      _error = null;
      _file = file;
    });

    try {
      if (!AppConfig.isGeminiConfigured) {
        setState(() {
          _result = ScanResult(
            documentType: _docType,
            notes: 'Gemini not configured — enter details manually below.',
          );
        });
        return;
      }

      final result = await ref.read(geminiScanServiceProvider).parseDocument(
            file: file,
            hint: _docType,
          );
      setState(() => _result = result);
    } catch (e) {
      setState(() => _error = e.toString());
    } finally {
      setState(() => _loading = false);
    }
  }

  Future<void> _saveReviewed() async {
    final r = _result;
    if (r == null) return;

    switch (r.documentType) {
      case ScanDocumentType.vaccination:
        await ref.read(vaccinationRepositoryProvider).save(VaccinationRecord(
              id: const Uuid().v4(),
              petId: widget.petId,
              vaccineName: r.vaccineName ?? 'Unknown vaccine',
              dateGiven: r.dateGiven ?? DateTime.now(),
              nextDueDate: r.nextDueDate,
              vetClinicName: r.clinicName,
              notes: r.notes,
              source: RecordSource.scanned,
              ocrConfidence: r.confidence,
            ));
        ref.invalidate(vaccinationsProvider(widget.petId));
      case ScanDocumentType.medication:
        await ref.read(medicationRepositoryProvider).save(MedicationRecord(
              id: const Uuid().v4(),
              petId: widget.petId,
              medName: r.medName ?? 'Unknown medication',
              dosage: r.dosage ?? '',
              frequency: r.frequency ?? '',
              startDate: r.dateGiven ?? DateTime.now(),
              notes: r.notes,
              source: RecordSource.scanned,
              ocrConfidence: r.confidence,
            ));
        ref.invalidate(medicationsProvider(widget.petId));
      case ScanDocumentType.vetVisit:
        await ref.read(vetVisitRepositoryProvider).save(VetVisitRecord(
              id: const Uuid().v4(),
              petId: widget.petId,
              visitDate: r.dateGiven ?? DateTime.now(),
              clinicName: r.clinicName,
              reason: r.visitReason,
              notes: r.notes,
              attachmentPaths: _file != null ? [_file!.path] : [],
            ));
        ref.invalidate(vetVisitsProvider(widget.petId));
      case ScanDocumentType.unknown:
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Could not determine document type')),
          );
        }
        return;
    }

    ref.invalidate(remindersProvider);
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Record saved after your review')),
      );
      context.pop();
    }
  }

  @override
  Widget build(BuildContext context) {
    return AppScaffold(
      title: 'Scan document',
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          const Icon(Icons.info_outline, size: 20),
          const SizedBox(height: 8),
          Text(_disclaimer, style: Theme.of(context).textTheme.bodyMedium),
          const SizedBox(height: 24),
          SegmentedButton<ScanDocumentType>(
            segments: const [
              ButtonSegment(value: ScanDocumentType.vaccination, label: Text('Vaccine')),
              ButtonSegment(value: ScanDocumentType.medication, label: Text('Rx')),
              ButtonSegment(value: ScanDocumentType.vetVisit, label: Text('Visit')),
            ],
            selected: {_docType},
            onSelectionChanged: (s) => setState(() => _docType = s.first),
          ),
          const SizedBox(height: 24),
          Row(
            children: [
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: _loading ? null : () => _pickImage(ImageSource.camera),
                  icon: const Icon(Icons.camera_alt),
                  label: const Text('Camera'),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: _loading ? null : () => _pickImage(ImageSource.gallery),
                  icon: const Icon(Icons.photo),
                  label: const Text('Gallery'),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          OutlinedButton.icon(
            onPressed: _loading ? null : _pickPdf,
            icon: const Icon(Icons.picture_as_pdf),
            label: const Text('Pick file (PDF/image)'),
          ),
          if (_loading) ...[
            const SizedBox(height: 32),
            const LoadingView(),
          ],
          if (_error != null) ...[
            const SizedBox(height: 16),
            Text(_error!, style: const TextStyle(color: Colors.red)),
          ],
          if (_result != null && !_loading) ...[
            const SizedBox(height: 32),
            Text('Review before saving', style: Theme.of(context).textTheme.titleLarge),
            const SizedBox(height: 12),
            _ReviewField(label: 'Type', value: _result!.documentType.name),
            if (_result!.vaccineName != null)
              _ReviewField(label: 'Vaccine', value: _result!.vaccineName!),
            if (_result!.medName != null)
              _ReviewField(label: 'Medication', value: _result!.medName!),
            if (_result!.dosage != null)
              _ReviewField(label: 'Dosage', value: _result!.dosage!),
            if (_result!.frequency != null)
              _ReviewField(label: 'Frequency', value: _result!.frequency!),
            if (_result!.clinicName != null)
              _ReviewField(label: 'Clinic', value: _result!.clinicName!),
            if (_result!.dateGiven != null)
              _ReviewField(label: 'Date', value: DateFormat.yMMMd().format(_result!.dateGiven!)),
            if (_result!.nextDueDate != null)
              _ReviewField(label: 'Next due', value: DateFormat.yMMMd().format(_result!.nextDueDate!)),
            if (_result!.confidence != null)
              _ReviewField(label: 'Confidence', value: '${(_result!.confidence! * 100).toStringAsFixed(0)}%'),
            const SizedBox(height: 24),
            FilledButton(
              onPressed: _saveReviewed,
              child: const Text('Confirm & save'),
            ),
          ],
        ],
      ),
    );
  }
}

class _ReviewField extends StatelessWidget {
  const _ReviewField({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(width: 100, child: Text(label, style: Theme.of(context).textTheme.bodyMedium)),
          Expanded(child: Text(value, style: const TextStyle(fontWeight: FontWeight.w600))),
        ],
      ),
    );
  }
}
