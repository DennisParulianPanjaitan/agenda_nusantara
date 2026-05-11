import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';
import '../models/user.dart';

class DatabaseHelper {

  // =========================
  // SINGLETON
  // =========================
  static final DatabaseHelper instance =
      DatabaseHelper._init();

  static Database? _database;

  DatabaseHelper._init();

  // =========================
  // GET DATABASE
  // =========================
  Future<Database> get database async {

    if (_database != null) {
      return _database!;
    }

    _database = await _initDB('agenda.db');

    return _database!;
  }

  // =========================
  // INIT DATABASE
  // =========================
  Future<Database> _initDB(String filePath)
      async {

    final dbPath =
        await getDatabasesPath();

    final path =
        join(dbPath, filePath);

    return await openDatabase(

      path,

      version: 1,

      onCreate: _createDB,

    );
  }

  // =========================
  // CREATE TABLE
  // =========================
  Future _createDB(
      Database db,
      int version,
      ) async {

    // =========================
    // TABLE USERS
    // =========================
    await db.execute('''

      CREATE TABLE users (

        id INTEGER PRIMARY KEY AUTOINCREMENT,

        username TEXT NOT NULL UNIQUE,

        password TEXT NOT NULL

      )

    ''');

    // =========================
    // TABLE TASKS
    // =========================
    await db.execute('''

      CREATE TABLE tasks (

        id INTEGER PRIMARY KEY AUTOINCREMENT,

        title TEXT NOT NULL,

        description TEXT,

        due_date TEXT NOT NULL,

        category TEXT NOT NULL,

        is_completed INTEGER DEFAULT 0,

        created_date TEXT NOT NULL

      )

    ''');

    // =========================
    // INSERT DEFAULT USER
    // =========================
    try {
      await db.insert('users', {
        'username': 'user',
        'password': 'user',
      });
      print('✅ Default user inserted successfully');
    } catch (e) {
      print('❌ Error inserting default user: $e');
    }
  }

  // =========================
  // DEBUG - CEK SEMUA USER DI DATABASE
  // =========================
  Future<void> debugPrintAllUsers() async {
    final db = await database;
    List<Map<String, dynamic>> users = await db.query('users');
    print('=== ALL USERS IN DATABASE ===');
    for (var user in users) {
      print('ID: ${user['id']}, Username: ${user['username']}, Password: ${user['password']}');
    }
    print('Total users: ${users.length}');
  }

  // =========================
  // LOGIN - CARI USER BERDASARKAN USERNAME & PASSWORD
  // =========================
  Future<User?> getUserByUsernamePassword(
      String username, String password) async {

    final db = await database;

    try {
      print('📱 Searching user: $username / $password');

      // Query ke database cari user dengan username & password yang cocok
      List<Map<String, dynamic>> result = await db.query(
        'users',
        where: 'username = ? AND password = ?',
        whereArgs: [username, password],
      );

      print('📊 Query result count: ${result.length}');
      for (var row in result) {
        print('   - Row: $row');
      }

      // Jika ketemu, convert ke User object
      if (result.isNotEmpty) {
        print('✅ User found!');
        return User.fromMap(result.first);
      }

      // Jika tidak ketemu, return null
      print('❌ User not found');
      return null;
    } catch (e) {
      print('⚠️ Error during login: $e');
      return null;
    }
  }

  // =========================
  // UPDATE PASSWORD - HANYA USER 'user'
  // =========================
  Future<bool> updatePassword(
      String currentPassword, String newPassword) async {

    final db = await database;

    try {
      // Cek password lama cocok atau tidak
      List<Map<String, dynamic>> result = await db.query(
        'users',
        where: 'username = ? AND password = ?',
        whereArgs: ['user', currentPassword],
      );

      // Jika password lama tidak cocok
      if (result.isEmpty) {
        return false;
      }

      // Update password baru
      await db.update(
        'users',
        {'password': newPassword},
        where: 'username = ?',
        whereArgs: ['user'],
      );

      return true;
    } catch (e) {
      print('Error updating password: $e');
      return false;
    }
  }
}