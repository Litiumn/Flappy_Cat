import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';

class LeaderboardEntry {
  final String name;
  final int score;
  final int rank;

  LeaderboardEntry({
    required this.name,
    required this.score,
    required this.rank,
  });

  factory LeaderboardEntry.fromMap(Map<String, dynamic> map, int rank) {
    return LeaderboardEntry(
      name: map['name'] as String,
      score: map['score'] as int,
      rank: rank,
    );
  }
}

class LeaderboardDB {
  // Singleton pattern
  static final LeaderboardDB _instance = LeaderboardDB._internal();
  factory LeaderboardDB() => _instance;
  LeaderboardDB._internal();

  Database? _database;

  // Getter to access the database
  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDatabase();
    return _database!;
  }

  Future<Database> _initDatabase() async {
    final dbPath = await getDatabasesPath();
    final path = join(dbPath, 'flappy_scores.db');

    return await openDatabase(
      path,
      version: 2,
      onCreate: (db, version) async {
        await db.execute(
          'CREATE TABLE scores(id INTEGER PRIMARY KEY AUTOINCREMENT, name TEXT, score INTEGER, date TEXT)',
        );
      },
      onUpgrade: (db, oldVersion, newVersion) async {
        if (oldVersion < 2) {
          // Add name column if upgrading from version 1
          await db.execute('ALTER TABLE scores ADD COLUMN name TEXT');
        }
      },
    );
  }

  Future<void> insertScore(String name, int score) async {
    final db = await database;
    await db.insert(
      'scores',
      {
        'name': name,
        'score': score,
        'date': DateTime.now().toIso8601String(),
      },
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
    print('Score inserted: $name - $score'); // Debug log
  }

  Future<List<LeaderboardEntry>> getTopScores({int limit = 15}) async {
    final db = await database;
    final List<Map<String, dynamic>> maps = await db.query(
      'scores',
      orderBy: 'score DESC',
      limit: limit,
    );

    print('Fetched ${maps.length} scores from database'); // Debug log

    return List.generate(
      maps.length,
      (i) => LeaderboardEntry.fromMap(maps[i], i + 1),
    );
  }

  Future<int?> getHighScore() async {
    final db = await database;
    final List<Map<String, dynamic>> maps = await db.query(
      'scores',
      orderBy: 'score DESC',
      limit: 1,
    );

    if (maps.isEmpty) return null;
    return maps.first['score'] as int;
  }

  // Method to clear all scores (useful for testing)
  Future<void> clearAllScores() async {
    final db = await database;
    await db.delete('scores');
    print('All scores cleared');
  }
}
