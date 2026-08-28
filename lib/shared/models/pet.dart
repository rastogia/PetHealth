enum PetSex { male, female, unknown }

extension PetSexX on PetSex {
  String get label {
    switch (this) {
      case PetSex.male:
        return 'Male';
      case PetSex.female:
        return 'Female';
      case PetSex.unknown:
        return 'Unknown';
    }
  }

  static PetSex fromString(String? value) {
    switch (value) {
      case 'male':
        return PetSex.male;
      case 'female':
        return PetSex.female;
      default:
        return PetSex.unknown;
    }
  }
}

class Pet {
  const Pet({
    required this.id,
    required this.userId,
    required this.name,
    required this.species,
    this.breed,
    this.dateOfBirth,
    this.sex = PetSex.unknown,
    this.sterilized = false,
    this.weightCurrent,
    this.photoPath,
    required this.createdAt,
  });

  final String id;
  final String userId;
  final String name;
  final String species;
  final String? breed;
  final DateTime? dateOfBirth;
  final PetSex sex;
  final bool sterilized;
  final double? weightCurrent;
  final String? photoPath;
  final DateTime createdAt;

  Pet copyWith({
    String? id,
    String? userId,
    String? name,
    String? species,
    String? breed,
    DateTime? dateOfBirth,
    PetSex? sex,
    bool? sterilized,
    double? weightCurrent,
    String? photoPath,
    DateTime? createdAt,
  }) {
    return Pet(
      id: id ?? this.id,
      userId: userId ?? this.userId,
      name: name ?? this.name,
      species: species ?? this.species,
      breed: breed ?? this.breed,
      dateOfBirth: dateOfBirth ?? this.dateOfBirth,
      sex: sex ?? this.sex,
      sterilized: sterilized ?? this.sterilized,
      weightCurrent: weightCurrent ?? this.weightCurrent,
      photoPath: photoPath ?? this.photoPath,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  Map<String, dynamic> toMap() => {
        'id': id,
        'user_id': userId,
        'name': name,
        'species': species,
        'breed': breed,
        'dob': dateOfBirth?.toIso8601String(),
        'sex': sex.name,
        'sterilized': sterilized ? 1 : 0,
        'weight_current': weightCurrent,
        'photo_path': photoPath,
        'created_at': createdAt.toIso8601String(),
      };

  factory Pet.fromMap(Map<String, dynamic> map) => Pet(
        id: map['id'] as String,
        userId: map['user_id'] as String,
        name: map['name'] as String,
        species: map['species'] as String,
        breed: map['breed'] as String?,
        dateOfBirth: map['dob'] != null
            ? DateTime.parse(map['dob'] as String)
            : null,
        sex: PetSexX.fromString(map['sex'] as String?),
        sterilized: (map['sterilized'] as int? ?? 0) == 1,
        weightCurrent: (map['weight_current'] as num?)?.toDouble(),
        photoPath: map['photo_path'] as String?,
        createdAt: DateTime.parse(map['created_at'] as String),
      );
}
