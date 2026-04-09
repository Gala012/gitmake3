import 'package:get/get.dart';

import '../../db_gif_make3/db_gif_make3_helper.dart';
import '../main_shell/main_shell_logic.dart';
import '../works/works_logic.dart';

class ProfileLogic extends GetxController {
  final RxInt exportsWeek = 0.obs;
  final RxInt exportsTotal = 0.obs;
  final RxInt draftsTotal = 0.obs;
  final RxInt exportsStorageBytes = 0.obs;

  @override
  void onInit() {
    super.onInit();
    reload();
  }

  Future<void> reload() async {
    final Map<String, Object?> m = await DbGifMake3Helper.exportStats();
    exportsWeek.value = (m['weekCount'] as int?) ?? 0;
    exportsTotal.value = (m['totalCount'] as int?) ?? 0;
    exportsStorageBytes.value = (m['totalSizeBytes'] as int?) ?? 0;
    draftsTotal.value = await DbGifMake3Helper.draftsCount();
  }

  void goWorksExports() {
    if (Get.isRegistered<WorksLogic>()) {
      Get.find<WorksLogic>().openExportsTab();
    }
    if (Get.isRegistered<MainShellLogic>()) {
      Get.find<MainShellLogic>().setIndex(1);
    }
  }

  void goWorksDrafts() {
    if (Get.isRegistered<WorksLogic>()) {
      Get.find<WorksLogic>().openDraftsTab();
    }
    if (Get.isRegistered<MainShellLogic>()) {
      Get.find<MainShellLogic>().setIndex(1);
    }
  }
}
