enum RecordSource { manual, scanned }

extension RecordSourceX on RecordSource {
  static RecordSource fromString(String? value) {
    switch (value) {
      case 'scanned':
        return RecordSource.scanned;
      default:
        return RecordSource.manual;
    }
  }
}

class VaccinationRecord {
  const VaccinationRecord({
    required this.id,
    required this.petId,
    required this.vaccineName,
    required this.dateGiven,
    this.nextDueDate,
    this.vetClinicName,
    this.notes,
    this.attachmentPath,
    this.source = RecordSource.manual,
    this.ocrConfidence,
  });

  final String id;
  final String petId;
  final String vaccineName;
  final DateTime dateGiven;
  final DateTime? nextDueDate;
  final String? vetClinicName;
  final String? notes;
  final String? attachmentPath;
  final RecordSource source;
  final double? ocrConfidence;

  VaccinationRecord copyWith({
    String? id,
    String? petId,
    String? vaccineName,
    DateTime? dateGiven,
    DateTime? nextDueDate,
    String? vetClinicName,
    String? notes,
    String? attachmentPath,
    RecordSource? source,
    double? ocrConfidence,
  }) {
    return VaccinationRecord(
      id: id ?? this.id,
      petId: petId ?? this.petId,
      vaccineName: vaccineName ?? this.vaccineName,
      dateGiven: dateGiven ?? this.dateGiven,
      nextDueDate: nextDueDate ?? this.nextDueDate,
      vetClinicName: vetClinicName ?? this.vetClinicName,
      notes: notes ?? this.notes,
      attachmentPath: attachmentPath ?? this.attachmentPath,
      source: source ?? this.source,
      ocrConfidence: ocrConfidence ?? this.ocrConfidence,
    );
  }

  Map<String, dynamic> toMap() => {
        'id': id,
        'pet_id': petId,
        'vaccine_name': vaccineName,
        'date_given': dateGiven.toIso8601String(),
        'next_due_date': nextDueDate?.toIso8601String(),
        'vet_clinic_name': vetClinicName,
        'notes': notes,
        'attachment_path': attachmentPath,
        'source': source.name,
        'ocr_confidence': ocrConfidence,
      };

  factory VaccinationRecord.fromMap(Map<String, dynamic> map) =>
      VaccinationRecord(
        id: map['id'] as String,
        petId: map['pet_id'] as String,
        vaccineName: map['vaccine_name'] as String,
        dateGiven: DateTime.parse(map['date_given'] as String),
        nextDueDate: map['next_due_date'] != null
            ? DateTime.parse(map['next_due_date'] as String)
            : null,
        vetClinicName: map['vet_clinic_name'] as String?,
        notes: map['notes'] as String?,
        attachmentPath: map['attachment_path'] as String?,
        source: RecordSourceX.fromString(map['source'] as String?),
        ocrConfidence: (map['ocr_confidence'] as num?)?.toDouble(),
      );
}
