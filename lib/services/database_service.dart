import 'package:sqflite/sqflite.dart';
import 'package:path_provider/path_provider.dart';
import 'package:path/path.dart';
import '../models/day.dart';
import '../models/day_entry.dart';
import '../models/pending_action.dart';

class DatabaseService {
  static Database? _db;

  static Future<Database> get database async {
    _db ??= await _initDB();
    return _db!;
  }

  static Future<Database> _initDB() async {
    final dir = await getApplicationDocumentsDirectory();
    final path = join(dir.path, 'coach_life.db');
    return openDatabase(path, version: 1, onCreate: _onCreate);
  }

  static Future _onCreate(Database db, int version) async {
    await db.execute('''
      CREATE TABLE days (
        id TEXT PRIMARY KEY,
        user_id TEXT NOT NULL,
        date TEXT NOT NULL,
        status TEXT NOT NULL,
        completion_rate INTEGER DEFAULT 0,
        discipline_streak INTEGER DEFAULT 0,
        created_at TEXT NOT NULL,
        synced INTEGER DEFAULT 0
      )
    ''');
    await db.execute('''
      CREATE TABLE day_entries (
        id TEXT PRIMARY KEY,
        day_id TEXT NOT NULL,
        user_id TEXT NOT NULL,
        type TEXT NOT NULL,
        concept_id TEXT,
        raw_text TEXT NOT NULL,
        status TEXT,
        created_at TEXT NOT NULL,
        synced INTEGER DEFAULT 0
      )
    ''');
    await db.execute('''
      CREATE TABLE pending_actions (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        method TEXT NOT NULL,
        endpoint TEXT NOT NULL,
        body TEXT NOT NULL,
        created_at TEXT NOT NULL
      )
    ''');
    await db.execute('''
      CREATE TABLE users (
        id TEXT PRIMARY KEY,
        username TEXT NOT NULL,
        email TEXT NOT NULL,
        first_name TEXT NOT NULL,
        token TEXT,
        refresh_token TEXT
      )
    ''');
  }

  // Days
  static Future<void> insertDay(Day day, {bool synced = false}) async {
    final db = await database;
    await db.insert('days', {
      ...day.toJson(),
      'synced': synced ? 1 : 0,
    }, conflictAlgorithm: ConflictAlgorithm.replace);
  }

  static Future<List<Day>> getDays() async {
    final db = await database;
    final maps = await db.query('days', orderBy: 'date DESC');
    return maps.map((m) => Day.fromJson(m)).toList();
  }

  static Future<Day?> getDay(String id) async {
    final db = await database;
    final maps = await db.query('days', where: 'id = ?', whereArgs: [id]);
    if (maps.isEmpty) return null;
    return Day.fromJson(maps.first);
  }

  static Future<void> deleteDay(String id) async {
    final db = await database;
    await db.delete('days', where: 'id = ?', whereArgs: [id]);
    await db.delete('day_entries', where: 'day_id = ?', whereArgs: [id]);
  }

  // Entries
  static Future<void> insertEntry(DayEntry entry, {bool synced = false}) async {
    final db = await database;
    await db.insert('day_entries', {
      ...entry.toJson(),
      'synced': synced ? 1 : 0,
    }, conflictAlgorithm: ConflictAlgorithm.replace);
  }

  static Future<List<DayEntry>> getEntries(String dayId) async {
    final db = await database;
    final maps = await db.query('day_entries', where: 'day_id = ?', orderBy: 'created_at', whereArgs: [dayId]);
    return maps.map((m) => DayEntry.fromJson(m)).toList();
  }

  // Pending actions
  static Future<void> insertPendingAction(PendingAction action) async {
    final db = await database;
    await db.insert('pending_actions', action.toMap());
  }

  static Future<List<PendingAction>> getPendingActions() async {
    final db = await database;
    final maps = await db.query('pending_actions', orderBy: 'created_at ASC');
    return maps.map((m) => PendingAction.fromMap(m)).toList();
  }

  static Future<void> deletePendingAction(int id) async {
    final db = await database;
    await db.delete('pending_actions', where: 'id = ?', whereArgs: [id]);
  }

  // User
  static Future<void> saveUser(Map<String, dynamic> user, String token, String refreshToken) async {
    final db = await database;
    await db.insert('users', {
      'id': user['id'],
      'username': user['username'],
      'email': user['email'],
      'first_name': user['first_name'],
      'token': token,
      'refresh_token': refreshToken,
    }, conflictAlgorithm: ConflictAlgorithm.replace);
  }

  static Future<Map<String, dynamic>?> getUser() async {
    final db = await database;
    final maps = await db.query('users', limit: 1);
    if (maps.isEmpty) return null;
    return maps.first;
  }

  static Future<void> clearUser() async {
    final db = await database;
    await db.delete('users');
  }
}
