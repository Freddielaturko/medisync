import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';
import '../models/medication.dart';

class LocalDatabaseService {
  static final LocalDatabaseService _instance = LocalDatabaseService._internal();
  factory LocalDatabaseService() => _instance;
  LocalDatabaseService._internal();

  Database? _database;

  Future<Database> get database async {
    _database ??= await _initDatabase();
    return _database!;
  }

  Future<Database> _initDatabase() async {
    final dbPath = await getDatabasesPath();
    final path   = join(dbPath, 'medisync.db');

    return openDatabase(
      path,
      version: 1,
      onCreate: (db, version) async {
        await db.execute('''
          CREATE TABLE medications (
            id TEXT PRIMARY KEY,
            name TEXT NOT NULL,
            dosage TEXT,
            frequency TEXT,
            times TEXT,
            isActive INTEGER DEFAULT 1,
            createdAt TEXT,
            isSynced INTEGER DEFAULT 0
          )
        ''');
      },
    );
  }

  // Tüm ilaçları getir
  Future<List<Medication>> getMedications() async {
    final db   = await database;
    final maps = await db.query('medications', orderBy: 'createdAt DESC');
    return maps.map((m) => Medication.fromMap({
      ...m,
      'times':    (m['times'] as String).split(','),
      'isActive': m['isActive'] == 1,
    })).toList();
  }

  // İlaç ekle
  Future<void> insertMedication(Medication med) async {
    final db = await database;
    await db.insert(
      'medications',
      {
        'id':        med.id,
        'name':      med.name,
        'dosage':    med.dosage,
        'frequency': med.frequency,
        'times':     med.times.join(','),
        'isActive':  med.isActive ? 1 : 0,
        'createdAt': med.createdAt.toIso8601String(),
        'isSynced':  0,
      },
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  // İlaç sil
  Future<void> deleteMedication(String id) async {
    final db = await database;
    await db.delete('medications', where: 'id = ?', whereArgs: [id]);
  }

  // Senkronize edilmemiş ilaçları getir
  Future<List<Medication>> getUnsyncedMedications() async {
    final db   = await database;
    final maps = await db.query(
      'medications',
      where: 'isSynced = ?',
      whereArgs: [0],
    );
    return maps.map((m) => Medication.fromMap({
      ...m,
      'times':    (m['times'] as String).split(','),
      'isActive': m['isActive'] == 1,
    })).toList();
  }

  // Senkronize edildi olarak işaretle
  Future<void> markAsSynced(String id) async {
    final db = await database;
    await db.update(
      'medications',
      {'isSynced': 1},
      where: 'id = ?',
      whereArgs: [id],
    );
  }
}