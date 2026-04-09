import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';

import '../../lang/lang.dart';
import '../../theme/app_theme.dart';
import 'onboarding_logic.dart';

class OnboardingView extends GetView<OnboardingLogic> {
  const OnboardingView({super.key});

  @override
  Widget build(BuildContext context) {
    final ColorScheme cs = Theme.of(context).colorScheme;

    return Scaffold(
      body: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            Align(
              alignment: Alignment.centerRight,
              child: TextButton(
                onPressed: controller.skipOrFinish,
                child: Text(
                  Lang.onboardingSkip,
                  style: TextStyle(
                    fontSize: ScreenUtil().setSp(15),
                    color: cs.primary,
                  ),
                ),
              ),
            ),
            Expanded(
              child: PageView(
                controller: controller.pageController,
                onPageChanged: controller.onPageChanged,
                children: <Widget>[
                  _OnboardingSlide(
                    icon: Icons.movie_creation_rounded,
                    title: Lang.onboardingSlide1Title,
                    description: Lang.onboardingSlide1Desc,
                    colors: <Color>[
                      AppTheme.primaryTeal,
                      AppTheme.accentMint,
                    ],
                  ),
                  _OnboardingSlide(
                    icon: Icons.auto_fix_high_rounded,
                    title: Lang.onboardingSlide2Title,
                    description: Lang.onboardingSlide2Desc,
                    colors: <Color>[
                      cs.tertiary,
                      cs.primary,
                    ],
                  ),
                  _OnboardingSlide(
                    icon: Icons.folder_special_rounded,
                    title: Lang.onboardingSlide3Title,
                    description: Lang.onboardingSlide3Desc,
                    colors: <Color>[
                      cs.secondary,
                      AppTheme.primaryTeal,
                    ],
                  ),
                ],
              ),
            ),
            Obx(
              () => _PageDots(
                count: OnboardingLogic.pageCount,
                index: controller.currentPage.value,
                color: cs.primary,
              ),
            ),
            Padding(
              padding: EdgeInsets.fromLTRB(
                ScreenUtil().setWidth(24),
                ScreenUtil().setHeight(8),
                ScreenUtil().setWidth(24),
                ScreenUtil().setHeight(24),
              ),
              child: Obx(
                () {
                  final bool isLast =
                      controller.currentPage.value >= OnboardingLogic.pageCount - 1;
                  return FilledButton(
                    onPressed: controller.next,
                    style: FilledButton.styleFrom(
                      minimumSize: Size(
                        double.infinity,
                        ScreenUtil().setHeight(52),
                      ),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(
                          ScreenUtil().radius(14),
                        ),
                      ),
                    ),
                    child: Text(
                      isLast ? Lang.onboardingStart : Lang.onboardingNext,
                      style: TextStyle(fontSize: ScreenUtil().setSp(16)),
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _OnboardingSlide extends StatelessWidget {
  const _OnboardingSlide({
    required this.icon,
    required this.title,
    required this.description,
    required this.colors,
  });

  final IconData icon;
  final String title;
  final String description;
  final List<Color> colors;

  @override
  Widget build(BuildContext context) {
    final ColorScheme cs = Theme.of(context).colorScheme;

    return Padding(
      padding: EdgeInsets.symmetric(horizontal: ScreenUtil().setWidth(28)),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: <Widget>[
          Container(
            width: ScreenUtil().setWidth(120),
            height: ScreenUtil().setWidth(120),
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              gradient: LinearGradient(
                colors: colors,
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              boxShadow: <BoxShadow>[
                BoxShadow(
                  color: colors.first.withValues(alpha: 0.35),
                  blurRadius: 24,
                  offset: const Offset(0, 12),
                ),
              ],
            ),
            child: Icon(
              icon,
              size: ScreenUtil().setSp(56),
              color: Colors.white,
            ),
          ),
          SizedBox(height: ScreenUtil().setHeight(36)),
          Text(
            title,
            textAlign: TextAlign.center,
            maxLines: 3,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              fontSize: ScreenUtil().setSp(22),
              fontWeight: FontWeight.w700,
              height: 1.2,
              color: cs.onSurface,
            ),
          ),
          SizedBox(height: ScreenUtil().setHeight(14)),
          Text(
            description,
            textAlign: TextAlign.center,
            maxLines: 4,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              fontSize: ScreenUtil().setSp(15),
              height: 1.45,
              color: cs.onSurfaceVariant,
            ),
          ),
        ],
      ),
    );
  }
}

class _PageDots extends StatelessWidget {
  const _PageDots({
    required this.count,
    required this.index,
    required this.color,
  });

  final int count;
  final int index;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: List<Widget>.generate(count, (int i) {
        final bool active = i == index;
        return AnimatedContainer(
          duration: const Duration(milliseconds: 220),
          margin: EdgeInsets.symmetric(horizontal: ScreenUtil().setWidth(4)),
          width: active ? ScreenUtil().setWidth(22) : ScreenUtil().setWidth(7),
          height: ScreenUtil().setWidth(7),
          decoration: BoxDecoration(
            color: active ? color : color.withValues(alpha: 0.28),
            borderRadius: BorderRadius.circular(ScreenUtil().radius(99)),
          ),
        );
      }),
    );
  }
}
