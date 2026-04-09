import 'package:get/get.dart';

import 'take_more_logic.dart';

class TakeMoreBinding extends Bindings {
  @override
  void dependencies() {
    Get.put(
      TakeMoreLogic(),
      permanent: true,
    );
  }
}
