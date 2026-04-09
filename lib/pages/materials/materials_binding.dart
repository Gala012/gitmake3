import 'package:get/get.dart';

import 'materials_logic.dart';

class MaterialsBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut(MaterialsLogic.new);
  }
}
