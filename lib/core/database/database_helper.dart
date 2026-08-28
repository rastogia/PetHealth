import 'package:path/path.dart';
import 'package:sqflite/sqflite.dart';

class DatabaseHelper {
  DatabaseHelper._();
  static final DatabaseHelper instance = DatabaseHelper._();

  Database? _db;

  Future<Database> get database async {
    _db ??= await _init();
    return _db!;
  }

  Future<Database> _init() async {
    final dbPath = await getDatabasesPath();
    final path = join(dbPath, 'pet_health.db');
    return openDatabase(
      path,
      version: 1,
      onCreate: _onCreate,
    );
  }

  Future<void> _onCreate(Database db, int version) async {
    await db.execute('''
      CREATE TABLE pets (
        id TEXT PRIMARY KEY,
        user_id TEXT NOT NULL,
        name TEXT NOT NULL,
        species TEXT NOT NULL,
        breed TEXT,
        dob TEXT,
        sex TEXT NOT NULL,
        sterilized INTEGER NOT NULL DEFAULT 0,
        weight_current REAL,
        photo_path TEXT,
        created_at TEXT NOT NULL
      )
    ''');

    await db.execute('''
      CREATE TABLE vaccination_records (
        id TEXT PRIMARY KEY,
        pet_id TEXT NOT NULL,
        vaccine_name TEXT NOT NULL,
        date_given TEXT NOT NULL,
        next_due_date TEXT,
        vet_clinic_name TEXT,
        notes TEXT,
        attachment_path TEXT,
        source TEXT NOT NULL DEFAULT 'manual',
        ocr_confidence REAL,
        FOREIGN KEY (pet_id) REFERENCES pets(id) ON DELETE CASCADE
      )
    ''');

    await db.execute('''
      CREATE TABLE medication_records (
        id TEXT PRIMARY KEY,
        pet_id TEXT NOT NULL,
        med_name TEXT NOT NULL,
        dosage TEXT NOT NULL,
        frequency TEXT NOT NULL,
        start_date TEXT NOT NULL,
        end_date TEXT,
        notes TEXT,
        reminder_time TEXT,
        source TEXT NOT NULL DEFAULT 'manual',
        ocr_confidence REAL,
        last_taken_at TEXT,
        FOREIGN KEY (pet_id) REFERENCES pets(id) ON DELETE CASCADE
      )
    ''');

    await db.execute('''
      CREATE TABLE vet_visit_records (
        id TEXT PRIMARY KEY,
        pet_id TEXT NOT NULL,
        visit_date TEXT NOT NULL,
        clinic_name TEXT,
        reason TEXT,
        notes TEXT,
        attachment_paths TEXT,
        FOREIGN KEY (pet_id) REFERENCES pets(id) ON DELETE CASCADE
      )
    ''');

    await db.execute('''
      CREATE TABLE allergy_conditions (
        id TEXT PRIMARY KEY,
        pet_id TEXT NOT NULL,
        type TEXT NOT NULL,
        label TEXT NOT NULL,
        notes TEXT,
        FOREIGN KEY (pet_id) REFERENCES pets(id) ON DELETE CASCADE
      )
    ''');

    await db.execute('''
      CREATE TABLE weight_logs (
        id TEXT PRIMARY KEY,
        pet_id TEXT NOT NULL,
        date TEXT NOT NULL,
        weight_value REAL NOT NULL,
        unit TEXT NOT NULL DEFAULT 'kg',
        FOREIGN KEY (pet_id) REFERENCES pets(id) ON DELETE CASCADE
      )
    ''');
  }
}
