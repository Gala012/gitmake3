import 'package:get/get.dart';

import 'gif_compress_logic.dart';

class GifCompressBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut(GifCompressLogic.new);
  }
}
