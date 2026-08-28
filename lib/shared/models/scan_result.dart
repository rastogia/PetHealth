enum ScanDocumentType { vaccination, medication, vetVisit, unknown }

class ScanResult {
  const ScanResult({
    required this.documentType,
    this.vaccineName,
    this.dateGiven,
    this.nextDueDate,
    this.clinicName,
    this.medName,
    this.dosage,
    this.frequency,
    this.visitReason,
    this.notes,
    this.confidence,
  });

  final ScanDocumentType documentType;
  final String? vaccineName;
  final DateTime? dateGiven;
  final DateTime? nextDueDate;
  final String? clinicName;
  final String? medName;
  final String? dosage;
  final String? frequency;
  final String? visitReason;
  final String? notes;
  final double? confidence;

  static ScanResult empty() => const ScanResult(documentType: ScanDocumentType.unknown);
}
