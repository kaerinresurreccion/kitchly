import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';

class DatabaseHelper {
  static final DatabaseHelper instance = DatabaseHelper._init();

  static Database? _database;

  DatabaseHelper._init();

  Future<Database> get database async {
    if (_database != null) {
      return _database!;
    }

    _database = await _initDB('kitchly.db');
    return _database!;
  }

  Future<Database> _initDB(String fileName) async {
    final databasePath = await getDatabasesPath();
    final path = join(databasePath, fileName);

    return await openDatabase(
      path,
      version: 4,
      onCreate: _createDB,
      onUpgrade: _upgradeDB,
    );
  }

  // CREATE DATABASE TABLES
  Future<void> _createDB(Database db, int version) async {
    await db.execute('''
      CREATE TABLE food_items (
        id TEXT PRIMARY KEY,
        name TEXT NOT NULL,
        category TEXT NOT NULL,
        storage TEXT NOT NULL,
        quantity REAL NOT NULL,
        unit TEXT NOT NULL,
        date_added TEXT NOT NULL,
        expiration_date TEXT NOT NULL
      )
    ''');

    await _createWasteTable(db);
    await _createShoppingTable(db);
  }

  // CREATE FOOD WASTE JOURNAL TABLE
  Future<void> _createWasteTable(Database db) async {
    await db.execute('''
      CREATE TABLE waste_records (
        id TEXT PRIMARY KEY,
        inventory_item_id TEXT,
        food_name TEXT NOT NULL,
        category TEXT,
        quantity REAL NOT NULL,
        unit TEXT NOT NULL,
        reason TEXT NOT NULL,
        date_wasted TEXT NOT NULL,
        note TEXT
      )
    ''');
  }

  // CREATE SHOPPING LIST TABLE
  Future<void> _createShoppingTable(Database db) async {
    await db.execute('''
      CREATE TABLE shopping_items (
        id TEXT PRIMARY KEY,
        name TEXT NOT NULL,
        category TEXT NOT NULL DEFAULT 'Other',
        quantity REAL NOT NULL,
        unit TEXT NOT NULL,
        is_purchased INTEGER NOT NULL DEFAULT 0,
        date_added TEXT NOT NULL
      )
    ''');
  }

  // DATABASE UPGRADE
  Future<void> _upgradeDB(Database db, int oldVersion, int newVersion) async {
    // Version 1 to 2: Add Food Waste Journal.
    if (oldVersion < 2) {
      await _createWasteTable(db);
    }

    // Version 2 to 3: Add Shopping List.
    // The category column is already included in this table.
    if (oldVersion < 3) {
      await _createShoppingTable(db);
    }
    // Version 3 to 4: Add the category column to an older
    // shopping_items table that did not have it yet.
    else if (oldVersion < 4) {
      await db.execute('''
        ALTER TABLE shopping_items
        ADD COLUMN category TEXT NOT NULL DEFAULT 'Other'
      ''');
    }
  }

  // ==============================
  // INVENTORY FUNCTIONS
  // ==============================

  Future<int> insertFood(Map<String, dynamic> food) async {
    final db = await database;

    return await db.insert(
      'food_items',
      food,
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  Future<List<Map<String, dynamic>>> getFoodItems() async {
    final db = await database;

    return await db.query('food_items', orderBy: 'expiration_date ASC');
  }

  Future<int> updateFood(String id, Map<String, dynamic> food) async {
    final db = await database;

    return await db.update(
      'food_items',
      food,
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  Future<int> deleteFood(String id) async {
    final db = await database;

    return await db.delete('food_items', where: 'id = ?', whereArgs: [id]);
  }

  // ==============================
  // FOOD WASTE JOURNAL FUNCTIONS
  // ==============================

  Future<void> recordWaste({
    required String id,
    String? inventoryItemId,
    required String foodName,
    String? category,
    required double quantity,
    required String unit,
    required String reason,
    required String dateWasted,
    String? note,
  }) async {
    if (quantity <= 0) {
      throw Exception('Wasted quantity must be greater than zero.');
    }

    final db = await database;

    await db.transaction((txn) async {
      if (inventoryItemId != null) {
        final items = await txn.query(
          'food_items',
          where: 'id = ?',
          whereArgs: [inventoryItemId],
          limit: 1,
        );

        if (items.isEmpty) {
          throw Exception('The selected inventory item was not found.');
        }

        final currentQuantity = (items.first['quantity'] as num).toDouble();

        if (quantity > currentQuantity) {
          throw Exception(
            'Wasted quantity cannot exceed the available inventory quantity.',
          );
        }

        final remainingQuantity = currentQuantity - quantity;

        if (remainingQuantity <= 0.000001) {
          await txn.delete(
            'food_items',
            where: 'id = ?',
            whereArgs: [inventoryItemId],
          );
        } else {
          await txn.update(
            'food_items',
            {'quantity': remainingQuantity},
            where: 'id = ?',
            whereArgs: [inventoryItemId],
          );
        }
      }

      await txn.insert('waste_records', {
        'id': id,
        'inventory_item_id': inventoryItemId,
        'food_name': foodName,
        'category': category,
        'quantity': quantity,
        'unit': unit,
        'reason': reason,
        'date_wasted': dateWasted,
        'note': note,
      });
    });
  }

  Future<List<Map<String, dynamic>>> getWasteRecords() async {
    final db = await database;

    return await db.query('waste_records', orderBy: 'date_wasted DESC');
  }

  Future<int> getWasteRecordCount() async {
    final db = await database;

    final result = await db.rawQuery(
      'SELECT COUNT(*) AS total FROM waste_records',
    );

    return Sqflite.firstIntValue(result) ?? 0;
  }

  Future<int> deleteWasteRecord(String id) async {
    final db = await database;

    return await db.delete('waste_records', where: 'id = ?', whereArgs: [id]);
  }

  // ==============================
  // SHOPPING LIST FUNCTIONS
  // ==============================

  Future<int> insertShoppingItem(Map<String, dynamic> item) async {
    final db = await database;

    return await db.insert(
      'shopping_items',
      item,
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  Future<List<Map<String, dynamic>>> getShoppingItems() async {
    final db = await database;

    return await db.query(
      'shopping_items',
      orderBy: 'is_purchased ASC, date_added DESC',
    );
  }

  Future<int> updateShoppingItem(String id, Map<String, dynamic> item) async {
    final db = await database;

    return await db.update(
      'shopping_items',
      item,
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  Future<int> deleteShoppingItem(String id) async {
    final db = await database;

    return await db.delete('shopping_items', where: 'id = ?', whereArgs: [id]);
  }

  // CLOSE DATABASE
  Future<void> close() async {
    if (_database != null) {
      await _database!.close();
      _database = null;
    }
  }
}
