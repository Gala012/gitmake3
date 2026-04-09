import 'package:get/get.dart';

import 'images_to_gif_logic.dart';

class ImagesToGifBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut(ImagesToGifLogic.new);
  }
}
