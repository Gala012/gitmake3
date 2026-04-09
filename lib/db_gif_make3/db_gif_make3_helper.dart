import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:sqflite/sqflite.dart';

import 'db_gif_make3_entity.dart';

class DbGifMake3Helper {
  DbGifMake3Helper._();

  static Database? _db;

  static Future<Database> instance() async {
    _db ??= await _open();
    return _db!;
  }

  static Future<Database> _open() async {
    final String dir = (await getApplicationDocumentsDirectory()).path;
    final String path = p.join(dir, 'gif_make3.db');
    return openDatabase(
      path,
      version: 1,
      onCreate: (Database db, int v) async {
        await db.execute('''
CREATE TABLE exports (
  id INTEGER PRIMARY KEY AUTOINCREMENT,
  file_path TEXT NOT NULL,
  file_name TEXT NOT NULL,
  size_bytes INTEGER NOT NULL,
  frame_count INTEGER NOT NULL,
  width INTEGER NOT NULL,
  height INTEGER NOT NULL,
  source_type TEXT NOT NULL,
  created_at INTEGER NOT NULL,
  original_size_bytes INTEGER
);
''');
        await db.execute('''
CREATE TABLE drafts (
  id INTEGER PRIMARY KEY AUTOINCREMENT,
  feature_type TEXT NOT NULL,
  payload_json TEXT NOT NULL,
  title TEXT NOT NULL,
  thumb_path TEXT,
  created_at INTEGER NOT NULL,
  updated_at INTEGER NOT NULL
);
''');
      },
    );
  }

  static Future<int> insertExport(ExportRecord r) async {
    final Database db = await instance();
    return db.insert('exports', r.toMapExcludingId());
  }

  static Future<List<ExportRecord>> listExportsDesc({int limit = 200}) async {
    final Database db = await instance();
    final List<Map<String, Object?>> rows = await db.query(
      'exports',
      orderBy: 'created_at DESC',
      limit: limit,
    );
    return rows.map(ExportRecord.fromMap).toList();
  }

  static Future<int> deleteExportById(int id) async {
    final Database db = await instance();
    return db.delete('exports', where: 'id = ?', whereArgs: <Object>[id]);
  }

  static Future<int> insertDraft({
    required String featureType,
    required String payloadJson,
    required String title,
    String? thumbPath,
  }) async {
    final Database db = await instance();
    final int now = DateTime.now().millisecondsSinceEpoch;
    return db.insert('drafts', <String, Object?>{
      'feature_type': featureType,
      'payload_json': payloadJson,
      'title': title,
      'thumb_path': thumbPath,
      'created_at': now,
      'updated_at': now,
    });
  }

  static Future<List<DraftRecord>> listDraftsDesc({int limit = 200}) async {
    final Database db = await instance();
    final List<Map<String, Object?>> rows = await db.query(
      'drafts',
      orderBy: 'updated_at DESC',
      limit: limit,
    );
    return rows.map(DraftRecord.fromMap).toList();
  }

  static Future<int> deleteDraftById(int id) async {
    final Database db = await instance();
    return db.delete('drafts', where: 'id = ?', whereArgs: <Object>[id]);
  }

  static Future<Map<String, Object?>> exportStats() async {
    final Database db = await instance();
    final int now = DateTime.now().millisecondsSinceEpoch;
    final int weekAgo =
        now - const Duration(days: 7).inMilliseconds;
    final List<Map<String, Object?>> weekRows = await db.rawQuery(
      'SELECT COUNT(*) AS c, COALESCE(SUM(size_bytes),0) AS s FROM exports WHERE created_at >= ?',
      <Object>[weekAgo],
    );
    final List<Map<String, Object?>> allRows = await db.rawQuery(
      'SELECT COUNT(*) AS c, COALESCE(SUM(size_bytes),0) AS s, COALESCE(SUM(original_size_bytes),0) AS o FROM exports',
    );
    final int weekCount = (weekRows.first['c'] as int?) ?? 0;
    final int totalCount = (allRows.first['c'] as int?) ?? 0;
    final int oSum = (allRows.first['o'] as int?) ?? 0;
    final int sSum = (allRows.first['s'] as int?) ?? 0;
    final int saved = (oSum - sSum) < 0 ? 0 : oSum - sSum;
    double avg = 0;
    int compressionSamples = 0;
    final List<Map<String, Object?>> avgRow = await db.rawQuery(
      '''SELECT 
        AVG(CASE WHEN original_size_bytes IS NOT NULL AND original_size_bytes > 0 
          THEN 100.0 * (original_size_bytes - size_bytes) / original_size_bytes END) AS a,
        COUNT(CASE WHEN original_size_bytes IS NOT NULL AND original_size_bytes > 0 THEN 1 END) AS n
      FROM exports''',
    );
    final Object? a = avgRow.first['a'];
    if (a is double) avg = a;
    if (a is int) avg = a.toDouble();
    final Object? nc = avgRow.first['n'];
    if (nc is int) {
      compressionSamples = nc;
    } else if (nc is num) {
      compressionSamples = nc.toInt();
    }
    return <String, Object?>{
      'weekCount': weekCount,
      'totalCount': totalCount,
      'savedBytes': saved > 0 ? saved : 0,
      'avgCompression': avg.isFinite ? avg : 0.0,
      'totalSizeBytes': sSum,
      'compressionSampleCount': compressionSamples,
    };
  }

  static Future<List<Map<String, Object?>>> exportCountsBySourceType() async {
    final Database db = await instance();
    return db.rawQuery(
      '''
SELECT source_type AS source_type, COUNT(*) AS cnt
FROM exports
GROUP BY source_type
ORDER BY cnt DESC
''',
    );
  }

  static Future<List<Map<String, Object?>>> exportDailyCountsFrom(
    int startMsInclusive,
  ) async {
    final Database db = await instance();
    return db.rawQuery(
      '''
SELECT strftime('%Y-%m-%d', CAST(created_at AS REAL) / 1000, 'unixepoch', 'localtime') AS d,
       COUNT(*) AS cnt
FROM exports
WHERE created_at >= ?
GROUP BY d
ORDER BY d ASC
''',
      <Object>[startMsInclusive],
    );
  }

  static Future<int> draftsCount() async {
    final Database db = await instance();
    final List<Map<String, Object?>> rows = await db.rawQuery(
      'SELECT COUNT(*) AS c FROM drafts',
    );
    final Object? v = rows.first['c'];
    if (v is int) return v;
    if (v is num) return v.toInt();
    return 0;
  }

  static Future<void> pruneDraftsOlderThanDays(int days) async {
    if (days < 1) return;
    final Database db = await instance();
    final int cutoff = DateTime.now()
        .subtract(Duration(days: days))
        .millisecondsSinceEpoch;
    await db.delete('drafts', where: 'updated_at < ?', whereArgs: <Object>[cutoff]);
  }
}
