import 'package:pet_health/core/database/database_helper.dart';
import 'package:sqflite/sqflite.dart';
import 'package:pet_health/shared/models/allergy_condition.dart';
import 'package:pet_health/shared/models/medication_record.dart';
import 'package:pet_health/shared/models/pet.dart';
import 'package:pet_health/shared/models/reminder_item.dart';
import 'package:pet_health/shared/models/vaccination_record.dart';
import 'package:pet_health/shared/models/vet_visit_record.dart';
import 'package:pet_health/shared/models/weight_log.dart';
import 'package:uuid/uuid.dart';

const _uuid = Uuid();

class PetRepository {
  PetRepository(this._db);

  final DatabaseHelper _db;

  Future<List<Pet>> getAll(String userId) async {
    final db = await _db.database;
    final rows = await db.query(
      'pets',
      where: 'user_id = ?',
      whereArgs: [userId],
      orderBy: 'created_at DESC',
    );
    return rows.map(Pet.fromMap).toList();
  }

  Future<Pet?> getById(String id) async {
    final db = await _db.database;
    final rows = await db.query('pets', where: 'id = ?', whereArgs: [id]);
    if (rows.isEmpty) return null;
    return Pet.fromMap(rows.first);
  }

  Future<Pet> save(Pet pet) async {
    final db = await _db.database;
    await db.insert('pets', pet.toMap(), conflictAlgorithm: ConflictAlgorithm.replace);
    return pet;
  }

  Future<void> delete(String id) async {
    final db = await _db.database;
    await db.delete('pets', where: 'id = ?', whereArgs: [id]);
  }

  Future<Pet> create({
    required String userId,
    required String name,
    required String species,
    String? breed,
    DateTime? dateOfBirth,
    PetSex sex = PetSex.unknown,
    bool sterilized = false,
    double? weightCurrent,
    String? photoPath,
  }) async {
    final pet = Pet(
      id: _uuid.v4(),
      userId: userId,
      name: name,
      species: species,
      breed: breed,
      dateOfBirth: dateOfBirth,
      sex: sex,
      sterilized: sterilized,
      weightCurrent: weightCurrent,
      photoPath: photoPath,
      createdAt: DateTime.now(),
    );
    return save(pet);
  }
}

class VaccinationRepository {
  VaccinationRepository(this._db);

  final DatabaseHelper _db;

  Future<List<VaccinationRecord>> getByPet(String petId) async {
    final db = await _db.database;
    final rows = await db.query(
      'vaccination_records',
      where: 'pet_id = ?',
      whereArgs: [petId],
      orderBy: 'date_given DESC',
    );
    return rows.map(VaccinationRecord.fromMap).toList();
  }

  Future<VaccinationRecord> save(VaccinationRecord record) async {
    final db = await _db.database;
    await db.insert(
      'vaccination_records',
      record.toMap(),
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
    return record;
  }

  Future<void> delete(String id) async {
    final db = await _db.database;
    await db.delete('vaccination_records', where: 'id = ?', whereArgs: [id]);
  }
}

class MedicationRepository {
  MedicationRepository(this._db);

  final DatabaseHelper _db;

  Future<List<MedicationRecord>> getByPet(String petId) async {
    final db = await _db.database;
    final rows = await db.query(
      'medication_records',
      where: 'pet_id = ?',
      whereArgs: [petId],
      orderBy: 'start_date DESC',
    );
    return rows.map(MedicationRecord.fromMap).toList();
  }

  Future<MedicationRecord> save(MedicationRecord record) async {
    final db = await _db.database;
    await db.insert(
      'medication_records',
      record.toMap(),
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
    return record;
  }

  Future<void> delete(String id) async {
    final db = await _db.database;
    await db.delete('medication_records', where: 'id = ?', whereArgs: [id]);
  }

  Future<MedicationRecord> markTaken(MedicationRecord record) async {
    return save(record.copyWith(lastTakenAt: DateTime.now()));
  }
}

class VetVisitRepository {
  VetVisitRepository(this._db);

  final DatabaseHelper _db;

  Future<List<VetVisitRecord>> getByPet(String petId) async {
    final db = await _db.database;
    final rows = await db.query(
      'vet_visit_records',
      where: 'pet_id = ?',
      whereArgs: [petId],
      orderBy: 'visit_date DESC',
    );
    return rows.map(VetVisitRecord.fromMap).toList();
  }

  Future<VetVisitRecord> save(VetVisitRecord record) async {
    final db = await _db.database;
    await db.insert(
      'vet_visit_records',
      record.toMap(),
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
    return record;
  }

  Future<void> delete(String id) async {
    final db = await _db.database;
    await db.delete('vet_visit_records', where: 'id = ?', whereArgs: [id]);
  }
}

class AllergyRepository {
  AllergyRepository(this._db);

  final DatabaseHelper _db;

  Future<List<AllergyCondition>> getByPet(String petId) async {
    final db = await _db.database;
    final rows = await db.query(
      'allergy_conditions',
      where: 'pet_id = ?',
      whereArgs: [petId],
      orderBy: 'label ASC',
    );
    return rows.map(AllergyCondition.fromMap).toList();
  }

  Future<AllergyCondition> save(AllergyCondition item) async {
    final db = await _db.database;
    await db.insert(
      'allergy_conditions',
      item.toMap(),
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
    return item;
  }

  Future<void> delete(String id) async {
    final db = await _db.database;
    await db.delete('allergy_conditions', where: 'id = ?', whereArgs: [id]);
  }
}

class WeightRepository {
  WeightRepository(this._db);

  final DatabaseHelper _db;

  Future<List<WeightLog>> getByPet(String petId) async {
    final db = await _db.database;
    final rows = await db.query(
      'weight_logs',
      where: 'pet_id = ?',
      whereArgs: [petId],
      orderBy: 'date ASC',
    );
    return rows.map(WeightLog.fromMap).toList();
  }

  Future<WeightLog> save(WeightLog log) async {
    final db = await _db.database;
    await db.insert(
      'weight_logs',
      log.toMap(),
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
    return log;
  }

  Future<void> delete(String id) async {
    final db = await _db.database;
    await db.delete('weight_logs', where: 'id = ?', whereArgs: [id]);
  }
}

class ReminderService {
  ReminderService({
    required PetRepository petRepo,
    required VaccinationRepository vaccinationRepo,
    required MedicationRepository medicationRepo,
  })  : _petRepo = petRepo,
        _vaccinationRepo = vaccinationRepo,
        _medicationRepo = medicationRepo;

  final PetRepository _petRepo;
  final VaccinationRepository _vaccinationRepo;
  final MedicationRepository _medicationRepo;

  Future<List<ReminderItem>> getUpcoming(String userId) async {
    final pets = await _petRepo.getAll(userId);
    final reminders = <ReminderItem>[];

    for (final pet in pets) {
      final vaccines = await _vaccinationRepo.getByPet(pet.id);
      for (final v in vaccines) {
        if (v.nextDueDate != null) {
          reminders.add(ReminderItem(
            id: v.id,
            petId: pet.id,
            petName: pet.name,
            sourceType: ReminderSourceType.vaccine,
            title: v.vaccineName,
            subtitle: v.vetClinicName,
            dueDate: v.nextDueDate!,
          ));
        }
      }

      final meds = await _medicationRepo.getByPet(pet.id);
      for (final m in meds.where((m) => m.isActive)) {
        if (m.reminderTime != null) {
          reminders.add(ReminderItem(
            id: m.id,
            petId: pet.id,
            petName: pet.name,
            sourceType: ReminderSourceType.medication,
            title: m.medName,
            subtitle: '${m.dosage} · ${m.frequency}',
            dueDate: m.reminderTime!,
          ));
        }
      }
    }

    reminders.sort((a, b) => a.dueDate.compareTo(b.dueDate));
    return reminders;
  }
}
