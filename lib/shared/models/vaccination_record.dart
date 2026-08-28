enum RecordSource { manual, scanned }

class VaccinationRecord {
  const VaccinationRecord({
    required this.id,
    required this.petId,
    required this.vaccineName,
    required this.dateGiven,
    this.nextDueDate,
    this.vetClinicName,
    this.notes,
    this.attachmentUrl,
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
  final String? attachmentUrl;
  final RecordSource source;
  final double? ocrConfidence;
}
