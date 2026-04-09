import 'package:get/get.dart';

import 'video_to_gif_logic.dart';

class VideoToGifBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut(VideoToGifLogic.new);
  }
}
