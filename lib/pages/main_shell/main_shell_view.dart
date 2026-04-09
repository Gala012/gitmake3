import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';

import '../../lang/lang.dart';
import '../home/home_view.dart';
import '../profile/profile_view.dart';
import '../works/works_view.dart';
import 'main_shell_logic.dart';

class MainShellView extends GetView<MainShellLogic> {
  const MainShellView({super.key});

  @override
  Widget build(BuildContext context) {
    final ColorScheme cs = Theme.of(context).colorScheme;

    return Obx(
      () => Scaffold(
        body: IndexedStack(
          index: controller.currentIndex.value,
          children: const <Widget>[
            HomeView(),
            WorksView(),
            ProfileView(),
          ],
        ),
        bottomNavigationBar: NavigationBar(
          height: ScreenUtil().setHeight(64),
          selectedIndex: controller.currentIndex.value,
          onDestinationSelected: controller.setIndex,
          destinations: <NavigationDestination>[
            NavigationDestination(
              icon: Icon(Icons.home_outlined, size: ScreenUtil().setSp(24)),
              selectedIcon:
                  Icon(Icons.home_rounded, size: ScreenUtil().setSp(24)),
              label: Lang.tabHome,
            ),
            NavigationDestination(
              icon: Icon(Icons.grid_view_outlined, size: ScreenUtil().setSp(24)),
              selectedIcon:
                  Icon(Icons.grid_view_rounded, size: ScreenUtil().setSp(24)),
              label: Lang.tabWorks,
            ),
            NavigationDestination(
              icon: Icon(Icons.person_outline_rounded, size: ScreenUtil().setSp(24)),
              selectedIcon:
                  Icon(Icons.person_rounded, size: ScreenUtil().setSp(24)),
              label: Lang.tabProfile,
            ),
          ],
          labelBehavior: NavigationDestinationLabelBehavior.alwaysShow,
          indicatorColor: cs.primaryContainer,
        ),
      ),
    );
  }
}
