import 'package:get/get.dart';

import 'profile_stats_logic.dart';

class ProfileStatsBinding extends Bindings {
  @override
  void dependencies() {
    if (!Get.isRegistered<ProfileStatsLogic>()) {
      Get.lazyPut(ProfileStatsLogic.new);
    } else {
      Get.find<ProfileStatsLogic>().reload();
    }
  }
}
