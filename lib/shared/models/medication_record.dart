import 'package:pet_health/shared/models/vaccination_record.dart';

class MedicationRecord {
  const MedicationRecord({
    required this.id,
    required this.petId,
    required this.medName,
    required this.dosage,
    required this.frequency,
    required this.startDate,
    this.endDate,
    this.notes,
    this.reminderTime,
    this.source = RecordSource.manual,
    this.ocrConfidence,
  });

  final String id;
  final String petId;
  final String medName;
  final String dosage;
  final String frequency;
  final DateTime startDate;
  final DateTime? endDate;
  final String? notes;
  final DateTime? reminderTime;
  final RecordSource source;
  final double? ocrConfidence;

  bool get isActive => endDate == null || endDate!.isAfter(DateTime.now());
}
