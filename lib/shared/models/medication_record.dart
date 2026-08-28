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
    this.lastTakenAt,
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
  final DateTime? lastTakenAt;

  bool get isActive =>
      endDate == null || endDate!.isAfter(DateTime.now());

  MedicationRecord copyWith({
    String? id,
    String? petId,
    String? medName,
    String? dosage,
    String? frequency,
    DateTime? startDate,
    DateTime? endDate,
    String? notes,
    DateTime? reminderTime,
    RecordSource? source,
    double? ocrConfidence,
    DateTime? lastTakenAt,
  }) {
    return MedicationRecord(
      id: id ?? this.id,
      petId: petId ?? this.petId,
      medName: medName ?? this.medName,
      dosage: dosage ?? this.dosage,
      frequency: frequency ?? this.frequency,
      startDate: startDate ?? this.startDate,
      endDate: endDate ?? this.endDate,
      notes: notes ?? this.notes,
      reminderTime: reminderTime ?? this.reminderTime,
      source: source ?? this.source,
      ocrConfidence: ocrConfidence ?? this.ocrConfidence,
      lastTakenAt: lastTakenAt ?? this.lastTakenAt,
    );
  }

  Map<String, dynamic> toMap() => {
        'id': id,
        'pet_id': petId,
        'med_name': medName,
        'dosage': dosage,
        'frequency': frequency,
        'start_date': startDate.toIso8601String(),
        'end_date': endDate?.toIso8601String(),
        'notes': notes,
        'reminder_time': reminderTime?.toIso8601String(),
        'source': source.name,
        'ocr_confidence': ocrConfidence,
        'last_taken_at': lastTakenAt?.toIso8601String(),
      };

  factory MedicationRecord.fromMap(Map<String, dynamic> map) =>
      MedicationRecord(
        id: map['id'] as String,
        petId: map['pet_id'] as String,
        medName: map['med_name'] as String,
        dosage: map['dosage'] as String,
        frequency: map['frequency'] as String,
        startDate: DateTime.parse(map['start_date'] as String),
        endDate: map['end_date'] != null
            ? DateTime.parse(map['end_date'] as String)
            : null,
        notes: map['notes'] as String?,
        reminderTime: map['reminder_time'] != null
            ? DateTime.parse(map['reminder_time'] as String)
            : null,
        source: RecordSourceX.fromString(map['source'] as String?),
        ocrConfidence: (map['ocr_confidence'] as num?)?.toDouble(),
        lastTakenAt: map['last_taken_at'] != null
            ? DateTime.parse(map['last_taken_at'] as String)
            : null,
      );
}
