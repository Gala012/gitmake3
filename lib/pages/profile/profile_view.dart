import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';

import '../../lang/lang.dart';
import '../../theme/app_theme.dart';
import 'profile_logic.dart';

const List<Color> _kProfileHeroGradient = <Color>[
  Color(0xFF0F766E),
  Color(0xFF0D9488),
  Color(0xFF2DD4BF),
];

class ProfileView extends GetView<ProfileLogic> {
  const ProfileView({super.key});

  static String _formatStorage(int bytes) {
    if (bytes <= 0) {
      return '0${Lang.compressUnitB}';
    }
    if (bytes < 1024) {
      return '$bytes${Lang.compressUnitB}';
    }
    if (bytes < 1024 * 1024) {
      final double kb = bytes / 1024;
      return '${kb.toStringAsFixed(kb >= 100 ? 0 : 1)}${Lang.compressUnitKb}';
    }
    final double mb = bytes / (1024 * 1024);
    return '${mb.toStringAsFixed(mb >= 10 ? 1 : 2)}${Lang.compressUnitMb}';
  }

  @override
  Widget build(BuildContext context) {
    final ColorScheme cs = Theme.of(context).colorScheme;

    return Scaffold(
      backgroundColor: cs.surface,
      appBar: AppBar(
        title: Text(
          Lang.tabProfile,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: TextStyle(
            fontSize: ScreenUtil().setSp(20),
            fontWeight: FontWeight.w800,
          ),
        ),
      ),
      body: RefreshIndicator(
        color: cs.primary,
        onRefresh: controller.reload,
        child: CustomScrollView(
          physics: const AlwaysScrollableScrollPhysics(
            parent: BouncingScrollPhysics(),
          ),
          slivers: <Widget>[
            SliverToBoxAdapter(
              child: _ProfileHeroSummary(controller: controller),
            ),
            SliverToBoxAdapter(
              child: Padding(
                padding: EdgeInsets.fromLTRB(
                  ScreenUtil().setWidth(20),
                  ScreenUtil().setHeight(20),
                  ScreenUtil().setWidth(20),
                  ScreenUtil().setHeight(8),
                ),
                child: Text(
                  Lang.profileSectionShortcuts,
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
            SliverPadding(
              padding: EdgeInsets.symmetric(horizontal: ScreenUtil().setWidth(20)),
              sliver: SliverToBoxAdapter(
                child: _ShortcutGrid(controller: controller),
              ),
            ),
            SliverToBoxAdapter(
              child: Padding(
                padding: EdgeInsets.fromLTRB(
                  ScreenUtil().setWidth(20),
                  ScreenUtil().setHeight(22),
                  ScreenUtil().setWidth(20),
                  ScreenUtil().setHeight(8),
                ),
                child: Text(
                  Lang.profileSectionMore,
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
            SliverPadding(
              padding: EdgeInsets.fromLTRB(
                ScreenUtil().setWidth(20),
                0,
                ScreenUtil().setWidth(20),
                ScreenUtil().setHeight(32),
              ),
              sliver: SliverList(
                delegate: SliverChildListDelegate(
                  <Widget>[
                    _MoreTile(
                      icon: Icons.tune_rounded,
                      title: Lang.profileSettings,
                      subtitle: null,
                      onTap: () => Get.toNamed<void>('/profile/settings'),
                    ),
                    SizedBox(height: ScreenUtil().setHeight(10)),
                    _MoreTile(
                      icon: Icons.help_outline_rounded,
                      title: Lang.profileHelp,
                      subtitle: null,
                      onTap: () => Get.toNamed<void>('/profile/help'),
                    ),
                    SizedBox(height: ScreenUtil().setHeight(10)),
                    _MoreTile(
                      icon: Icons.info_outline_rounded,
                      title: Lang.profileAbout,
                      subtitle:
                          '${Lang.aboutVersionLabel} ${Lang.aboutVersionValue}',
                      onTap: () => Get.toNamed<void>('/profile/about'),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ProfileHeroSummary extends StatelessWidget {
  const _ProfileHeroSummary({required this.controller});

  final ProfileLogic controller;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      margin: EdgeInsets.fromLTRB(
        ScreenUtil().setWidth(16),
        ScreenUtil().setHeight(8),
        ScreenUtil().setWidth(16),
        ScreenUtil().setHeight(4),
      ),
      padding: EdgeInsets.fromLTRB(
        ScreenUtil().setWidth(18),
        ScreenUtil().setHeight(20),
        ScreenUtil().setWidth(18),
        ScreenUtil().setHeight(18),
      ),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: _kProfileHeroGradient,
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(ScreenUtil().radius(22)),
        boxShadow: <BoxShadow>[
          BoxShadow(
            color: AppTheme.primaryTeal.withValues(alpha: 0.32),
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
                width: ScreenUtil().setWidth(56),
                height: ScreenUtil().setWidth(56),
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: Colors.white.withValues(alpha: 0.22),
                  border: Border.all(
                    color: Colors.white.withValues(alpha: 0.35),
                  ),
                ),
                child: Icon(
                  Icons.auto_awesome_rounded,
                  color: Colors.white,
                  size: ScreenUtil().setSp(28),
                ),
              ),
              SizedBox(width: ScreenUtil().setWidth(14)),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Text(
                      Lang.appName,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: ScreenUtil().setSp(20),
                        fontWeight: FontWeight.w800,
                        color: Colors.white,
                      ),
                    ),
                    SizedBox(height: ScreenUtil().setHeight(6)),
                    Text(
                      Lang.profilePageLead,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: ScreenUtil().setSp(13),
                        height: 1.4,
                        color: Colors.white.withValues(alpha: 0.9),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          SizedBox(height: ScreenUtil().setHeight(18)),
          LayoutBuilder(
            builder: (BuildContext context, BoxConstraints c) {
              final double gap = ScreenUtil().setWidth(10);
              final double tileW = (c.maxWidth - gap) / 2;
              return Obx(
                () => Wrap(
                  spacing: gap,
                  runSpacing: ScreenUtil().setHeight(10),
                  children: <Widget>[
                    _HeroStatCell(
                      width: tileW,
                      label: Lang.profileStatWeek,
                      valueText: '${controller.exportsWeek.value}',
                      onTap: () => Get.toNamed<void>('/profile/stats'),
                    ),
                    _HeroStatCell(
                      width: tileW,
                      label: Lang.profileStatTotal,
                      valueText: '${controller.exportsTotal.value}',
                      onTap: () => Get.toNamed<void>('/profile/stats'),
                    ),
                    _HeroStatCell(
                      width: tileW,
                      label: Lang.profileStatDrafts,
                      valueText: '${controller.draftsTotal.value}',
                      onTap: controller.goWorksDrafts,
                    ),
                    _HeroStatCell(
                      width: tileW,
                      label: Lang.profileStatStorage,
                      valueText: ProfileView._formatStorage(
                        controller.exportsStorageBytes.value,
                      ),
                      onTap: () =>
                          Get.toNamed<void>('/profile/export_history'),
                    ),
                  ],
                ),
              );
            },
          ),
        ],
      ),
    );
  }
}

class _HeroStatCell extends StatelessWidget {
  const _HeroStatCell({
    required this.width,
    required this.label,
    required this.valueText,
    required this.onTap,
  });

  final double width;
  final String label;
  final String valueText;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(ScreenUtil().radius(14)),
        child: Ink(
          width: width,
          padding: EdgeInsets.symmetric(
            horizontal: ScreenUtil().setWidth(12),
            vertical: ScreenUtil().setHeight(12),
          ),
          decoration: BoxDecoration(
            color: Colors.white.withValues(alpha: 0.16),
            borderRadius: BorderRadius.circular(ScreenUtil().radius(14)),
            border: Border.all(
              color: Colors.white.withValues(alpha: 0.22),
            ),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Text(
                valueText,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontSize: ScreenUtil().setSp(18),
                  fontWeight: FontWeight.w800,
                  color: Colors.white,
                ),
              ),
              SizedBox(height: ScreenUtil().setHeight(4)),
              Text(
                label,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontSize: ScreenUtil().setSp(11),
                  height: 1.25,
                  color: Colors.white.withValues(alpha: 0.88),
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ShortcutGrid extends StatelessWidget {
  const _ShortcutGrid({required this.controller});

  final ProfileLogic controller;

  @override
  Widget build(BuildContext context) {
    final ColorScheme cs = Theme.of(context).colorScheme;

    final List<_ShortcutItem> items = <_ShortcutItem>[
      _ShortcutItem(
        icon: Icons.grid_view_rounded,
        title: Lang.profileShortcutWorks,
        colors: const <Color>[Color(0xFF0F766E), Color(0xFF2DD4BF)],
        onTap: controller.goWorksExports,
      ),
      _ShortcutItem(
        icon: Icons.auto_awesome_rounded,
        title: Lang.profileShortcutBeautify,
        colors: const <Color>[Color(0xFFA21CAF), Color(0xFFE879F9)],
        onTap: () => Get.toNamed<void>('/feature/gif_beautify'),
      ),
      _ShortcutItem(
        icon: Icons.bar_chart_rounded,
        title: Lang.profileShortcutStats,
        colors: const <Color>[Color(0xFF115E59), Color(0xFF14B8A6)],
        onTap: () => Get.toNamed<void>('/profile/stats'),
      ),
      _ShortcutItem(
        icon: Icons.history_rounded,
        title: Lang.profileShortcutExportList,
        colors: const <Color>[Color(0xFF134E4A), Color(0xFF0D9488)],
        onTap: () => Get.toNamed<void>('/profile/export_history'),
      ),
    ];

    return LayoutBuilder(
      builder: (BuildContext context, BoxConstraints c) {
        final double gap = ScreenUtil().setWidth(12);
        final double tileW = (c.maxWidth - gap) / 2;
        return Wrap(
          spacing: gap,
          runSpacing: ScreenUtil().setHeight(12),
          children: items
              .map(
                (_ShortcutItem e) => _ShortcutTile(
                  width: tileW,
                  item: e,
                  cs: cs,
                ),
              )
              .toList(),
        );
      },
    );
  }
}

class _ShortcutItem {
  const _ShortcutItem({
    required this.icon,
    required this.title,
    required this.colors,
    required this.onTap,
  });

  final IconData icon;
  final String title;
  final List<Color> colors;
  final VoidCallback onTap;
}

class _ShortcutTile extends StatelessWidget {
  const _ShortcutTile({
    required this.width,
    required this.item,
    required this.cs,
  });

  final double width;
  final _ShortcutItem item;
  final ColorScheme cs;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: item.onTap,
        borderRadius: BorderRadius.circular(ScreenUtil().radius(18)),
        child: Ink(
          width: width,
          padding: EdgeInsets.all(ScreenUtil().setWidth(14)),
          decoration: BoxDecoration(
            color: cs.surfaceContainerHighest.withValues(alpha: 0.4),
            borderRadius: BorderRadius.circular(ScreenUtil().radius(18)),
            border: Border.all(
              color: cs.outlineVariant.withValues(alpha: 0.48),
            ),
          ),
          child: Row(
            children: <Widget>[
              Container(
                width: ScreenUtil().setWidth(44),
                height: ScreenUtil().setWidth(44),
                decoration: BoxDecoration(
                  borderRadius:
                      BorderRadius.circular(ScreenUtil().radius(12)),
                  gradient: LinearGradient(
                    colors: item.colors,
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
              SizedBox(width: ScreenUtil().setWidth(12)),
              Expanded(
                child: Text(
                  item.title,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: ScreenUtil().setSp(14),
                    fontWeight: FontWeight.w700,
                    height: 1.2,
                    color: cs.onSurface,
                  ),
                ),
              ),
              Icon(
                Icons.chevron_right_rounded,
                color: cs.primary,
                size: ScreenUtil().setSp(22),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _MoreTile extends StatelessWidget {
  const _MoreTile({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.onTap,
  });

  final IconData icon;
  final String title;
  final String? subtitle;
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
          padding: EdgeInsets.symmetric(
            horizontal: ScreenUtil().setWidth(14),
            vertical: ScreenUtil().setHeight(14),
          ),
          decoration: BoxDecoration(
            color: cs.surfaceContainerHighest.withValues(alpha: 0.35),
            borderRadius: BorderRadius.circular(ScreenUtil().radius(16)),
            border: Border.all(
              color: cs.outlineVariant.withValues(alpha: 0.45),
            ),
          ),
          child: Row(
            children: <Widget>[
              Icon(
                icon,
                color: cs.primary,
                size: ScreenUtil().setSp(24),
              ),
              SizedBox(width: ScreenUtil().setWidth(12)),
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
                        fontWeight: FontWeight.w600,
                        color: cs.onSurface,
                      ),
                    ),
                    if (subtitle != null && subtitle!.isNotEmpty) ...<Widget>[
                      SizedBox(height: ScreenUtil().setHeight(4)),
                      Text(
                        subtitle!,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: ScreenUtil().setSp(12),
                          color: cs.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ],
                ),
              ),
              Icon(
                Icons.chevron_right_rounded,
                color: cs.onSurfaceVariant,
                size: ScreenUtil().setSp(22),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
