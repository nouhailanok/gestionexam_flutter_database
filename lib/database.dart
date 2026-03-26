import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';

class DatabaseHelper {
  static final DatabaseHelper instance = DatabaseHelper._init();
  static Database? _database;

  DatabaseHelper._init();

  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDB('students.db');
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

  Future _createDB(Database db, int version) async {

    await db.execute('''
    CREATE TABLE exams (
      id INTEGER PRIMARY KEY AUTOINCREMENT,
      exam_name TEXT
    )
    ''');
  }

  // ajouter exam
  Future<int> insertExam(String name) async {

    final db = await instance.database;

    return await db.insert(
      'exams',
      {'exam_name': name},
    );
  }

  // afficher exams
  Future<List<Map<String, dynamic>>> getExams() async {

    final db = await instance.database;

    return await db.query('exams');
  }


  // modifier exam
  Future<int> updateExam(int id, String newName) async {

    final db = await instance.database;
    print("UPDATE ID: $id NAME: $newName");

    return await db.update(
      'exams',
      {'exam_name': newName},
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  // supprimer exam

  Future<int> deleteExam(int id) async {

    final db = await instance.database;

    return await db.delete(
      'exams',
      where: 'id = ?',
      whereArgs: [id],
    );
  }

}