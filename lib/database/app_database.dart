import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';
import 'package:path_provider/path_provider.dart';

class AppDatabase {
  static Database? _database;
  static const String _databaseName = 'nutrinet_app.db';
  static const int _databaseVersion = 4;

  static Future<Database> get instance async {
    if (_database != null) return _database!;
    _database = await _initDatabase();
    return _database!;
  }

  static Future<Database> _initDatabase() async {
    final documentsDirectory = await getApplicationDocumentsDirectory();
    final path = join(documentsDirectory.path, _databaseName);

    return await openDatabase(
      path,
      version: _databaseVersion,
      onCreate: _onCreate,
      onUpgrade: _onUpgrade,
    );
  }

  static Future<void> _onCreate(Database db, int version) async {
    await db.execute('''
      CREATE TABLE users (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        server_id INTEGER,
        email TEXT UNIQUE NOT NULL,
        name TEXT NOT NULL,
        phone TEXT,
        address TEXT,
        profile_picture TEXT,
        birth_date TEXT,
        join_date TEXT,
        sync_status INTEGER DEFAULT 0,
        created_at TEXT DEFAULT CURRENT_TIMESTAMP,
        updated_at TEXT DEFAULT CURRENT_TIMESTAMP
      )
    ''');

    // Packages table
    await db.execute('''
      CREATE TABLE packages (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        server_id INTEGER,
        title TEXT NOT NULL,
        price REAL NOT NULL,
        original_price REAL,
        image TEXT,
        description TEXT,
        duration TEXT,
        category TEXT,
        rating REAL,
        reviews INTEGER,
        features TEXT, -- JSON string
        includes TEXT, -- JSON string
        suitable_for TEXT, -- JSON string
        testimonial TEXT, -- JSON string
        savings TEXT, -- JSON string for savings info
        sync_status INTEGER DEFAULT 0,
        created_at TEXT DEFAULT CURRENT_TIMESTAMP,
        updated_at TEXT DEFAULT CURRENT_TIMESTAMP
      )
    ''');

    // Diet Plans table
    await db.execute('''
      CREATE TABLE diet_plans (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        server_id INTEGER,
        title TEXT NOT NULL,
        description TEXT,
        duration TEXT,
        price TEXT,
        image TEXT,
        category TEXT,
        difficulty TEXT,
        meals TEXT, -- JSON string
        sync_status INTEGER DEFAULT 0,
        created_at TEXT DEFAULT CURRENT_TIMESTAMP,
        updated_at TEXT DEFAULT CURRENT_TIMESTAMP
      )
    ''');

    // Cart Items table
    await db.execute('''
      CREATE TABLE cart_items (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        user_id INTEGER,
        package_id INTEGER,
        package_title TEXT NOT NULL,
        price REAL NOT NULL,
        quantity INTEGER DEFAULT 1,
        image TEXT,
        description TEXT,
        sync_status INTEGER DEFAULT 0,
        created_at TEXT DEFAULT CURRENT_TIMESTAMP,
        updated_at TEXT DEFAULT CURRENT_TIMESTAMP,
        FOREIGN KEY (user_id) REFERENCES users (id) ON DELETE CASCADE
      )
    ''');

    // Orders table
    await db.execute('''
      CREATE TABLE orders (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        order_id TEXT UNIQUE NOT NULL,
        user_id TEXT NOT NULL,
        total_amount REAL NOT NULL,
        order_status TEXT NOT NULL,
        payment_method TEXT NOT NULL,
        delivery_location TEXT,
        items TEXT, -- JSON string
        created_at TEXT NOT NULL,
        sync_status INTEGER DEFAULT 0
      )
    ''');

    // Sync Queue table - tracks changes to sync with server
    await db.execute('''
      CREATE TABLE sync_queue (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        table_name TEXT NOT NULL,
        record_id INTEGER NOT NULL,
        action TEXT NOT NULL, -- INSERT, UPDATE, DELETE
        data TEXT, -- JSON data to sync
        sync_status TEXT DEFAULT 'pending',
        created_at TEXT DEFAULT CURRENT_TIMESTAMP
      )
    ''');
  }

  static Future<void> resetDatabase() async {
    try {
      final documentsDirectory = await getApplicationDocumentsDirectory();
      final path = join(documentsDirectory.path, _databaseName);

      // Close existing connection
      if (_database != null) {
        await _database!.close();
        _database = null;
      }

      // Delete database file
      await deleteDatabase(path);
      _database = await _initDatabase();
    } catch (e) {
      throw Exception('Failed to reset database: $e');
    }
  }

  static Future<void> _onUpgrade(
    Database db,
    int oldVersion,
    int newVersion,
  ) async {
    if (oldVersion < 2) {
      try {
        await db.execute('ALTER TABLE packages ADD COLUMN testimonial TEXT');
      } catch (e) {}

      try {
        await db.execute(
          'ALTER TABLE sync_queue ADD COLUMN sync_status TEXT DEFAULT "pending"',
        );
      } catch (e) {}
    }

    if (oldVersion < 3) {
      try {
        await db.execute('ALTER TABLE packages ADD COLUMN savings TEXT');
      } catch (e) {}
    }

    if (oldVersion < 4) {
      try {
        await db.execute('''
          CREATE TABLE orders (
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            order_id TEXT UNIQUE NOT NULL,
            user_id TEXT NOT NULL,
            total_amount REAL NOT NULL,
            order_status TEXT NOT NULL,
            payment_method TEXT NOT NULL,
            delivery_location TEXT,
            items TEXT,
            created_at TEXT NOT NULL,
            sync_status INTEGER DEFAULT 0
          )
        ''');
      } catch (e) {}
    }
  }

  static Future<int> insertOrder(Map<String, dynamic> order) async {
    final db = await instance;
    return await db.insert(
      'orders',
      order,
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  /// Get orders for a specific user
  static Future<List<Map<String, dynamic>>> getOrdersForUser(
    String userId,
  ) async {
    final db = await instance;
    final results = await db.query(
      'orders',
      where: 'user_id = ?',
      whereArgs: [userId],
      orderBy: 'created_at DESC',
    );

    // Parse items JSON string back to list
    return results.map((order) {
      return {
        ...order,
        'items':
            order['items'] != null
                ? (order['items'] as String).isNotEmpty
                    ? List<dynamic>.from(
                      order['items']
                          .toString()
                          .split(',')
                          .map((item) => {'title': item}),
                    )
                    : []
                : [],
      };
    }).toList();
  }

  /// Delete orders for a specific user
  static Future<void> deleteOrdersForUser(String userId) async {
    final db = await instance;
    await db.delete('orders', where: 'user_id = ?', whereArgs: [userId]);
  }

  static Future<void> close() async {
    if (_database != null) {
      await _database!.close();
      _database = null;
    }
  }

  static Future<void> clearAllData() async {
    final db = await instance;
    await db.execute('DELETE FROM sync_queue');
    await db.execute('DELETE FROM orders');
    await db.execute('DELETE FROM cart_items');
    await db.execute('DELETE FROM diet_plans');
    await db.execute('DELETE FROM packages');
    await db.execute('DELETE FROM users');
  }

  static Future<Map<String, dynamic>> getDatabaseInfo() async {
    final db = await instance;
    final tables = await db.rawQuery(
      "SELECT name FROM sqlite_master WHERE type='table'",
    );

    Map<String, int> tableCounts = {};
    for (var table in tables) {
      final tableName = table['name'] as String;
      if (!tableName.startsWith('sqlite_')) {
        final count =
            Sqflite.firstIntValue(
              await db.rawQuery('SELECT COUNT(*) FROM $tableName'),
            ) ??
            0;
        tableCounts[tableName] = count;
      }
    }

    return {
      'database_path': db.path,
      'version': await db.getVersion(),
      'tables': tableCounts,
    };
  }
}

/// Sync status constants
class SyncStatus {
  static const int synced = 0; // Data is synced with server
  static const int pendingInsert = 1; // New data to be sent to server
  static const int pendingUpdate = 2; // Updated data to be sent to server
  static const int pendingDelete = 3; // Data to be deleted on server
}
