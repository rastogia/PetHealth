enum PetSex { male, female, unknown }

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
    this.photoUrl,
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
  final String? photoUrl;
  final DateTime createdAt;
}
