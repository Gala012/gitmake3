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

class GifCompressLogic extends GetxController {
  final RxnString gifPath = RxnString();
  final RxInt originalBytes = 0.obs;
  final RxDouble scale = 0.65.obs;
  final RxInt frameSkip = 1.obs;
  final RxInt numColors = 128.obs;
  final RxBool busy = false.obs;

  @override
  void onInit() {
    super.onInit();
    final Object? args = Get.arguments;
    if (args is Map<String, Object?> && args['draft'] is DraftRecord) {
      Future<void>.microtask(() => _restore(args['draft']! as DraftRecord));
    }
  }

  Future<void> _restore(DraftRecord d) async {
    try {
      final Map<String, dynamic> m =
          jsonDecode(d.payloadJson) as Map<String, dynamic>;
      final String? p = m['path'] as String?;
      if (p != null) {
        gifPath.value = p;
        originalBytes.value = await File(p).length();
      }
      scale.value = (m['scale'] as num?)?.toDouble() ?? 0.65;
      frameSkip.value = (m['skip'] as num?)?.toInt() ?? 1;
      numColors.value = (m['colors'] as num?)?.toInt() ?? 128;
    } catch (_) {}
  }

  Future<void> pickGif() async {
    final String? p = await MediaPickService.pickSingleImageOrGifPath();
    if (p == null) {
      return;
    }
    gifPath.value = p;
    originalBytes.value = await File(p).length();
  }

  Future<void> saveDraft() async {
    final String? p = gifPath.value;
    if (p == null) {
      Get.snackbar(Lang.appName, Lang.errNoFile);
      return;
    }
    final String json = jsonEncode(<String, Object?>{
      'path': p,
      'scale': scale.value,
      'skip': frameSkip.value,
      'colors': numColors.value,
    });
    await DbGifMake3Helper.insertDraft(
      featureType: 'compress',
      title: Lang.featureGifCompress,
      payloadJson: json,
    );
    Get.snackbar(Lang.appName, Lang.draftSaved);
    refreshWorksAndStats();
  }

  Future<void> exportGif() async {
    final String? p = gifPath.value;
    if (p == null) {
      Get.snackbar(Lang.appName, Lang.errNoFile);
      return;
    }
    busy.value = true;
    try {
      final Uint8List bytesIn = await File(p).readAsBytes();
      final int orig = bytesIn.length;
      List<img.Image> frames =
          GifCodecService.decodeGifAllFrames(bytesIn);
      if (frames.isEmpty) {
        Get.snackbar(Lang.appName, Lang.errDecodeGif);
        return;
      }
      final double sc = scale.value.clamp(0.2, 1.0);
      frames = frames
          .map(
            (img.Image f) => img.copyResize(
              f,
              width: (f.width * sc).round().clamp(16, 4096),
            ),
          )
          .toList();
      frames = GifCodecService.takeEveryK(
        frames,
        frameSkip.value.clamp(1, 10),
      );
      frames = GifCodecService.alignFrameSizes(frames);
      final Uint8List out = GifCodecService.encodeAnimation(
        frames,
        durationCs: 8,
        numColors: numColors.value.clamp(32, 256),
        samplingFactor: numColors.value < 96 ? 6 : 10,
        quantizer: img.QuantizerType.octree,
      );
      if (out.isEmpty) {
        Get.snackbar(Lang.appName, Lang.errGeneric);
        return;
      }
      final ExportRecord? rec = await ExportFileService.saveGifExport(
        bytes: out,
        sourceType: 'gif_compress',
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
