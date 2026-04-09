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

class GifMergeLogic extends GetxController {
  final RxList<String> paths = <String>[].obs;
  final RxBool busy = false.obs;

  @override
  void onInit() {
    super.onInit();
    final Object? args = Get.arguments;
    if (args is! Map<String, Object?>) {
      return;
    }
    final Object? d = args['draft'];
    if (d is DraftRecord) {
      _restore(d);
      return;
    }
    final Object? pre = args['prefillPaths'];
    if (pre is List<dynamic>) {
      paths.addAll(pre.cast<String>());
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
    } catch (_) {}
  }

  Future<void> addGif() async {
    final String? p = await MediaPickService.pickSingleImageOrGifPath();
    if (p == null) {
      return;
    }
    paths.add(p);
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
    });
    await DbGifMake3Helper.insertDraft(
      featureType: 'merge',
      title: Lang.featureGifMerge,
      payloadJson: json,
    );
    Get.snackbar(Lang.appName, Lang.draftSaved);
    refreshWorksAndStats();
  }

  Future<void> exportGif() async {
    if (paths.isEmpty) {
      Get.snackbar(Lang.appName, Lang.errNoFile);
      return;
    }
    busy.value = true;
    try {
      final List<img.Image> all = <img.Image>[];
      for (final String p in paths) {
        final Uint8List b = await File(p).readAsBytes();
        final List<img.Image> part = GifCodecService.decodeGifAllFrames(b);
        if (part.isEmpty) {
          continue;
        }
        all.addAll(part);
      }
      if (all.isEmpty) {
        Get.snackbar(Lang.appName, Lang.errDecodeGif);
        return;
      }
      final List<img.Image> frames = GifCodecService.alignFrameSizes(all);
      final Uint8List out = GifCodecService.encodeAnimation(
        frames,
        durationCs: 8,
      );
      if (out.isEmpty) {
        Get.snackbar(Lang.appName, Lang.errGeneric);
        return;
      }
      final ExportRecord? rec = await ExportFileService.saveGifExport(
        bytes: out,
        sourceType: 'gif_merge',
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
