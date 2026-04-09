import 'dart:convert';
import 'dart:typed_data';

import 'package:get/get.dart';
import 'package:image/image.dart' as img;

import '../../db_gif_make3/db_gif_make3_entity.dart';
import '../../db_gif_make3/db_gif_make3_helper.dart';
import '../../lang/lang.dart';
import '../../services/app_prefs.dart';
import '../../services/export_file_service.dart';
import '../../services/gif_codec_service.dart';
import '../../services/media_pick_service.dart';
import '../../services/video_frame_extract_service.dart';
import '../../services/video_meta_service.dart';
import '../../utils/post_export_refresh.dart';
import '../../widgets/export_result_sheet.dart';

class VideoToGifLogic extends GetxController {
  final RxnString videoPath = RxnString();
  final RxInt durationMs = 0.obs;
  final RxInt startMs = 0.obs;
  final RxInt endMs = 0.obs;
  final RxInt fps = 10.obs;
  final RxInt maxWidth = 480.obs;
  final RxBool reverse = false.obs;
  final RxBool busy = false.obs;
  int _fpsCap = 20;

  @override
  void onInit() {
    super.onInit();
    final Object? args = Get.arguments;
    if (args is Map<String, Object?> && args['draft'] is DraftRecord) {
      final DraftRecord d = args['draft']! as DraftRecord;
      Future<void>.microtask(() async {
        _restoreDraft(d);
        await _rebindDuration();
      });
    }
    _loadPrefs();
  }

  Future<void> _loadPrefs() async {
    _fpsCap = (await AppPrefs.getMaxFps()).clamp(5, 20);
    if (fps.value > _fpsCap) {
      fps.value = _fpsCap;
    }
  }

  void _restoreDraft(DraftRecord d) {
    try {
      final Map<String, dynamic> m =
          jsonDecode(d.payloadJson) as Map<String, dynamic>;
      final String? p = m['path'] as String?;
      if (p != null) {
        videoPath.value = p;
      }
      startMs.value = (m['startMs'] as num?)?.toInt() ?? 0;
      endMs.value = (m['endMs'] as num?)?.toInt() ?? 0;
      fps.value = (m['fps'] as num?)?.toInt() ?? 10;
      maxWidth.value = (m['maxWidth'] as num?)?.toInt() ?? 480;
      reverse.value = m['reverse'] == true;
      _rebindDuration();
    } catch (_) {}
  }

  Future<void> _rebindDuration() async {
    final String? p = videoPath.value;
    if (p == null) {
      return;
    }
    final Duration? d = await VideoMetaService.videoDuration(p);
    if (d != null) {
      durationMs.value = d.inMilliseconds;
      if (endMs.value == 0 || endMs.value > durationMs.value) {
        endMs.value = durationMs.value;
      }
      if (startMs.value > endMs.value) {
        startMs.value = 0;
      }
    }
  }

  Future<void> pickVideo() async {
    final String? p = await MediaPickService.pickVideoPath();
    if (p == null) {
      return;
    }
    videoPath.value = p;
    await _rebindDuration();
  }

  int get fpsCap => _fpsCap;

  Future<void> saveDraft() async {
    final String? p = videoPath.value;
    if (p == null) {
      Get.snackbar(Lang.appName, Lang.errNoFile);
      return;
    }
    final String json = jsonEncode(<String, Object?>{
      'path': p,
      'startMs': startMs.value,
      'endMs': endMs.value,
      'fps': fps.value,
      'maxWidth': maxWidth.value,
      'reverse': reverse.value,
    });
    await DbGifMake3Helper.insertDraft(
      featureType: 'video',
      title: Lang.featureVideoToGif,
      payloadJson: json,
    );
    Get.snackbar(Lang.appName, Lang.draftSaved);
    refreshWorksAndStats();
  }

  Future<void> exportGif() async {
    final String? p = videoPath.value;
    if (p == null) {
      Get.snackbar(Lang.appName, Lang.errNoFile);
      return;
    }
    if (endMs.value <= startMs.value) {
      Get.snackbar(Lang.appName, Lang.errGeneric);
      return;
    }
    busy.value = true;
    try {
      await _loadPrefs();
      final int f = fps.value.clamp(1, _fpsCap);
      List<img.Image> frames = await VideoFrameExtractService.extractFrames(
        videoPath: p,
        startMs: startMs.value,
        endMs: endMs.value,
        fps: f,
        maxWidth: maxWidth.value.clamp(120, 1280),
      );
      if (frames.isEmpty) {
        Get.snackbar(Lang.appName, Lang.errGeneric);
        return;
      }
      if (reverse.value) {
        frames = frames.reversed.toList();
      }
      final int msPerFrame = (1000 / f).round().clamp(1, 1000);
      final int durationCs = (msPerFrame / 10).round().clamp(2, 100);
      final Uint8List bytes = GifCodecService.encodeAnimation(
        frames,
        durationCs: durationCs,
      );
      if (bytes.isEmpty) {
        Get.snackbar(Lang.appName, Lang.errGeneric);
        return;
      }
      final int w = frames.first.width;
      final int h = frames.first.height;
      final ExportRecord? rec = await ExportFileService.saveGifExport(
        bytes: bytes,
        sourceType: 'video_to_gif',
        frameCount: frames.length,
        width: w,
        height: h,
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
