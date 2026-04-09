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

class GifReverseLogic extends GetxController {
  final RxnString gifPath = RxnString();
  final RxBool busy = false.obs;
  final RxInt frameCount = 0.obs;
  final RxInt originalBytes = 0.obs;

  Future<void> _reloadMeta() async {
    frameCount.value = 0;
    final String? p = gifPath.value;
    if (p == null) {
      return;
    }
    final Uint8List b = await File(p).readAsBytes();
    final List<img.Image> f = GifCodecService.decodeGifAllFrames(b);
    frameCount.value = f.length;
  }

  @override
  void onInit() {
    super.onInit();
    final Object? args = Get.arguments;
    if (args is Map<String, Object?> && args['draft'] is DraftRecord) {
      Future<void>.microtask(() async {
        _restore(args['draft']! as DraftRecord);
        final String? p = gifPath.value;
        if (p != null && await File(p).exists()) {
          originalBytes.value = await File(p).length();
        }
        await _reloadMeta();
      });
    }
  }

  void _restore(DraftRecord d) {
    try {
      final Map<String, dynamic> m =
          jsonDecode(d.payloadJson) as Map<String, dynamic>;
      final String? p = m['path'] as String?;
      if (p != null) {
        gifPath.value = p;
      }
    } catch (_) {}
  }

  Future<void> pickGif() async {
    final String? p = await MediaPickService.pickSingleImageOrGifPath();
    if (p == null) {
      return;
    }
    gifPath.value = p;
    originalBytes.value = await File(p).length();
    await _reloadMeta();
  }

  Future<void> saveDraft() async {
    final String? p = gifPath.value;
    if (p == null) {
      Get.snackbar(Lang.appName, Lang.errNoFile);
      return;
    }
    final String json = jsonEncode(<String, Object?>{
      'path': p,
    });
    await DbGifMake3Helper.insertDraft(
      featureType: 'reverse',
      title: Lang.featureGifReverse,
      payloadJson: json,
    );
    Get.snackbar(Lang.appName, Lang.draftSaved);
    refreshWorksAndStats();
  }

  Future<void> exportReversed() async {
    final String? p = gifPath.value;
    if (p == null) {
      Get.snackbar(Lang.appName, Lang.errNoFile);
      return;
    }
    busy.value = true;
    try {
      final Uint8List bytesIn = await File(p).readAsBytes();
      final int orig = bytesIn.length;
      List<img.Image> frames = GifCodecService.decodeGifAllFrames(bytesIn);
      if (frames.isEmpty) {
        Get.snackbar(Lang.appName, Lang.errDecodeGif);
        return;
      }
      frames = GifCodecService.reverseFrames(frames);
      frames = GifCodecService.alignFrameSizes(frames);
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
        sourceType: 'gif_reverse',
        frameCount: frames.length,
        width: frames.first.width,
        height: frames.first.height,
        originalSizeBytes: orig,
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
