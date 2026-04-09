import 'package:get/get.dart';

import 'gif_reverse_logic.dart';

class GifReverseBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut(GifReverseLogic.new);
  }
}
