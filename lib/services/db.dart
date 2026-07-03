import 'dart:convert';
import 'package:flutter/services.dart';
import 'package:path/path.dart';
import 'package:sqflite/sqflite.dart';
import '../models/hymn.dart';

class DBProvider {
  static Database? _database;

  static Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDB();
    return _database!;
  }

  static Future<Database> _initDB() async {
    final databasesPath = await getDatabasesPath();
    final path = join(databasesPath, 'hymns.db');

    return await openDatabase(
      path,
      version: 1,
      onCreate: (db, version) async {
        await db.execute('''
        CREATE TABLE hymns (
          number INTEGER PRIMARY KEY,
          title TEXT,
          midi_file TEXT,
          sections TEXT,
          favorite INTEGER DEFAULT 0
        )
      ''');
      },
    );
  }

  static Future<void> importFromAssetIfNeeded() async {
    final db = await database;
    final count =
        Sqflite.firstIntValue(
          await db.rawQuery('SELECT COUNT(*) FROM hymns'),
        ) ??
        0;
    if (count > 0) return;

    final jsonStr = await rootBundle.loadString('assets/hymns.json');
    final list = jsonDecode(jsonStr) as List<dynamic>;
    final batch = db.batch();
    for (int i = 0; i < list.length; i++) {
      final hymn = Hymn.fromJson(list[i] as Map<String, dynamic>, i + 1);
      batch.insert('hymns', hymn.toMap());
    }
    await batch.commit(noResult: true);
  }

  static Future<List<Hymn>> getAllAlphabetical() async {
    final db = await database;
    final rows = await db.query('hymns', orderBy: 'title COLLATE NOCASE ASC');
    return rows.map((r) => Hymn.fromMap(r)).toList();
  }

  static Future<List<Hymn>> getAllByNumber() async {
    final db = await database;
    final rows = await db.query('hymns', orderBy: 'number ASC');
    return rows.map((r) => Hymn.fromMap(r)).toList();
  }

  static Future<List<Hymn>> getFavorites() async {
    final db = await database;
    final rows = await db.query(
      'hymns',
      where: 'favorite = ?',
      whereArgs: [1],
      orderBy: 'title COLLATE NOCASE ASC',
    );
    return rows.map((r) => Hymn.fromMap(r)).toList();
  }

  static Future<List<Hymn>> search(String query) async {
    final db = await database;
    final rows = await db.query(
      'hymns',
      where: 'title LIKE ?',
      whereArgs: ['%$query%'],
      orderBy: 'title COLLATE NOCASE ASC',
    );
    return rows.map((r) => Hymn.fromMap(r)).toList();
  }

  static Future<Hymn?> getHymn(int number) async {
    final db = await database;
    final rows = await db.query(
      'hymns',
      where: 'number = ?',
      whereArgs: [number],
      limit: 1,
    );
    if (rows.isEmpty) return null;
    return Hymn.fromMap(rows.first);
  }

  static Future<void> setFavorite(int number, bool favorite) async {
    final db = await database;
    await db.update(
      'hymns',
      {'favorite': favorite ? 1 : 0},
      where: 'number = ?',
      whereArgs: [number],
    );
  }
}
