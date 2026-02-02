import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';
import '../models/audit_session.dart';

class DatabaseHelper {
  static final DatabaseHelper instance = DatabaseHelper._init();
  static Database? _database;

  DatabaseHelper._init();

  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDB('showroom_audit.db');
    return _database!;
  }

  Future<Database> _initDB(String filePath) async {
    final dbPath = await getDatabasesPath();
    final path = join(dbPath, filePath);

    return await openDatabase(
      path,
      version: 1,
      onCreate: _createDB,
    );
  }

  Future<void> _createDB(Database db, int version) async {
    const userTable = '''
    CREATE TABLE users (
      id INTEGER PRIMARY KEY AUTOINCREMENT,
      username TEXT NOT NULL,
      password TEXT NOT NULL
    )
    ''';

    const auditTable = '''
    CREATE TABLE audit_sessions (
      id INTEGER PRIMARY KEY AUTOINCREMENT,
      auditTime TEXT NOT NULL,
      score REAL NOT NULL,
      latitude REAL NOT NULL,
      longitude REAL NOT NULL,
      address TEXT NOT NULL,
      checklist TEXT NOT NULL
    )
    ''';

    await db.execute(userTable);
    await db.execute(auditTable);

    // Seed default users
    await db.insert('users', {'username': 'auditor', 'password': '123'}); // Admin
    await db.insert('users', {'username': 'karyawan', 'password': '456'}); // Staff
  }

  // --- USER OPERATIONS ---
  Future<bool> login(String username, String password) async {
    final db = await instance.database;
    final maps = await db.query(
      'users',
      where: 'username = ? AND password = ?',
      whereArgs: [username, password],
    );
    return maps.isNotEmpty;
  }

  // --- AUDIT OPERATIONS ---
  Future<int> createAuditSession(AuditSession session) async {
    final db = await instance.database;
    return await db.insert('audit_sessions', {
      'auditTime': session.auditTime.toIso8601String(),
      'score': session.score,
      'latitude': session.latitude,
      'longitude': session.longitude,
      'address': session.address,
      'checklist': session.checklist.toString(), // Simplified for now
    });
  }

  Future<List<AuditSession>> getAllAuditSessions() async {
    final db = await instance.database;
    final result = await db.query('audit_sessions', orderBy: 'auditTime DESC');
    return result.map((json) => AuditSession.fromJson({
      ...json,
      'checklist': {} // Placeholder, would need proper parsing
    })).toList();
  }
}
