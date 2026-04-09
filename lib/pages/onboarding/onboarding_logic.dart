import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../services/app_prefs.dart';

class OnboardingLogic extends GetxController {
  final PageController pageController = PageController();
  final RxInt currentPage = 0.obs;

  static const int pageCount = 3;

  void onPageChanged(int index) {
    currentPage.value = index;
  }

  Future<void> skipOrFinish() async {
    await AppPrefs.setOnboardingDone();
    Get.offAllNamed<void>('/main');
  }

  void next() {
    if (currentPage.value >= pageCount - 1) {
      skipOrFinish();
      return;
    }
    pageController.nextPage(
      duration: const Duration(milliseconds: 320),
      curve: Curves.easeOutCubic,
    );
  }

  @override
  void onClose() {
    pageController.dispose();
    super.onClose();
  }
}
