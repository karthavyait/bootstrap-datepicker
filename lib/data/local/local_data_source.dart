import 'package:path/path.dart';
import 'package:path_provider/path_provider.dart';
import 'package:sqflite/sqflite.dart';
import 'package:viveka_anubhuti/models/exhibit.dart';

class LocalDataSource {
  static final LocalDataSource instance = LocalDataSource._internal();
  static Database? _database;

  LocalDataSource._internal();

  Future<Database> get database async {
    if (_database != null) {
      return _database!;
    }
    _database = await _initDatabase();
    return _database!;
  }

  Future<Database> _initDatabase() async {
    final documentsDirectory = await getApplicationDocumentsDirectory();
    final path = join(documentsDirectory.path, 'viveka_anubhuti.db');
    return openDatabase(
      path,
      version: 1,
      onCreate: (db, version) async {
        await db.execute('''
          CREATE TABLE exhibits (
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            title TEXT NOT NULL,
            description TEXT NOT NULL,
            imagePath TEXT,
            audioPath TEXT,
            createdAt TEXT NOT NULL
          )
        ''');
      },
      onOpen: (db) async {
        await _insertSampleDataIfNeeded(db);
      },
    );
  }

  Future<void> _insertSampleDataIfNeeded(Database db) async {
    final count = Sqflite.firstIntValue(
      await db.rawQuery('SELECT COUNT(*) FROM exhibits'),
    );
    if (count != null && count > 0) {
      return;
    }

    final now = DateTime.now().toIso8601String();
    final samples = [
      Exhibit(
        title: 'The Awakening Gallery',
        description:
            'Explore the origins of Vivekananda\'s journey with rare photographs and manuscripts.',
        createdAt: now,
      ),
      Exhibit(
        title: 'Chicago Address',
        description:
            'Relive the historic 1893 address through curated artifacts and interpretive panels.',
        createdAt: now,
      ),
      Exhibit(
        title: 'Meditation Space',
        description:
            'A quiet corner showcasing reflections on spirituality and service.',
        createdAt: now,
      ),
    ];

    for (final exhibit in samples) {
      await db.insert('exhibits', exhibit.toMap());
    }
  }

  Future<List<Exhibit>> fetchExhibits() async {
    final db = await database;
    final maps = await db.query(
      'exhibits',
      orderBy: 'createdAt DESC, id DESC',
    );
    return maps.map(Exhibit.fromMap).toList();
  }

  Future<int> insertExhibit(Exhibit exhibit) async {
    final db = await database;
    return db.insert('exhibits', exhibit.toMap());
  }

  Future<int> updateExhibit(Exhibit exhibit) async {
    final db = await database;
    return db.update(
      'exhibits',
      exhibit.toMap(),
      where: 'id = ?',
      whereArgs: [exhibit.id],
    );
  }

  Future<int> deleteExhibit(int id) async {
    final db = await database;
    return db.delete('exhibits', where: 'id = ?', whereArgs: [id]);
  }
}
