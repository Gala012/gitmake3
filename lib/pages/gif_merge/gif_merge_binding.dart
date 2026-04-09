import 'package:get/get.dart';

import 'gif_merge_logic.dart';

class GifMergeBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut(GifMergeLogic.new);
  }
}
