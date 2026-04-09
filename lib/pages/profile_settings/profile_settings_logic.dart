import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../services/app_prefs.dart';

class ProfileSettingsLogic extends GetxController {
  final Rx<ThemeMode> themeMode = ThemeMode.system.obs;
  final RxInt maxFps = 15.obs;
  final RxInt draftRetentionDays = 30.obs;

  @override
  void onInit() {
    super.onInit();
    _load();
  }

  Future<void> _load() async {
    final ThemeMode m = await AppPrefs.getThemeMode();
    themeMode.value = m;
    maxFps.value = await AppPrefs.getMaxFps();
    draftRetentionDays.value = await AppPrefs.getDraftRetentionDays();
  }

  Future<void> persistMaxFps(int v) async {
    maxFps.value = v.clamp(5, 20);
    await AppPrefs.setMaxFps(maxFps.value);
  }

  Future<void> persistDraftDays(int v) async {
    draftRetentionDays.value = v.clamp(1, 90);
    await AppPrefs.setDraftRetentionDays(draftRetentionDays.value);
  }

  Future<void> applyTheme(ThemeMode m) async {
    themeMode.value = m;
    Get.changeThemeMode(m);
    await AppPrefs.setThemeMode(m);
  }
}
