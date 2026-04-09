import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:get/get.dart';
import 'package:image/image.dart' as img;

import '../../db_gif_make3/db_gif_make3_entity.dart';
import '../../db_gif_make3/db_gif_make3_helper.dart';
import '../../lang/lang.dart';
import '../../services/export_file_service.dart';
import '../../services/gif_codec_service.dart';
import '../../services/media_pick_service.dart';
import '../../utils/post_export_refresh.dart';
import '../../widgets/export_result_sheet.dart';

class ImagesToGifLogic extends GetxController {
  final RxList<String> paths = <String>[].obs;
  final RxInt frameDurationCs = 8.obs;
  final RxBool busy = false.obs;

  @override
  void onInit() {
    super.onInit();
    final Object? args = Get.arguments;
    if (args is Map<String, Object?> && args['draft'] is DraftRecord) {
      Future<void>.microtask(
        () async => _restore(args['draft']! as DraftRecord),
      );
    }
  }

  void _restore(DraftRecord d) {
    try {
      final Map<String, dynamic> m =
          jsonDecode(d.payloadJson) as Map<String, dynamic>;
      final List<dynamic>? list = m['paths'] as List<dynamic>?;
      if (list != null) {
        paths.assignAll(list.cast<String>());
      }
      frameDurationCs.value = (m['durationCs'] as num?)?.toInt() ?? 8;
    } catch (_) {}
  }

  Future<void> pickImages() async {
    final List<String> list = await MediaPickService.pickImagePathsMulti();
    if (list.isEmpty) {
      return;
    }
    paths.addAll(list);
  }

  void removeAt(int i) {
    paths.removeAt(i);
  }

  void reorder(int oldIndex, int newIndex) {
    if (newIndex > oldIndex) {
      newIndex -= 1;
    }
    final String x = paths.removeAt(oldIndex);
    paths.insert(newIndex, x);
  }

  Future<void> saveDraft() async {
    if (paths.isEmpty) {
      Get.snackbar(Lang.appName, Lang.errNoFile);
      return;
    }
    final String json = jsonEncode(<String, Object?>{
      'paths': paths.toList(),
      'durationCs': frameDurationCs.value,
    });
    await DbGifMake3Helper.insertDraft(
      featureType: 'images',
      title: Lang.featureImagesToGif,
      payloadJson: json,
    );
    Get.snackbar(Lang.appName, Lang.draftSaved);
    refreshWorksAndStats();
  }

  Future<List<img.Image>> _loadFrames() async {
    final List<img.Image> raw = <img.Image>[];
    for (final String p in paths) {
      final Uint8List b = await File(p).readAsBytes();
      final img.Image? im = img.decodeImage(b);
      if (im != null) {
        raw.add(im);
      }
    }
    return GifCodecService.alignFrameSizes(raw);
  }

  Future<void> exportGif() async {
    if (paths.isEmpty) {
      Get.snackbar(Lang.appName, Lang.errNoFile);
      return;
    }
    busy.value = true;
    try {
      final List<img.Image> frames = await _loadFrames();
      if (frames.isEmpty) {
        Get.snackbar(Lang.appName, Lang.errGeneric);
        return;
      }
      final int dcs = frameDurationCs.value.clamp(2, 200);
      final Uint8List bytes = GifCodecService.encodeAnimation(
        frames,
        durationCs: dcs,
      );
      if (bytes.isEmpty) {
        Get.snackbar(Lang.appName, Lang.errGeneric);
        return;
      }
      final ExportRecord? rec = await ExportFileService.saveGifExport(
        bytes: bytes,
        sourceType: 'images_to_gif',
        frameCount: frames.length,
        width: frames.first.width,
        height: frames.first.height,
      );
      if (rec != null) {
        refreshWorksAndStats();
        await showExportResultSheet(record: rec);
      }
    } catch (_) {
      Get.snackbar(Lang.appName, Lang.errGeneric);
    } finally {
      busy.value = false;
    }
  }
}
