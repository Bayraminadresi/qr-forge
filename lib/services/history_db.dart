import 'package:path/path.dart' as p;
import 'package:sqflite/sqflite.dart';

import '../models/qr_style.dart';

class HistoryEntry {
  final int id;
  final String text;
  final QrStyle style;
  final String? logoPath;
  final DateTime createdAt;

  HistoryEntry({
    required this.id,
    required this.text,
    required this.style,
    required this.logoPath,
    required this.createdAt,
  });
}

class HistoryDb {
  Database? _db;

  Database get _database => _db!;

  Future<void> open() async {
    final path = p.join(await getDatabasesPath(), 'qr_forge.db');
    _db = await openDatabase(
      path,
      version: 1,
      onCreate: (db, version) async {
        await db.execute('''
          CREATE TABLE history(
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            text TEXT NOT NULL,
            style_json TEXT NOT NULL,
            logo_path TEXT,
            created_at INTEGER NOT NULL
          )
        ''');
      },
    );
  }

  /// If the same text + style_json + logo_path exists, only created_at is updated.
  Future<void> upsert(String text, QrStyle style, String? logoPath) async {
    final styleJson = style.toJsonString();
    final now = DateTime.now().millisecondsSinceEpoch;
    final existing = await _database.query(
      'history',
      columns: ['id'],
      where: logoPath == null
          ? 'text = ? AND style_json = ? AND logo_path IS NULL'
          : 'text = ? AND style_json = ? AND logo_path = ?',
      whereArgs: logoPath == null ? [text, styleJson] : [text, styleJson, logoPath],
      limit: 1,
    );
    if (existing.isNotEmpty) {
      await _database.update(
        'history',
        {'created_at': now},
        where: 'id = ?',
        whereArgs: [existing.first['id']],
      );
    } else {
      await _database.insert('history', {
        'text': text,
        'style_json': styleJson,
        'logo_path': logoPath,
        'created_at': now,
      });
    }
  }

  /// `%` and `_` typed by the user are matched literally, not as wildcards.
  Future<List<HistoryEntry>> getAll({String query = ''}) async {
    final escaped = query
        .replaceAll(r'\', r'\\')
        .replaceAll('%', r'\%')
        .replaceAll('_', r'\_');
    final rows = await _database.query(
      'history',
      where: query.isEmpty ? null : r"text LIKE ? ESCAPE '\'",
      whereArgs: query.isEmpty ? null : ['%$escaped%'],
      orderBy: 'created_at DESC',
    );
    return rows
        .map((r) => HistoryEntry(
              id: r['id'] as int,
              text: r['text'] as String,
              style: QrStyle.fromJsonString(r['style_json'] as String),
              logoPath: r['logo_path'] as String?,
              createdAt:
                  DateTime.fromMillisecondsSinceEpoch(r['created_at'] as int),
            ))
        .toList();
  }

  Future<void> delete(int id) async {
    await _database.delete('history', where: 'id = ?', whereArgs: [id]);
  }

  Future<void> deleteAll() async {
    await _database.delete('history');
  }

  Future<int> countByLogo(String path) async {
    final rows = await _database.rawQuery(
      'SELECT COUNT(*) AS c FROM history WHERE logo_path = ?',
      [path],
    );
    return (rows.first['c'] as int?) ?? 0;
  }

  Future<Set<String>> allLogoPaths() async {
    final rows = await _database.rawQuery(
      'SELECT DISTINCT logo_path FROM history WHERE logo_path IS NOT NULL',
    );
    return rows.map((r) => r['logo_path'] as String).toSet();
  }
}
