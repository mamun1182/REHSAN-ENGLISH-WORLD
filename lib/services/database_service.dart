import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:sqflite/sqflite.dart';
import '../data/initial_data.dart';
import '../models/book_item.dart';

class DatabaseService extends ChangeNotifier {
  static const _dbName = 'rehsan_english_world_v1.db';
  static const _table = 'book_items';

  Database? _db;

  Future<Database> get database async {
    if (_db != null) return _db!;
    await init();
    return _db!;
  }

  Future<void> init() async {
    if (_db != null) return;
    final dbPath = await getDatabasesPath();
    final path = p.join(dbPath, _dbName);

    _db = await openDatabase(
      path,
      version: 1,
      onCreate: (db, version) async {
        await db.execute('''
          CREATE TABLE $_table (
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            section TEXT NOT NULL,
            category TEXT NOT NULL,
            title TEXT NOT NULL,
            subtitle TEXT NOT NULL DEFAULT '',
            meaning TEXT NOT NULL,
            example TEXT NOT NULL DEFAULT '',
            emoji TEXT NOT NULL DEFAULT '⭐',
            image_path TEXT,
            is_learned INTEGER NOT NULL DEFAULT 0,
            is_favorite INTEGER NOT NULL DEFAULT 0,
            created_at INTEGER NOT NULL
          )
        ''');

        final batch = db.batch();
        for (final item in InitialBookData.getAllItems()) {
          batch.insert(_table, item.toMap());
        }
        await batch.commit(noResult: true);
      },
    );
    notifyListeners();
  }

  Future<String> saveItemImageLocally(String sourcePath) async {
    final docsDir = await getApplicationDocumentsDirectory();
    final imgDir = Directory(p.join(docsDir.path, 'item_images'));
    if (!imgDir.existsSync()) {
      imgDir.createSync(recursive: true);
    }
    final ext = p.extension(sourcePath).isEmpty ? '.jpg' : p.extension(sourcePath);
    final dest = p.join(imgDir.path, 'item_${DateTime.now().millisecondsSinceEpoch}$ext');
    await File(sourcePath).copy(dest);
    return dest;
  }

  Future<List<BookItem>> getItems({
    required String section,
    String? category,
    String searchQuery = '',
    String filterMode = 'all', // 'all', 'learned', 'unlearned', 'favorite'
  }) async {
    final db = await database;
    final whereClauses = <String>['section = ?'];
    final whereArgs = <dynamic>[section];

    if (category != null && category != 'All') {
      whereClauses.add('category = ?');
      whereArgs.add(category);
    }

    if (filterMode == 'learned') {
      whereClauses.add('is_learned = 1');
    } else if (filterMode == 'unlearned') {
      whereClauses.add('is_learned = 0');
    } else if (filterMode == 'favorite') {
      whereClauses.add('is_favorite = 1');
    }

    if (searchQuery.trim().isNotEmpty) {
      whereClauses.add(
        '(LOWER(title) LIKE ? OR LOWER(meaning) LIKE ? OR LOWER(category) LIKE ?)',
      );
      final q = '%${searchQuery.trim().toLowerCase()}%';
      whereArgs.addAll([q, q, q]);
    }

    final rows = await db.query(
      _table,
      where: whereClauses.join(' AND '),
      whereArgs: whereArgs,
      orderBy: 'id ASC',
    );
    return rows.map(BookItem.fromMap).toList();
  }

  Future<List<String>> getCategories(String section) async {
    final db = await database;
    final rows = await db.rawQuery(
      'SELECT DISTINCT category FROM $_table WHERE section = ? ORDER BY id ASC',
      [section],
    );
    return rows.map((r) => r['category'] as String).toList();
  }

  Future<void> addItem(BookItem item) async {
    final db = await database;
    await db.insert(_table, item.toMap());
    notifyListeners();
  }

  Future<void> updateItem(BookItem item) async {
    if (item.id == null) return;
    final db = await database;
    await db.update(
      _table,
      item.toMap(),
      where: 'id = ?',
      whereArgs: [item.id],
    );
    notifyListeners();
  }

  Future<void> deleteItem(int id) async {
    final db = await database;
    await db.delete(_table, where: 'id = ?', whereArgs: [id]);
    notifyListeners();
  }

  Future<void> toggleLearned(BookItem item) async {
    if (item.id == null) return;
    final db = await database;
    final next = item.isLearned ? 0 : 1;
    await db.update(
      _table,
      {'is_learned': next},
      where: 'id = ?',
      whereArgs: [item.id],
    );
    notifyListeners();
  }

  Future<void> toggleFavorite(BookItem item) async {
    if (item.id == null) return;
    final db = await database;
    final next = item.isFavorite ? 0 : 1;
    await db.update(
      _table,
      {'is_favorite': next},
      where: 'id = ?',
      whereArgs: [item.id],
    );
    notifyListeners();
  }

  Future<void> markSectionLearned(String section, bool learned) async {
    final db = await database;
    await db.update(
      _table,
      {'is_learned': learned ? 1 : 0},
      where: 'section = ?',
      whereArgs: [section],
    );
    notifyListeners();
  }

  Future<Map<String, Map<String, int>>> getStats() async {
    final db = await database;
    final rows = await db.rawQuery('''
      SELECT section, COUNT(*) as total, SUM(is_learned) as learned
      FROM $_table
      GROUP BY section
    ''');

    final stats = <String, Map<String, int>>{};
    int grandTotal = 0;
    int grandLearned = 0;

    for (final row in rows) {
      final sec = row['section'] as String;
      final total = (row['total'] as int?) ?? 0;
      final learned = (row['learned'] as int?) ?? 0;
      stats[sec] = {'total': total, 'learned': learned};
      grandTotal += total;
      grandLearned += learned;
    }

    stats['overall'] = {'total': grandTotal, 'learned': grandLearned};
    return stats;
  }

  Future<List<BookItem>> getQuizItems({int limit = 8}) async {
    final db = await database;
    final rows = await db.rawQuery(
      'SELECT * FROM $_table WHERE section IN (?, ?) ORDER BY RANDOM() LIMIT ?',
      [BookSection.vocabulary, BookSection.gk, limit],
    );
    return rows.map(BookItem.fromMap).toList();
  }

  Future<void> resetToDefaultBook() async {
    final db = await database;
    await db.delete(_table);
    final batch = db.batch();
    for (final item in InitialBookData.getAllItems()) {
      batch.insert(_table, item.toMap());
    }
    await batch.commit(noResult: true);
    notifyListeners();
  }
}
