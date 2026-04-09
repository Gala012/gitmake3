import 'package:get/get.dart';

import '../works/works_logic.dart';

class MainShellLogic extends GetxController {
  final RxInt currentIndex = 0.obs;

  void setIndex(int value) {
    if (value == currentIndex.value) return;
    if (value < 0 || value > 2) return;
    currentIndex.value = value;
    if (value == 1 && Get.isRegistered<WorksLogic>()) {
      Get.find<WorksLogic>().reload();
    }
  }
}
