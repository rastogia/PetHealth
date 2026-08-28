class WeightLog {
  const WeightLog({
    required this.id,
    required this.petId,
    required this.date,
    required this.weightValue,
    this.unit = 'kg',
  });

  final String id;
  final String petId;
  final DateTime date;
  final double weightValue;
  final String unit;

  WeightLog copyWith({
    String? id,
    String? petId,
    DateTime? date,
    double? weightValue,
    String? unit,
  }) {
    return WeightLog(
      id: id ?? this.id,
      petId: petId ?? this.petId,
      date: date ?? this.date,
      weightValue: weightValue ?? this.weightValue,
      unit: unit ?? this.unit,
    );
  }

  Map<String, dynamic> toMap() => {
        'id': id,
        'pet_id': petId,
        'date': date.toIso8601String(),
        'weight_value': weightValue,
        'unit': unit,
      };

  factory WeightLog.fromMap(Map<String, dynamic> map) => WeightLog(
        id: map['id'] as String,
        petId: map['pet_id'] as String,
        date: DateTime.parse(map['date'] as String),
        weightValue: (map['weight_value'] as num).toDouble(),
        unit: map['unit'] as String? ?? 'kg',
      );
}
