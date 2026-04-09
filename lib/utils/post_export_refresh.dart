import 'package:get/get.dart';

import '../pages/profile_stats/profile_stats_logic.dart';
import '../pages/works/works_logic.dart';

void refreshWorksAndStats() {
  if (Get.isRegistered<WorksLogic>()) {
    Get.find<WorksLogic>().reload();
  }
  if (Get.isRegistered<ProfileStatsLogic>()) {
    Get.find<ProfileStatsLogic>().reload();
  }
}
