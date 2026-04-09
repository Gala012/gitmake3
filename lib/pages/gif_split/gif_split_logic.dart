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

class GifSplitLogic extends GetxController {
  final RxnString gifPath = RxnString();
  final RxList<img.Image> frames = <img.Image>[].obs;
  final RxList<Uint8List> thumbs = <Uint8List>[].obs;
  final RxSet<int> selected = <int>{}.obs;
  final RxBool busy = false.obs;

  @override
  void onInit() {
    super.onInit();
    final Object? args = Get.arguments;
    if (args is Map<String, Object?> && args['draft'] is DraftRecord) {
      final DraftRecord d = args['draft']! as DraftRecord;
      Future<void>.microtask(() => _restoreDraft(d));
    }
  }

  Future<void> _restoreDraft(DraftRecord d) async {
    try {
      final Map<String, dynamic> m =
          jsonDecode(d.payloadJson) as Map<String, dynamic>;
      final String? p = m['path'] as String?;
      if (p != null) {
        gifPath.value = p;
        await _decode();
      }
    } catch (_) {}
  }

  Future<void> pickGif() async {
    final String? p = await MediaPickService.pickSingleImageOrGifPath();
    if (p == null) {
      return;
    }
    gifPath.value = p;
    await _decode();
  }

  Future<void> _decode() async {
    final String? p = gifPath.value;
    if (p == null) {
      return;
    }
    busy.value = true;
    frames.clear();
    thumbs.clear();
    selected.clear();
    try {
      final Uint8List b = await File(p).readAsBytes();
      final List<img.Image> list = GifCodecService.decodeGifAllFrames(b);
      frames.assignAll(list);
      for (final img.Image f in list) {
        final img.Image s = img.copyResize(f, width: 120);
        thumbs.add(Uint8List.fromList(img.encodePng(s)));
      }
      for (int i = 0; i < frames.length; i++) {
        selected.add(i);
      }
      selected.refresh();
    } finally {
      busy.value = false;
    }
  }

  void toggle(int i) {
    if (selected.contains(i)) {
      selected.remove(i);
    } else {
      selected.add(i);
    }
    selected.refresh();
  }

  void selectAllFrames() {
    selected.clear();
    for (int i = 0; i < frames.length; i++) {
      selected.add(i);
    }
    selected.refresh();
  }

  void clearFrameSelection() {
    selected.clear();
    selected.refresh();
  }

  Future<void> saveDraft() async {
    final String? p = gifPath.value;
    if (p == null) {
      Get.snackbar(Lang.appName, Lang.errNoFile);
      return;
    }
    final String json = jsonEncode(<String, Object?>{'path': p});
    await DbGifMake3Helper.insertDraft(
      featureType: 'split',
      title: Lang.featureGifSplit,
      payloadJson: json,
    );
    Get.snackbar(Lang.appName, Lang.draftSaved);
    refreshWorksAndStats();
  }

  Future<void> exportSelectedPng() async {
    if (frames.isEmpty || selected.isEmpty) {
      Get.snackbar(Lang.appName, Lang.splitSelectHint);
      return;
    }
    busy.value = true;
    try {
      final List<int> idx = selected.toList()..sort();
      for (final int i in idx) {
        final Uint8List png =
            Uint8List.fromList(img.encodePng(frames[i]));
        await ExportFileService.savePngExport(png);
      }
      refreshWorksAndStats();
      Get.snackbar(Lang.appName, Lang.exportSuccessTitle);
    } catch (_) {
      Get.snackbar(Lang.appName, Lang.errGeneric);
    } finally {
      busy.value = false;
    }
  }
}
