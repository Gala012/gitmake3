import 'dart:io';

import 'package:image_picker/image_picker.dart';
import 'package:path_provider/path_provider.dart';
import 'package:uuid/uuid.dart';

class MediaPickService {
  MediaPickService._();

  static final ImagePicker _picker = ImagePicker();
  static final Uuid _uuid = Uuid();

  static Future<String?> resolvePath(XFile file) async {
    String path = file.path;
    if (path.isEmpty) {
      return null;
    }
    if (Platform.isAndroid && !path.startsWith('/')) {
      final Directory dir = await getTemporaryDirectory();
      final File out = File('${dir.path}/pick_${_uuid.v4()}');
      await out.writeAsBytes(await file.readAsBytes());
      return out.path;
    }
    final File f = File(path);
    if (!await f.exists()) {
      final Directory dir = await getTemporaryDirectory();
      final File out = File('${dir.path}/pick_${_uuid.v4()}');
      await out.writeAsBytes(await file.readAsBytes());
      return out.path;
    }
    return path;
  }

  static Future<String?> pickVideoPath() async {
    final XFile? file = await _picker.pickVideo(source: ImageSource.gallery);
    if (file == null) return null;
    return resolvePath(file);
  }

  static Future<List<String>> pickImagePathsMulti() async {
    final List<XFile> files = await _picker.pickMultiImage();
    final List<String> out = <String>[];
    for (final XFile f in files) {
      final String? p = await resolvePath(f);
      if (p != null) out.add(p);
    }
    return out;
  }

  static Future<String?> pickSingleImageOrGifPath() async {
    final XFile? file =
        await _picker.pickImage(source: ImageSource.gallery);
    if (file == null) return null;
    return resolvePath(file);
  }
}
