import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';

import '../../lang/lang.dart';
import '../../theme/app_theme.dart';
import 'gif_beautify_logic.dart';

const List<Color> _kBeautifyHeroGradient = <Color>[
  Color(0xFF0F766E),
  Color(0xFF0D9488),
  Color(0xFF2DD4BF),
];

const List<Color> _kBeautifyTileMerge = <Color>[
  Color(0xFF0F766E),
  Color(0xFF2DD4BF),
];

const List<Color> _kBeautifyTileReverse = <Color>[
  Color(0xFF6366F1),
  Color(0xFFD946EF),
];

const List<Color> _kBeautifyTileCompress = <Color>[
  Color(0xFF115E59),
  Color(0xFF14B8A6),
];

class GifBeautifyView extends GetView<GifBeautifyLogic> {
  const GifBeautifyView({super.key});

  @override
  Widget build(BuildContext context) {
    final ColorScheme cs = Theme.of(context).colorScheme;

    return Scaffold(
      backgroundColor: cs.surface,
      appBar: AppBar(
        title: Text(
          Lang.featureGifBeautify,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: TextStyle(
            fontSize: ScreenUtil().setSp(18),
            fontWeight: FontWeight.w700,
          ),
        ),
      ),
      body: CustomScrollView(
        physics: const BouncingScrollPhysics(
          parent: AlwaysScrollableScrollPhysics(),
        ),
        slivers: <Widget>[
          SliverToBoxAdapter(
            child: Padding(
              padding: EdgeInsets.fromLTRB(
                ScreenUtil().setWidth(16),
                ScreenUtil().setHeight(8),
                ScreenUtil().setWidth(16),
                ScreenUtil().setHeight(12),
              ),
              child: _HeroIntroCard(),
            ),
          ),
          SliverToBoxAdapter(
            child: Padding(
              padding: EdgeInsets.symmetric(
                horizontal: ScreenUtil().setWidth(20),
              ),
              child: Text(
                Lang.beautifySectionRoutes,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontSize: ScreenUtil().setSp(16),
                  fontWeight: FontWeight.w800,
                  color: cs.onSurface,
                ),
              ),
            ),
          ),
          SliverToBoxAdapter(
            child: SizedBox(height: ScreenUtil().setHeight(12)),
          ),
          SliverPadding(
            padding: EdgeInsets.fromLTRB(
              ScreenUtil().setWidth(20),
              0,
              ScreenUtil().setWidth(20),
              ScreenUtil().setHeight(28),
            ),
            sliver: SliverList(
              delegate: SliverChildListDelegate(
                <Widget>[
                  _BeautifyRouteTile(
                    icon: Icons.join_inner_rounded,
                    title: Lang.featureGifMerge,
                    subtitle: Lang.mergePageSubtitle,
                    gradient: _kBeautifyTileMerge,
                    onTap: () => Get.toNamed<void>('/feature/gif_merge'),
                  ),
                  SizedBox(height: ScreenUtil().setHeight(12)),
                  _BeautifyRouteTile(
                    icon: Icons.swap_horiz_rounded,
                    title: Lang.featureGifReverse,
                    subtitle: Lang.reversePageSubtitle,
                    gradient: _kBeautifyTileReverse,
                    onTap: () => Get.toNamed<void>('/feature/gif_reverse'),
                  ),
                  SizedBox(height: ScreenUtil().setHeight(12)),
                  _BeautifyRouteTile(
                    icon: Icons.folder_zip_outlined,
                    title: Lang.featureGifCompress,
                    subtitle: Lang.beautifyRouteCompressDesc,
                    gradient: _kBeautifyTileCompress,
                    onTap: () => Get.toNamed<void>('/feature/gif_compress'),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _HeroIntroCard extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: EdgeInsets.all(ScreenUtil().setWidth(18)),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: _kBeautifyHeroGradient,
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(ScreenUtil().radius(22)),
        boxShadow: <BoxShadow>[
          BoxShadow(
            color: AppTheme.primaryTeal.withValues(alpha: 0.35),
            blurRadius: 20,
            offset: Offset(0, ScreenUtil().setHeight(8)),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Container(
                padding: EdgeInsets.all(ScreenUtil().setWidth(10)),
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.22),
                  borderRadius:
                      BorderRadius.circular(ScreenUtil().radius(14)),
                ),
                child: Icon(
                  Icons.auto_awesome_rounded,
                  color: Colors.white,
                  size: ScreenUtil().setSp(26),
                ),
              ),
              SizedBox(width: ScreenUtil().setWidth(12)),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Text(
                      Lang.beautifyPageSubtitle,
                      maxLines: 4,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: ScreenUtil().setSp(14),
                        height: 1.45,
                        color: Colors.white.withValues(alpha: 0.95),
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    SizedBox(height: ScreenUtil().setHeight(10)),
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: <Widget>[
                        Icon(
                          Icons.info_outline_rounded,
                          size: ScreenUtil().setSp(14),
                          color: Colors.white.withValues(alpha: 0.88),
                        ),
                        SizedBox(width: ScreenUtil().setWidth(6)),
                        Expanded(
                          child: Text(
                            Lang.beautifyCardHint,
                            maxLines: 3,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              fontSize: ScreenUtil().setSp(12),
                              height: 1.35,
                              color: Colors.white.withValues(alpha: 0.84),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _BeautifyRouteTile extends StatelessWidget {
  const _BeautifyRouteTile({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.gradient,
    required this.onTap,
  });

  final IconData icon;
  final String title;
  final String subtitle;
  final List<Color> gradient;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final ColorScheme cs = Theme.of(context).colorScheme;

    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(ScreenUtil().radius(18)),
        child: Ink(
          decoration: BoxDecoration(
            color: cs.surfaceContainerHighest.withValues(alpha: 0.4),
            borderRadius: BorderRadius.circular(ScreenUtil().radius(18)),
            border: Border.all(
              color: cs.outlineVariant.withValues(alpha: 0.5),
            ),
            boxShadow: <BoxShadow>[
              BoxShadow(
                color: cs.shadow.withValues(alpha: 0.06),
                blurRadius: 12,
                offset: Offset(0, ScreenUtil().setHeight(4)),
              ),
            ],
          ),
          child: Padding(
            padding: EdgeInsets.symmetric(
              horizontal: ScreenUtil().setWidth(14),
              vertical: ScreenUtil().setHeight(14),
            ),
            child: Row(
              children: <Widget>[
                Container(
                  width: ScreenUtil().setWidth(48),
                  height: ScreenUtil().setWidth(48),
                  decoration: BoxDecoration(
                    borderRadius:
                        BorderRadius.circular(ScreenUtil().radius(14)),
                    gradient: LinearGradient(
                      colors: gradient,
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    ),
                  ),
                  child: Icon(
                    icon,
                    color: Colors.white,
                    size: ScreenUtil().setSp(24),
                  ),
                ),
                SizedBox(width: ScreenUtil().setWidth(14)),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      Text(
                        title,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: ScreenUtil().setSp(16),
                          fontWeight: FontWeight.w800,
                          color: cs.onSurface,
                        ),
                      ),
                      SizedBox(height: ScreenUtil().setHeight(4)),
                      Text(
                        subtitle,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: ScreenUtil().setSp(13),
                          height: 1.35,
                          color: cs.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ),
                ),
                Icon(
                  Icons.chevron_right_rounded,
                  color: cs.primary,
                  size: ScreenUtil().setSp(26),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
