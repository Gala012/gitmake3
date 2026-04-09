import 'dart:io';
import 'dart:typed_data';

import 'package:gal/gal.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:uuid/uuid.dart';

import '../db_gif_make3/db_gif_make3_entity.dart';
import '../db_gif_make3/db_gif_make3_helper.dart';

class ExportFileService {
  ExportFileService._();

  static final Uuid _uuid = Uuid();

  static Future<Directory> exportsDir() async {
    final Directory doc = await getApplicationDocumentsDirectory();
    final Directory dir = Directory(p.join(doc.path, 'exports'));
    if (!await dir.exists()) {
      await dir.create(recursive: true);
    }
    return dir;
  }

  static Future<ExportRecord?> saveGifExport({
    required Uint8List bytes,
    required String sourceType,
    int frameCount = 0,
    int width = 0,
    int height = 0,
    int? originalSizeBytes,
  }) async {
    final Directory dir = await exportsDir();
    final String name = 'gif_${_uuid.v4()}.gif';
    final String path = p.join(dir.path, name);
    final File file = File(path);
    await file.writeAsBytes(bytes, flush: true);
    final int size = await file.length();
    if (width == 0 || height == 0) {
      width = 1;
      height = 1;
    }
    final ExportRecord r = ExportRecord(
      id: 0,
      filePath: path,
      fileName: name,
      sizeBytes: size,
      frameCount: frameCount > 0 ? frameCount : 1,
      width: width,
      height: height,
      sourceType: sourceType,
      createdAt: DateTime.now().millisecondsSinceEpoch,
      originalSizeBytes: originalSizeBytes,
    );
    final int newId = await DbGifMake3Helper.insertExport(r);
    return ExportRecord(
      id: newId,
      filePath: r.filePath,
      fileName: r.fileName,
      sizeBytes: r.sizeBytes,
      frameCount: r.frameCount,
      width: r.width,
      height: r.height,
      sourceType: r.sourceType,
      createdAt: r.createdAt,
      originalSizeBytes: r.originalSizeBytes,
    );
  }

  static Future<bool> savePngExport(Uint8List bytes) async {
    final Directory dir = await exportsDir();
    final String path = p.join(dir.path, 'frame_${_uuid.v4()}.png');
    await File(path).writeAsBytes(bytes, flush: true);
    await DbGifMake3Helper.insertExport(
      ExportRecord(
        id: 0,
        filePath: path,
        fileName: p.basename(path),
        sizeBytes: bytes.length,
        frameCount: 1,
        width: 1,
        height: 1,
        sourceType: 'split_frame',
        createdAt: DateTime.now().millisecondsSinceEpoch,
      ),
    );
    return true;
  }

  static Future<void> copyToGallery(String filePath) async {
    final bool ok = await Gal.requestAccess(toAlbum: true);
    if (!ok) {
      throw StateError('no_gallery_permission');
    }
    await Gal.putImage(filePath, album: 'GIF Studio');
  }

  static Future<void> deleteFileIfExists(String path) async {
    final File f = File(path);
    if (await f.exists()) {
      await f.delete();
    }
  }
}
