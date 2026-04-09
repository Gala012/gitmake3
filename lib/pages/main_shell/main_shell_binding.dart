import 'package:get/get.dart';

import '../home/home_logic.dart';
import '../profile/profile_logic.dart';
import '../profile_stats/profile_stats_logic.dart';
import '../works/works_logic.dart';
import 'main_shell_logic.dart';

class MainShellBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut(MainShellLogic.new);
    Get.lazyPut(HomeLogic.new);
    Get.lazyPut(WorksLogic.new);
    Get.lazyPut(ProfileLogic.new);
    Get.lazyPut(ProfileStatsLogic.new);
  }
}
