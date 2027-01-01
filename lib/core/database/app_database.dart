import 'package:path/path.dart' as p;
import 'package:sqflite/sqflite.dart';

import '../constants/app_constants.dart';

class AppDatabase {
  Database? _database;
  Future<Database>? _openingDatabase;

  final String databaseName;

  // Supports both production and isolated test databases.
  AppDatabase({this.databaseName = AppConstants.databaseName});

  static const String grievancesTable = 'grievances';

  // ==========================================
  // GET DATABASE
  // ==========================================

  Future<Database> get database async {
    if (_database != null && _database!.isOpen) {
      return _database!;
    }

    final opening = _openingDatabase ??= _initializeDatabase();

    try {
      _database = await opening;

      return _database!;
    } finally {
      if (identical(_openingDatabase, opening)) {
        _openingDatabase = null;
      }
    }
  }

  // ==========================================
  // INITIALIZE DATABASE
  // ==========================================

  Future<Database> _initializeDatabase() async {
    final databasePath = await getDatabasesPath();

    final path = p.join(databasePath, databaseName);

    return openDatabase(
      path,
      version: AppConstants.databaseVersion,
      onCreate: _onCreate,
    );
  }

  // ==========================================
  // CREATE TABLES AND INDEXES
  // ==========================================

  Future<void> _onCreate(Database db, int version) async {
    await db.execute('''
      CREATE TABLE $grievancesTable (
        id TEXT PRIMARY KEY NOT NULL,

        client_id INTEGER NOT NULL,
        client_name TEXT NOT NULL,

        ward_id INTEGER NOT NULL,
        ward_name TEXT NOT NULL,

        category_id INTEGER NOT NULL,
        category_name TEXT NOT NULL,

        citizen_name TEXT NOT NULL,

        mobile_number TEXT NOT NULL
          CHECK (
            length(mobile_number) = 10
            AND mobile_number NOT GLOB '*[^0-9]*'
          ),

        sentiment TEXT NOT NULL
          CHECK (
            sentiment IN (
              'positive',
              'neutral',
              'negative'
            )
          ),

        notes TEXT NOT NULL DEFAULT '',
        photo_path TEXT,

        sync_status TEXT NOT NULL DEFAULT 'pending'
          CHECK (
            sync_status IN ('pending', 'synced')
          ),

        created_at TEXT NOT NULL,
        synced_at TEXT,

        sync_attempts INTEGER NOT NULL DEFAULT 0
          CHECK (sync_attempts >= 0),

        last_sync_error TEXT
      )
    ''');

    // Index for pending and synced grievance queries.
    await db.execute('''
      CREATE INDEX idx_grievances_sync_status
      ON $grievancesTable(sync_status, created_at)
    ''');

    // Index for client-specific grievance queries.
    await db.execute('''
      CREATE INDEX idx_grievances_client
      ON $grievancesTable(client_id)
    ''');
  }

  // ==========================================
  // CLOSE DATABASE
  // ==========================================

  Future<void> close() async {
    final db = _database ?? await _openingDatabase;

    if (db != null && db.isOpen) {
      await db.close();
    }

    _database = null;
    _openingDatabase = null;
  }
}
