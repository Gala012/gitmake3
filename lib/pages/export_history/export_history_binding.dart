import 'package:get/get.dart';

import 'export_history_logic.dart';

class ExportHistoryBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut(ExportHistoryLogic.new);
  }
}
