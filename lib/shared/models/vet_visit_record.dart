import 'dart:convert';

class VetVisitRecord {
  const VetVisitRecord({
    required this.id,
    required this.petId,
    required this.visitDate,
    this.clinicName,
    this.reason,
    this.notes,
    this.attachmentPaths = const [],
  });

  final String id;
  final String petId;
  final DateTime visitDate;
  final String? clinicName;
  final String? reason;
  final String? notes;
  final List<String> attachmentPaths;

  VetVisitRecord copyWith({
    String? id,
    String? petId,
    DateTime? visitDate,
    String? clinicName,
    String? reason,
    String? notes,
    List<String>? attachmentPaths,
  }) {
    return VetVisitRecord(
      id: id ?? this.id,
      petId: petId ?? this.petId,
      visitDate: visitDate ?? this.visitDate,
      clinicName: clinicName ?? this.clinicName,
      reason: reason ?? this.reason,
      notes: notes ?? this.notes,
      attachmentPaths: attachmentPaths ?? this.attachmentPaths,
    );
  }

  Map<String, dynamic> toMap() => {
        'id': id,
        'pet_id': petId,
        'visit_date': visitDate.toIso8601String(),
        'clinic_name': clinicName,
        'reason': reason,
        'notes': notes,
        'attachment_paths': jsonEncode(attachmentPaths),
      };

  factory VetVisitRecord.fromMap(Map<String, dynamic> map) {
    final pathsRaw = map['attachment_paths'] as String?;
    List<String> paths = [];
    if (pathsRaw != null && pathsRaw.isNotEmpty) {
      paths = List<String>.from(jsonDecode(pathsRaw) as List);
    }
    return VetVisitRecord(
      id: map['id'] as String,
      petId: map['pet_id'] as String,
      visitDate: DateTime.parse(map['visit_date'] as String),
      clinicName: map['clinic_name'] as String?,
      reason: map['reason'] as String?,
      notes: map['notes'] as String?,
      attachmentPaths: paths,
    );
  }
}
