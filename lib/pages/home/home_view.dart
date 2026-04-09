import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';

import '../../lang/lang.dart';
import '../../theme/app_theme.dart';
import 'home_logic.dart';

class HomeView extends GetView<HomeLogic> {
  const HomeView({super.key});

  @override
  Widget build(BuildContext context) {
    final ColorScheme cs = Theme.of(context).colorScheme;

    final List<Color> headerGradient =
        Theme.of(context).brightness == Brightness.dark
        ? const <Color>[Color(0xFF0C1C1A), Color(0xFF134E4A), Color(0xFF0F766E)]
        : const <Color>[Color(0xFF0F766E), Color(0xFF0D9488), Color(0xFF2DD4BF)];

    return ColoredBox(
      color: cs.surface,
      child: CustomScrollView(
        physics: const BouncingScrollPhysics(
          parent: AlwaysScrollableScrollPhysics(),
        ),
        slivers: <Widget>[
          SliverToBoxAdapter(
            child: Stack(
              clipBehavior: Clip.none,
              children: <Widget>[
                Container(
                  width: double.infinity,
                  padding: EdgeInsets.fromLTRB(
                    ScreenUtil().setWidth(22),
                    ScreenUtil().setHeight(12) +
                        MediaQuery.paddingOf(context).top,
                    ScreenUtil().setWidth(22),
                    ScreenUtil().setHeight(88),
                  ),
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      colors: headerGradient,
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    ),
                    borderRadius: BorderRadius.vertical(
                      bottom: Radius.circular(ScreenUtil().radius(28)),
                    ),
                    boxShadow: <BoxShadow>[
                      BoxShadow(
                        color: headerGradient.last.withValues(alpha: 0.35),
                        blurRadius: 24,
                        offset: Offset(0, ScreenUtil().setHeight(10)),
                      ),
                    ],
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      Row(
                        children: <Widget>[
                          Container(
                            padding: EdgeInsets.symmetric(
                              horizontal: ScreenUtil().setWidth(10),
                              vertical: ScreenUtil().setHeight(5),
                            ),
                            decoration: BoxDecoration(
                              color: Colors.white.withValues(alpha: 0.18),
                              borderRadius: BorderRadius.circular(
                                ScreenUtil().radius(20),
                              ),
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: <Widget>[
                                Icon(
                                  Icons.auto_awesome_rounded,
                                  size: ScreenUtil().setSp(16),
                                  color: Colors.white.withValues(alpha: 0.95),
                                ),
                                SizedBox(width: ScreenUtil().setWidth(6)),
                                Text(
                                  Lang.appName,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: TextStyle(
                                    fontSize: ScreenUtil().setSp(13),
                                    fontWeight: FontWeight.w700,
                                    color: Colors.white.withValues(alpha: 0.95),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                      SizedBox(height: ScreenUtil().setHeight(20)),
                      Text(
                        Lang.homeGreeting,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: ScreenUtil().setSp(26),
                          fontWeight: FontWeight.w800,
                          height: 1.15,
                          color: Colors.white,
                        ),
                      ),
                      SizedBox(height: ScreenUtil().setHeight(10)),
                      Text(
                        Lang.homeSubtitle,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: ScreenUtil().setSp(14),
                          height: 1.4,
                          color: Colors.white.withValues(alpha: 0.85),
                        ),
                      ),
                    ],
                  ),
                ),
                Positioned(
                  left: ScreenUtil().setWidth(20),
                  right: ScreenUtil().setWidth(20),
                  top: null,
                  bottom: -ScreenUtil().setHeight(56),
                  child: _HeroMainCard(
                    item: controller.heroFeature,
                    onTap: () => controller.openFeature(controller.heroFeature),
                  ),
                ),
              ],
            ),
          ),
          SliverToBoxAdapter(
            child: SizedBox(height: ScreenUtil().setHeight(64)),
          ),
          SliverToBoxAdapter(
            child: Padding(
              padding: EdgeInsets.symmetric(horizontal: ScreenUtil().setWidth(20)),
              child: Text(
                Lang.homeSectionSpotlight,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontSize: ScreenUtil().setSp(16),
                  fontWeight: FontWeight.w700,
                  color: cs.onSurface,
                ),
              ),
            ),
          ),
          SliverToBoxAdapter(
            child: SizedBox(height: ScreenUtil().setHeight(12)),
          ),
          SliverToBoxAdapter(
            child: Padding(
              padding: EdgeInsets.symmetric(horizontal: ScreenUtil().setWidth(20)),
              child: Row(
                children: <Widget>[
                  for (int i = 0; i < controller.spotlightFeatures.length; i++) ...<Widget>[
                    if (i > 0) SizedBox(width: ScreenUtil().setWidth(12)),
                    Expanded(
                      child: _SpotlightTile(
                        item: controller.spotlightFeatures[i],
                        onTap: () => controller.openFeature(
                          controller.spotlightFeatures[i],
                        ),
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ),
          SliverToBoxAdapter(
            child: SizedBox(height: ScreenUtil().setHeight(28)),
          ),
          SliverToBoxAdapter(
            child: Padding(
              padding: EdgeInsets.symmetric(horizontal: ScreenUtil().setWidth(20)),
              child: Text(
                Lang.homeSectionMore,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontSize: ScreenUtil().setSp(16),
                  fontWeight: FontWeight.w700,
                  color: cs.onSurface,
                ),
              ),
            ),
          ),
          SliverToBoxAdapter(
            child: SizedBox(height: ScreenUtil().setHeight(12)),
          ),
          SliverPadding(
            padding: EdgeInsets.symmetric(horizontal: ScreenUtil().setWidth(20)),
            sliver: SliverGrid(
              gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 2,
                mainAxisSpacing: ScreenUtil().setHeight(12),
                crossAxisSpacing: ScreenUtil().setWidth(12),
                childAspectRatio: 1.38,
              ),
              delegate: SliverChildBuilderDelegate(
                (BuildContext context, int index) {
                  final HomeFeatureItem item = controller.moreFeatures[index];
                  return _CompactToolTile(
                    item: item,
                    onTap: () => controller.openFeature(item),
                  );
                },
                childCount: controller.moreFeatures.length,
              ),
            ),
          ),
          SliverToBoxAdapter(
            child: SizedBox(height: ScreenUtil().setHeight(100)),
          ),
        ],
      ),
    );
  }
}

class _HeroMainCard extends StatelessWidget {
  const _HeroMainCard({
    required this.item,
    required this.onTap,
  });

  final HomeFeatureItem item;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final ColorScheme cs = Theme.of(context).colorScheme;

    return Material(
      color: Colors.transparent,
      elevation: 0,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(ScreenUtil().radius(22)),
        child: Ink(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(ScreenUtil().radius(22)),
            color: cs.surface,
            border: Border.all(
              color: cs.outlineVariant.withValues(alpha: 0.45),
            ),
            boxShadow: <BoxShadow>[
              BoxShadow(
                color: cs.shadow.withValues(alpha: 0.12),
                blurRadius: 24,
                offset: Offset(0, ScreenUtil().setHeight(8)),
              ),
            ],
          ),
          child: Padding(
            padding: EdgeInsets.all(ScreenUtil().setWidth(18)),
            child: Row(
              children: <Widget>[
                Container(
                  width: ScreenUtil().setWidth(56),
                  height: ScreenUtil().setWidth(56),
                  decoration: BoxDecoration(
                    borderRadius:
                        BorderRadius.circular(ScreenUtil().radius(16)),
                    gradient: LinearGradient(
                      colors: item.gradient,
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    ),
                  ),
                  child: Icon(
                    item.icon,
                    color: Colors.white,
                    size: ScreenUtil().setSp(28),
                  ),
                ),
                SizedBox(width: ScreenUtil().setWidth(14)),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      Row(
                        children: <Widget>[
                          Container(
                            padding: EdgeInsets.symmetric(
                              horizontal: ScreenUtil().setWidth(8),
                              vertical: ScreenUtil().setHeight(3),
                            ),
                            decoration: BoxDecoration(
                              color: AppTheme.primaryTeal.withValues(alpha: 0.12),
                              borderRadius: BorderRadius.circular(
                                ScreenUtil().radius(8),
                              ),
                            ),
                            child: Text(
                              Lang.homeHeroBadge,
                              style: TextStyle(
                                fontSize: ScreenUtil().setSp(11),
                                fontWeight: FontWeight.w700,
                                color: AppTheme.primaryTeal,
                              ),
                            ),
                          ),
                        ],
                      ),
                      SizedBox(height: ScreenUtil().setHeight(8)),
                      Text(
                        item.title(),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: ScreenUtil().setSp(18),
                          fontWeight: FontWeight.w800,
                          color: cs.onSurface,
                        ),
                      ),
                      SizedBox(height: ScreenUtil().setHeight(6)),
                      Text(
                        Lang.homeHeroHint,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: ScreenUtil().setSp(13),
                          height: 1.35,
                          color: cs.onSurfaceVariant,
                        ),
                      ),
                      SizedBox(height: ScreenUtil().setHeight(8)),
                      Text(
                        Lang.homeHeroCta,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: ScreenUtil().setSp(13),
                          fontWeight: FontWeight.w700,
                          color: cs.primary,
                        ),
                      ),
                    ],
                  ),
                ),
                Icon(
                  Icons.arrow_forward_ios_rounded,
                  size: ScreenUtil().setSp(16),
                  color: cs.primary,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _SpotlightTile extends StatelessWidget {
  const _SpotlightTile({
    required this.item,
    required this.onTap,
  });

  final HomeFeatureItem item;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final ColorScheme cs = Theme.of(context).colorScheme;
    final bool isDark = Theme.of(context).brightness == Brightness.dark;

    final double tileH = ScreenUtil().setHeight(128).clamp(126, 196);

    return SizedBox(
      height: tileH,
      child: Material(
        color: Colors.transparent,
        borderRadius: BorderRadius.circular(ScreenUtil().radius(18)),
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(ScreenUtil().radius(18)),
          child: Ink(
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(ScreenUtil().radius(18)),
              gradient: LinearGradient(
                colors: <Color>[
                  item.gradient.first.withValues(alpha: isDark ? 0.22 : 0.14),
                  item.gradient.last.withValues(alpha: isDark ? 0.12 : 0.08),
                ],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              border: Border.all(
                color: item.gradient.first.withValues(alpha: 0.35),
              ),
            ),
            child: Padding(
              padding: EdgeInsets.fromLTRB(
                ScreenUtil().setWidth(14),
                ScreenUtil().setHeight(14),
                ScreenUtil().setWidth(14),
                ScreenUtil().setHeight(14),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Icon(
                    item.icon,
                    color: item.gradient.first,
                    size: ScreenUtil().setSp(26),
                  ),
                  Expanded(
                    child: Align(
                      alignment: Alignment.bottomLeft,
                      child: Text(
                        item.title(),
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: ScreenUtil().setSp(15),
                          fontWeight: FontWeight.w700,
                          height: 1.25,
                          color: cs.onSurface,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _CompactToolTile extends StatelessWidget {
  const _CompactToolTile({
    required this.item,
    required this.onTap,
  });

  final HomeFeatureItem item;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final ColorScheme cs = Theme.of(context).colorScheme;

    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(ScreenUtil().radius(16)),
        child: Ink(
          decoration: BoxDecoration(
            color: cs.surfaceContainerHighest.withValues(alpha: 0.45),
            borderRadius: BorderRadius.circular(ScreenUtil().radius(16)),
            border: Border.all(
              color: cs.outlineVariant.withValues(alpha: 0.4),
            ),
          ),
          child: Padding(
            padding: EdgeInsets.symmetric(
              horizontal: ScreenUtil().setWidth(12),
              vertical: ScreenUtil().setHeight(12),
            ),
            child: Row(
              children: <Widget>[
                Container(
                  width: ScreenUtil().setWidth(40),
                  height: ScreenUtil().setWidth(40),
                  decoration: BoxDecoration(
                    borderRadius:
                        BorderRadius.circular(ScreenUtil().radius(12)),
                    gradient: LinearGradient(
                      colors: item.gradient,
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    ),
                  ),
                  child: Icon(
                    item.icon,
                    color: Colors.white,
                    size: ScreenUtil().setSp(22),
                  ),
                ),
                SizedBox(width: ScreenUtil().setWidth(10)),
                Expanded(
                  child: Text(
                    item.title(),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: ScreenUtil().setSp(14),
                      fontWeight: FontWeight.w600,
                      height: 1.2,
                      color: cs.onSurface,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
