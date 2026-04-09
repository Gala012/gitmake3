import 'dart:io';

import 'package:get/get.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:uuid/uuid.dart';

import '../../lang/lang.dart';
import '../../services/media_pick_service.dart';

class MaterialsLogic extends GetxController {
  final RxList<FileSystemEntity> items = <FileSystemEntity>[].obs;
  final Uuid _uuid = Uuid();

  @override
  void onInit() {
    super.onInit();
    reloadFromDisk();
  }

  Future<Directory> materialsDir() async {
    final Directory doc = await getApplicationDocumentsDirectory();
    final Directory d = Directory(p.join(doc.path, 'materials'));
    if (!await d.exists()) {
      await d.create(recursive: true);
    }
    return d;
  }

  Future<void> reloadFromDisk() async {
    final Directory d = await materialsDir();
    items.assignAll(
      d.listSync().whereType<File>().where((File f) {
        final String n = f.path.toLowerCase();
        return n.endsWith('.gif') ||
            n.endsWith('.jpg') ||
            n.endsWith('.jpeg') ||
            n.endsWith('.png');
      }).toList()
        ..sort(
          (FileSystemEntity a, FileSystemEntity b) => b
              .statSync()
              .modified
              .compareTo(a.statSync().modified),
        ),
    );
  }

  Future<void> importFiles() async {
    List<String> list = await MediaPickService.pickImagePathsMulti();
    if (list.isEmpty) {
      final String? one = await MediaPickService.pickSingleImageOrGifPath();
      if (one == null) {
        return;
      }
      list = <String>[one];
    }
    final Directory d = await materialsDir();
    for (final String src in list) {
      final File f = File(src);
      final String ext = p.extension(f.path);
      final String dest =
          p.join(d.path, 'mat_${_uuid.v4()}$ext');
      await f.copy(dest);
    }
    await reloadFromDisk();
    Get.snackbar(Lang.appName, Lang.exportSuccessTitle);
  }

  void openMergeWith(File f) {
    Get.toNamed<void>('/feature/gif_merge', arguments: <String, Object?>{
      'prefillPaths': <String>[f.path],
    });
  }
}
