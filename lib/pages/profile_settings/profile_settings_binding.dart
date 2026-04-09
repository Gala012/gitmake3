import 'package:get/get.dart';

import 'profile_settings_logic.dart';

class ProfileSettingsBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut(ProfileSettingsLogic.new);
  }
}
