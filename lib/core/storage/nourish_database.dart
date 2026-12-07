import 'package:sqflite/sqflite.dart';

class NourishDatabase {
  NourishDatabase({
    DatabaseFactory? factory,
    Future<String> Function()? databasePathProvider,
    String? databasePath,
  })  : _factory = factory ?? databaseFactory,
        _databasePathProvider = databasePathProvider ?? getDatabasesPath,
        _databasePath = databasePath;

  static const int schemaVersion = 1;
  static const String databaseFileName = 'nourish.db';

  final DatabaseFactory _factory;
  final Future<String> Function() _databasePathProvider;
  final String? _databasePath;

  Future<Database>? _databaseFuture;

  Future<Database> get database => _databaseFuture ??= _open();

  Future<Database> _open() async {
    final path = _databasePath ?? '${await _databasePathProvider()}/$databaseFileName';

    try {
      return await _factory.openDatabase(
        path,
        options: OpenDatabaseOptions(
          version: schemaVersion,
          onConfigure: (db) async {
            await db.execute('PRAGMA foreign_keys = ON');
          },
          onCreate: _createSchema,
          onUpgrade: _upgradeSchema,
          onDowngrade: (db, oldVersion, newVersion) {
            throw StateError(
              'Database downgrade is not supported: $oldVersion -> $newVersion',
            );
          },
        ),
      );
    } catch (_) {
      _databaseFuture = null;
      rethrow;
    }
  }

  Future<void> _createSchema(Database db, int version) async {
    if (version != schemaVersion) {
      throw StateError('Unsupported database schema version: $version');
    }
    await db.execute('''
      CREATE TABLE foods (
        id TEXT PRIMARY KEY,
        owner_id TEXT,
        source TEXT NOT NULL,
        external_id TEXT,
        barcode TEXT,
        name TEXT NOT NULL,
        name_ar TEXT,
        brand TEXT,
        serving_description TEXT NOT NULL,
        serving_grams REAL NOT NULL CHECK (serving_grams > 0),
        calories_kcal REAL NOT NULL CHECK (calories_kcal >= 0),
        protein_g REAL,
        carbs_g REAL,
        fat_g REAL,
        fiber_g REAL,
        sugar_g REAL,
        sodium_mg REAL,
        is_user_created INTEGER NOT NULL DEFAULT 0 CHECK (is_user_created IN (0, 1)),
        license_code TEXT,
        created_at_utc TEXT NOT NULL,
        updated_at_utc TEXT NOT NULL,
        CHECK (owner_id IS NOT NULL OR is_user_created = 0)
      )
    ''');

    await db.execute('''
      CREATE UNIQUE INDEX foods_owner_source_external_idx
      ON foods (owner_id, source, external_id)
      WHERE external_id IS NOT NULL
    ''');
    await db.execute(
      'CREATE INDEX foods_owner_name_idx ON foods (owner_id, name COLLATE NOCASE)',
    );
    await db.execute('CREATE INDEX foods_barcode_idx ON foods (barcode)');

    await db.execute('''
      CREATE TABLE food_logs (
        id TEXT PRIMARY KEY,
        owner_id TEXT NOT NULL,
        meal_type TEXT NOT NULL
          CHECK (meal_type IN ('breakfast', 'lunch', 'dinner', 'snack')),
        eaten_at_utc TEXT NOT NULL,
        local_date TEXT NOT NULL,
        timezone_offset_minutes INTEGER NOT NULL,
        notes TEXT,
        sync_state TEXT NOT NULL DEFAULT 'local_only'
          CHECK (sync_state IN ('local_only', 'pending', 'synced', 'failed')),
        created_at_utc TEXT NOT NULL,
        updated_at_utc TEXT NOT NULL
      )
    ''');

    await db.execute(
      'CREATE INDEX food_logs_owner_day_idx ON food_logs (owner_id, local_date)',
    );
    await db.execute(
      'CREATE INDEX food_logs_owner_eaten_at_idx ON food_logs (owner_id, eaten_at_utc)',
    );

    await db.execute('''
      CREATE TABLE food_log_items (
        id TEXT PRIMARY KEY,
        owner_id TEXT NOT NULL,
        food_log_id TEXT NOT NULL,
        food_id TEXT,
        food_name TEXT NOT NULL,
        brand TEXT,
        source TEXT NOT NULL,
        external_id TEXT,
        serving_description TEXT NOT NULL,
        serving_grams REAL NOT NULL CHECK (serving_grams > 0),
        quantity REAL NOT NULL CHECK (quantity > 0),
        calories_per_serving_kcal REAL NOT NULL
          CHECK (calories_per_serving_kcal >= 0),
        protein_per_serving_g REAL,
        carbs_per_serving_g REAL,
        fat_per_serving_g REAL,
        fiber_per_serving_g REAL,
        sugar_per_serving_g REAL,
        sodium_per_serving_mg REAL,
        created_at_utc TEXT NOT NULL,
        FOREIGN KEY (food_log_id) REFERENCES food_logs (id) ON DELETE CASCADE,
        FOREIGN KEY (food_id) REFERENCES foods (id) ON DELETE SET NULL
      )
    ''');

    await db.execute(
      'CREATE INDEX food_log_items_owner_log_idx ON food_log_items (owner_id, food_log_id)',
    );

    await db.execute('''
      CREATE TABLE nutrition_goals (
        owner_id TEXT PRIMARY KEY,
        calories_kcal REAL CHECK (calories_kcal IS NULL OR calories_kcal >= 0),
        protein_g REAL CHECK (protein_g IS NULL OR protein_g >= 0),
        carbs_g REAL CHECK (carbs_g IS NULL OR carbs_g >= 0),
        fat_g REAL CHECK (fat_g IS NULL OR fat_g >= 0),
        fiber_g REAL CHECK (fiber_g IS NULL OR fiber_g >= 0),
        sugar_g REAL CHECK (sugar_g IS NULL OR sugar_g >= 0),
        sodium_mg REAL CHECK (sodium_mg IS NULL OR sodium_mg >= 0),
        updated_at_utc TEXT NOT NULL
      )
    ''');
  }

  Future<void> _upgradeSchema(
    Database db,
    int oldVersion,
    int newVersion,
  ) async {
    for (var version = oldVersion + 1; version <= newVersion; version++) {
      switch (version) {
        case 1:
          await _createSchema(db, version);
          break;
        default:
          throw UnsupportedError(
            'Missing database migration for schema version $version.',
          );
      }
    }
  }

  Future<void> close() async {
    final current = _databaseFuture;
    _databaseFuture = null;
    if (current == null) return;
    await (await current).close();
  }
}
