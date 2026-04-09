import 'dart:io';

import 'package:get/get.dart';

import '../../db_gif_make3/db_gif_make3_entity.dart';
import '../../db_gif_make3/db_gif_make3_helper.dart';
import '../../services/export_file_service.dart';
import '../profile_stats/profile_stats_logic.dart';

class WorksLogic extends GetxController {
  final RxInt segmentIndex = 0.obs;
  final RxList<ExportRecord> exports = <ExportRecord>[].obs;
  final RxList<DraftRecord> drafts = <DraftRecord>[].obs;

  @override
  void onInit() {
    super.onInit();
    reload();
  }

  Future<void> reload() async {
    exports.assignAll(await DbGifMake3Helper.listExportsDesc());
    drafts.assignAll(await DbGifMake3Helper.listDraftsDesc());
  }

  void setSegment(int i) {
    if (i == segmentIndex.value) return;
    segmentIndex.value = i;
  }

  void openExportsTab() {
    segmentIndex.value = 0;
  }

  void openDraftsTab() {
    segmentIndex.value = 1;
  }

  Future<void> deleteExport(ExportRecord r) async {
    await ExportFileService.deleteFileIfExists(r.filePath);
    await DbGifMake3Helper.deleteExportById(r.id);
    await reload();
    _bumpStats();
  }

  Future<void> deleteDraft(DraftRecord r) async {
    if (r.thumbPath != null) {
      final File f = File(r.thumbPath!);
      if (await f.exists()) await f.delete();
    }
    await DbGifMake3Helper.deleteDraftById(r.id);
    await reload();
  }

  void openDraft(DraftRecord d) {
    final String? route = _routeForType(d.featureType);
    if (route == null) return;
    Get.toNamed<void>(route, arguments: <String, Object?>{'draft': d});
  }

  void _bumpStats() {
    if (Get.isRegistered<ProfileStatsLogic>()) {
      Get.find<ProfileStatsLogic>().reload();
    }
  }

  static String? _routeForType(String t) {
    switch (t) {
      case 'video':
        return '/feature/video_to_gif';
      case 'images':
        return '/feature/images_to_gif';
      case 'reverse':
        return '/feature/gif_reverse';
      case 'caption':
        return '/feature/gif_reverse';
      case 'split':
        return '/feature/gif_split';
      case 'compress':
        return '/feature/gif_compress';
      case 'merge':
        return '/feature/gif_merge';
      default:
        return null;
    }
  }
}
