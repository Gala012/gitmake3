import 'package:get/get.dart';

import 'gif_beautify_logic.dart';

class GifBeautifyBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut(GifBeautifyLogic.new);
  }
}
