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
      name: map['name'] as String? ?? 'Player',
      score: map['score'] as int? ?? 0,
      rank: rank,
    );
  }
}

class LeaderboardDB {
  static final LeaderboardDB _instance = LeaderboardDB._internal();
  factory LeaderboardDB() => _instance;
  LeaderboardDB._internal();

  Database? _database;

  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDatabase();
    return _database!;
  }

  Future<Database> _initDatabase() async {
    try {
      // Use databaseFactory from sqflite package
      final databasesPath = await getDatabasesPath();
      final path = join(databasesPath, 'flappy_scores.db');

      debugPrint('📂 Database path: $path');

      final db = await openDatabase(
        path,
        version: 2,
        onCreate: (db, version) async {
          debugPrint('✨ Creating new database...');
          await db.execute(
            'CREATE TABLE scores('
            'id INTEGER PRIMARY KEY AUTOINCREMENT, '
            'name TEXT NOT NULL, '
            'score INTEGER NOT NULL, '
            'date TEXT NOT NULL'
            ')',
          );
          debugPrint('✅ Database created successfully');
        },
        onUpgrade: (db, oldVersion, newVersion) async {
          debugPrint('⬆️ Upgrading database from v$oldVersion to v$newVersion');
          if (oldVersion < 2) {
            try {
              await db.execute('ALTER TABLE scores ADD COLUMN name TEXT DEFAULT "Player"');
              debugPrint('✅ Name column added');
            } catch (e) {
              debugPrint('⚠️ Name column might already exist: $e');
            }
          }
        },
      );
      
      debugPrint('✅ Database initialized');
      return db;
    } catch (e, stackTrace) {
      debugPrint('❌ Database initialization error: $e');
      debugPrint('Stack trace: $stackTrace');
      rethrow;
    }
  }

  Future<void> insertScore(String name, int score) async {
    try {
      final db = await database;
      final cleanName = name.trim().isEmpty ? 'Player' : name.trim();
      
      debugPrint('💾 Inserting score: $cleanName - $score');
      
      final id = await db.insert(
        'scores',
        {
          'name': cleanName,
          'score': score,
          'date': DateTime.now().toIso8601String(),
        },
        conflictAlgorithm: ConflictAlgorithm.replace,
      );
      
      debugPrint('✅ Score saved with ID: $id');
    } catch (e, stackTrace) {
      debugPrint('❌ Error saving score: $e');
      debugPrint('Stack trace: $stackTrace');
      rethrow;
    }
  }

  Future<List<LeaderboardEntry>> getTopScores({int limit = 15}) async {
    try {
      final db = await database;
      debugPrint('📊 Fetching top $limit scores...');
      
      final List<Map<String, dynamic>> maps = await db.query(
        'scores',
        orderBy: 'score DESC',
        limit: limit,
      );

      debugPrint('✅ Found ${maps.length} scores');

      return List.generate(
        maps.length,
        (i) => LeaderboardEntry.fromMap(maps[i], i + 1),
      );
    } catch (e) {
      debugPrint('❌ Error fetching scores: $e');
      return [];
    }
  }

  Future<int?> getHighScore() async {
    try {
      final db = await database;
      final List<Map<String, dynamic>> maps = await db.query(
        'scores',
        orderBy: 'score DESC',
        limit: 1,
      );

      if (maps.isEmpty) return null;
      return maps.first['score'] as int?;
    } catch (e) {
      debugPrint('❌ Error fetching high score: $e');
      return null;
    }
  }

  Future<void> clearAllScores() async {
    try {
      final db = await database;
      await db.delete('scores');
      debugPrint('🗑️ All scores cleared');
    } catch (e) {
      debugPrint('❌ Error clearing scores: $e');
    }
  }

  Future<void> close() async {
    final db = _database;
    if (db != null) {
      await db.close();
      _database = null;
      debugPrint('🔒 Database closed');
    }
  }
}

// Helper function for debug printing
void debugPrint(String message) {
  print('[LeaderboardDB] $message');
}