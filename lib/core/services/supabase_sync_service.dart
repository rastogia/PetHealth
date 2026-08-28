import 'package:pet_health/core/config/app_config.dart';
import 'package:pet_health/core/database/database_helper.dart';
import 'package:pet_health/shared/models/pet.dart';
import 'package:sqflite/sqflite.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

/// Syncs local SQLite data to Supabase when cloud backup is enabled.
class SupabaseSyncService {
  SupabaseSyncService(this._db);

  final DatabaseHelper _db;

  bool get isAvailable => AppConfig.isSupabaseConfigured;

  SupabaseClient get _client => Supabase.instance.client;

  Future<void> syncPets(String userId) async {
    if (!isAvailable) return;

    final db = await _db.database;
    final rows = await db.query('pets', where: 'user_id = ?', whereArgs: [userId]);
    final pets = rows.map(Pet.fromMap).toList();

    for (final pet in pets) {
      await _client.from('pets').upsert({
        'id': pet.id,
        'user_id': pet.userId,
        'name': pet.name,
        'species': pet.species,
        'breed': pet.breed,
        'dob': pet.dateOfBirth?.toIso8601String(),
        'sex': pet.sex.name,
        'sterilized': pet.sterilized,
        'weight_current': pet.weightCurrent,
        'photo_url': pet.photoPath,
        'created_at': pet.createdAt.toIso8601String(),
      });
    }
  }

  Future<void> pullPets(String userId) async {
    if (!isAvailable) return;

    final response = await _client
        .from('pets')
        .select()
        .eq('user_id', userId);

    final db = await _db.database;
    for (final row in response as List) {
      final pet = Pet(
        id: row['id'] as String,
        userId: row['user_id'] as String,
        name: row['name'] as String,
        species: row['species'] as String,
        breed: row['breed'] as String?,
        dateOfBirth: row['dob'] != null
            ? DateTime.parse(row['dob'] as String)
            : null,
        sex: PetSexX.fromString(row['sex'] as String?),
        sterilized: row['sterilized'] as bool? ?? false,
        weightCurrent: (row['weight_current'] as num?)?.toDouble(),
        photoPath: row['photo_url'] as String?,
        createdAt: DateTime.parse(row['created_at'] as String),
      );
      await db.insert('pets', pet.toMap(),
          conflictAlgorithm: ConflictAlgorithm.replace);
    }
  }
}
