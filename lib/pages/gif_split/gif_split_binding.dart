import 'package:get/get.dart';

import 'gif_split_logic.dart';

class GifSplitBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut(GifSplitLogic.new);
  }
}
