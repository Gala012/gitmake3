class ExportRecord {
  ExportRecord({
    required this.id,
    required this.filePath,
    required this.fileName,
    required this.sizeBytes,
    required this.frameCount,
    required this.width,
    required this.height,
    required this.sourceType,
    required this.createdAt,
    this.originalSizeBytes,
  });

  final int id;
  final String filePath;
  final String fileName;
  final int sizeBytes;
  final int frameCount;
  final int width;
  final int height;
  final String sourceType;
  final int createdAt;
  final int? originalSizeBytes;

  Map<String, Object?> toMapExcludingId() {
    return <String, Object?>{
      'file_path': filePath,
      'file_name': fileName,
      'size_bytes': sizeBytes,
      'frame_count': frameCount,
      'width': width,
      'height': height,
      'source_type': sourceType,
      'created_at': createdAt,
      'original_size_bytes': originalSizeBytes,
    };
  }

  static ExportRecord fromMap(Map<String, Object?> m) {
    return ExportRecord(
      id: m['id']! as int,
      filePath: m['file_path']! as String,
      fileName: m['file_name']! as String,
      sizeBytes: m['size_bytes']! as int,
      frameCount: m['frame_count']! as int,
      width: m['width']! as int,
      height: m['height']! as int,
      sourceType: m['source_type']! as String,
      createdAt: m['created_at']! as int,
      originalSizeBytes: m['original_size_bytes'] as int?,
    );
  }
}

class DraftRecord {
  DraftRecord({
    required this.id,
    required this.featureType,
    required this.payloadJson,
    required this.title,
    this.thumbPath,
    required this.createdAt,
    required this.updatedAt,
  });

  final int id;
  final String featureType;
  final String payloadJson;
  final String title;
  final String? thumbPath;
  final int createdAt;
  final int updatedAt;

  static DraftRecord fromMap(Map<String, Object?> m) {
    return DraftRecord(
      id: m['id']! as int,
      featureType: m['feature_type']! as String,
      payloadJson: m['payload_json']! as String,
      title: m['title']! as String,
      thumbPath: m['thumb_path'] as String?,
      createdAt: m['created_at']! as int,
      updatedAt: m['updated_at']! as int,
    );
  }
}
