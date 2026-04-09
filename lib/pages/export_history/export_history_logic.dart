import 'package:get/get.dart';

import '../../db_gif_make3/db_gif_make3_entity.dart';
import '../../db_gif_make3/db_gif_make3_helper.dart';

class ExportHistoryLogic extends GetxController {
  final RxList<ExportRecord> items = <ExportRecord>[].obs;
  final RxBool loading = false.obs;

  @override
  void onInit() {
    super.onInit();
    reload();
  }

  Future<void> reload() async {
    loading.value = true;
    try {
      items.assignAll(await DbGifMake3Helper.listExportsDesc());
    } finally {
      loading.value = false;
    }
  }
}
