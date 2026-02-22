import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';
import 'package:path_provider/path_provider.dart';
import 'dart:io';

class DatabaseService {
  static Database? _database;

  Future<Database> get database async {
    if (_database != null) {
      return _database!;
    }
    _database = await _init();
    return _database!;
  }

  // Public method to initialize the database
  Future<void> init() async {
    await database; // Access the getter to ensure _init() is called
  }

  Future<Database> _init() async {
    Directory documentsDirectory = await getApplicationDocumentsDirectory();
    String path = join(documentsDirectory.path, 'gestion_couture.db');
    return await openDatabase(
      path,
      version: 7, // Increment version to 7
      onConfigure: _onConfigure,
      onCreate: _onCreate,
      onUpgrade: _onUpgrade,
    );
  }

  Future _onUpgrade(Database db, int oldVersion, int newVersion) async {
    // ... previous upgrades
    if (oldVersion < 6) {
      // Add category to clothing_models
      await db.execute("ALTER TABLE clothing_models ADD COLUMN category TEXT NOT NULL DEFAULT 'Inspiration';");
    }
    if (oldVersion < 7) {
      // Add settings table
      await db.execute('''
        CREATE TABLE settings (
          key TEXT PRIMARY KEY,
          value TEXT
        )
      ''');
    }
  }

  Future _onConfigure(Database db) async {
    await db.execute('PRAGMA foreign_keys = ON');
  }

  Future _onCreate(Database db, int version) async {
    // Table settings
    await db.execute('''
      CREATE TABLE settings (
        key TEXT PRIMARY KEY,
        value TEXT
      )
    ''');

    // ... other tables
    // Table Clothing Models
    await db.execute('''
      CREATE TABLE clothing_models (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        name TEXT NOT NULL,
        description TEXT,
        photo_path TEXT NOT NULL,
        category TEXT NOT NULL,
        created_at TEXT NOT NULL
      )
    ''');
    // ... other tables
  }

  Future<void> close() async {
    final db = await database;
    await db.close();
    _database = null;
  }
}
