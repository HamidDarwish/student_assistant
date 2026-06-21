import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';
import '../models/chat_message.dart';
import '../../core/constants/app_constants.dart';

class DbHelper {
  static Database? _db;

  static Future<Database> get database async {
    _db ??= await _initDb();
    return _db!;
  }

  static Future<Database> _initDb() async {
    final dbPath = await getDatabasesPath();
    final path = join(dbPath, AppConstants.dbName);

    return await openDatabase(
      path,
      version: AppConstants.dbVersion,
      onCreate: _onCreate,
    );
  }

  static Future<void> _onCreate(Database db, int version) async {
    await db.execute('''
      CREATE TABLE ${AppConstants.tableMessages} (
        id TEXT PRIMARY KEY,
        content TEXT NOT NULL,
        role TEXT NOT NULL,
        created_at TEXT NOT NULL
      )
    ''');

    await db.execute('''
      CREATE TABLE ${AppConstants.tableQuizzes} (
        id TEXT PRIMARY KEY,
        title TEXT NOT NULL,
        source_text TEXT NOT NULL,
        questions_json TEXT NOT NULL,
        score REAL DEFAULT 0,
        created_at TEXT NOT NULL
      )
    ''');
  }

  // Messages
  static Future<void> insertMessage(ChatMessage message) async {
    final db = await database;
    await db.insert(
      AppConstants.tableMessages,
      message.toMap(),
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  static Future<List<ChatMessage>> getMessages() async {
    final db = await database;
    final maps = await db.query(
      AppConstants.tableMessages,
      orderBy: 'created_at ASC',
    );
    return maps.map((m) => ChatMessage.fromMap(m)).toList();
  }

  static Future<void> clearMessages() async {
    final db = await database;
    await db.delete(AppConstants.tableMessages);
  }

  // Quizzes
  static Future<void> insertQuiz({
    required String id,
    required String title,
    required String sourceText,
    required String questionsJson,
    required double score,
  }) async {
    final db = await database;
    await db.insert(
      AppConstants.tableQuizzes,
      {
        'id': id,
        'title': title,
        'source_text': sourceText,
        'questions_json': questionsJson,
        'score': score,
        'created_at': DateTime.now().toIso8601String(),
      },
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  static Future<List<Map<String, dynamic>>> getQuizzes() async {
    final db = await database;
    return await db.query(
      AppConstants.tableQuizzes,
      orderBy: 'created_at DESC',
    );
  }

  static Future<void> closeDb() async {
    final db = await database;
    await db.close();
    _db = null;
  }
}