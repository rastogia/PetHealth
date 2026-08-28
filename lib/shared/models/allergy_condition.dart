enum AllergyConditionType { allergy, condition }

extension AllergyConditionTypeX on AllergyConditionType {
  String get label {
    switch (this) {
      case AllergyConditionType.allergy:
        return 'Allergy';
      case AllergyConditionType.condition:
        return 'Condition';
    }
  }

  static AllergyConditionType fromString(String? value) {
    switch (value) {
      case 'condition':
        return AllergyConditionType.condition;
      default:
        return AllergyConditionType.allergy;
    }
  }
}

class AllergyCondition {
  const AllergyCondition({
    required this.id,
    required this.petId,
    required this.type,
    required this.label,
    this.notes,
  });

  final String id;
  final String petId;
  final AllergyConditionType type;
  final String label;
  final String? notes;

  AllergyCondition copyWith({
    String? id,
    String? petId,
    AllergyConditionType? type,
    String? label,
    String? notes,
  }) {
    return AllergyCondition(
      id: id ?? this.id,
      petId: petId ?? this.petId,
      type: type ?? this.type,
      label: label ?? this.label,
      notes: notes ?? this.notes,
    );
  }

  Map<String, dynamic> toMap() => {
        'id': id,
        'pet_id': petId,
        'type': type.name,
        'label': label,
        'notes': notes,
      };

  factory AllergyCondition.fromMap(Map<String, dynamic> map) =>
      AllergyCondition(
        id: map['id'] as String,
        petId: map['pet_id'] as String,
        type: AllergyConditionTypeX.fromString(map['type'] as String?),
        label: map['label'] as String,
        notes: map['notes'] as String?,
      );
}
