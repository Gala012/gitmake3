import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';

import '../../lang/lang.dart';
import '../../theme/app_theme.dart';
import 'profile_stats_logic.dart';

class ProfileStatsView extends GetView<ProfileStatsLogic> {
  const ProfileStatsView({super.key});

  static String _formatBytes(int bytes) {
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
          Lang.statsTitle,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: TextStyle(
            fontSize: ScreenUtil().setSp(18),
            fontWeight: FontWeight.w700,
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
              child: Padding(
                padding: EdgeInsets.fromLTRB(
                  ScreenUtil().setWidth(20),
                  ScreenUtil().setHeight(8),
                  ScreenUtil().setWidth(20),
                  ScreenUtil().setHeight(6),
                ),
                child: _SectionTitle(text: Lang.statsSectionOverview),
              ),
            ),
            SliverToBoxAdapter(
              child: Padding(
                padding: EdgeInsets.symmetric(horizontal: ScreenUtil().setWidth(20)),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: <Widget>[
                    Obx(
                      () => IntrinsicHeight(
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: <Widget>[
                            Expanded(
                              child: _StatCard(
                                label: Lang.statsExportsWeek,
                                value:
                                    '${controller.exportsThisWeek.value}',
                                icon: Icons.calendar_view_week_rounded,
                                color: cs,
                              ),
                            ),
                            SizedBox(width: ScreenUtil().setWidth(12)),
                            Expanded(
                              child: _StatCard(
                                label: Lang.statsExportsAll,
                                value:
                                    '${controller.exportsTotal.value}',
                                icon: Icons.stacked_bar_chart_rounded,
                                color: cs,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    SizedBox(height: ScreenUtil().setHeight(12)),
                    Obx(
                      () => IntrinsicHeight(
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: <Widget>[
                            Expanded(
                              child: _StatCard(
                                label: Lang.statsSavedSpace,
                                value: _formatBytes(
                                  controller.savedBytes.value,
                                ),
                                icon: Icons.savings_outlined,
                                color: cs,
                              ),
                            ),
                            SizedBox(width: ScreenUtil().setWidth(12)),
                            Expanded(
                              child: _StatCard(
                                label: Lang.statsAvgCompression,
                                value:
                                    controller.hasCompressionSamples.value
                                    ? '${controller.avgCompressionPercent.value.toStringAsFixed(0)}%'
                                    : '—',
                                icon: Icons.trending_down_rounded,
                                color: cs,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    SizedBox(height: ScreenUtil().setHeight(12)),
                    Obx(
                      () => IntrinsicHeight(
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: <Widget>[
                            Expanded(
                              child: _StatCard(
                                label: Lang.statsDraftsTitle,
                                value:
                                    '${controller.draftsTotal.value}',
                                icon: Icons.bookmark_outline_rounded,
                                color: cs,
                              ),
                            ),
                            SizedBox(width: ScreenUtil().setWidth(12)),
                            Expanded(
                              child: _StatCard(
                                label: Lang.statsTotalStorageTitle,
                                value: _formatBytes(
                                  controller.totalExportBytes.value,
                                ),
                                icon: Icons.folder_open_rounded,
                                color: cs,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    Obx(
                      () {
                        if (controller.hasCompressionSamples.value) {
                          return const SizedBox.shrink();
                        }
                        return Padding(
                          padding: EdgeInsets.only(
                            top: ScreenUtil().setHeight(10),
                          ),
                          child: Text(
                            Lang.statsAvgCompressionHint,
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              fontSize: ScreenUtil().setSp(12),
                              height: 1.35,
                              color: cs.onSurfaceVariant,
                            ),
                          ),
                        );
                      },
                    ),
                  ],
                ),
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
                child: _SectionTitle(text: Lang.statsSectionTrend),
              ),
            ),
            SliverToBoxAdapter(
              child: Padding(
                padding: EdgeInsets.symmetric(horizontal: ScreenUtil().setWidth(20)),
                child: _TrendCard(controller: controller, cs: cs),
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
                child: _SectionTitle(text: Lang.statsSectionBySource),
              ),
            ),
            SliverToBoxAdapter(
              child: Padding(
                padding: EdgeInsets.fromLTRB(
                  ScreenUtil().setWidth(20),
                  0,
                  ScreenUtil().setWidth(20),
                  ScreenUtil().setHeight(32) +
                      MediaQuery.paddingOf(context).bottom,
                ),
                child: _SourceBreakdownCard(controller: controller, cs: cs),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _SectionTitle extends StatelessWidget {
  const _SectionTitle({required this.text});

  final String text;

  @override
  Widget build(BuildContext context) {
    final ColorScheme cs = Theme.of(context).colorScheme;
    return Text(
      text,
      maxLines: 1,
      overflow: TextOverflow.ellipsis,
      style: TextStyle(
        fontSize: ScreenUtil().setSp(16),
        fontWeight: FontWeight.w800,
        color: cs.onSurface,
      ),
    );
  }
}

class _TrendCard extends StatelessWidget {
  const _TrendCard({
    required this.controller,
    required this.cs,
  });

  final ProfileStatsLogic controller;
  final ColorScheme cs;

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 0,
      color: cs.surfaceContainerHighest.withValues(alpha: 0.35),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(ScreenUtil().radius(16)),
        side: BorderSide(
          color: cs.outlineVariant.withValues(alpha: 0.45),
        ),
      ),
      child: Padding(
        padding: EdgeInsets.all(ScreenUtil().setWidth(18)),
        child: Obx(
          () {
            final List<int> counts = controller.trendCounts.toList();
            final List<String> labels = controller.trendLabels.toList();
            int maxC = 0;
            for (final int c in counts) {
              if (c > maxC) {
                maxC = c;
              }
            }
            if (maxC < 1) {
              maxC = 1;
            }
            final int sum = counts.fold<int>(0, (int a, int b) => a + b);
            final double barAreaH = ScreenUtil().setHeight(108);
            final double labelRowH = ScreenUtil().setHeight(22);

            if (sum == 0) {
              return SizedBox(
                height: barAreaH + labelRowH + ScreenUtil().setHeight(6),
                child: Center(
                  child: Padding(
                    padding: EdgeInsets.symmetric(
                      horizontal: ScreenUtil().setWidth(8),
                    ),
                    child: Text(
                      Lang.statsTrendEmpty,
                      maxLines: 3,
                      overflow: TextOverflow.ellipsis,
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: ScreenUtil().setSp(14),
                        color: cs.onSurfaceVariant,
                      ),
                    ),
                  ),
                ),
              );
            }

            return Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              mainAxisSize: MainAxisSize.min,
              children: <Widget>[
                SizedBox(
                  height: barAreaH,
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: List<Widget>.generate(7, (int i) {
                      final int c = i < counts.length ? counts[i] : 0;
                      return Expanded(
                        child: Padding(
                          padding: EdgeInsets.symmetric(
                            horizontal: ScreenUtil().setWidth(2),
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: <Widget>[
                              if (c > 0)
                                Padding(
                                  padding: EdgeInsets.only(
                                    bottom: ScreenUtil().setHeight(2),
                                  ),
                                  child: Text(
                                    '$c',
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    textAlign: TextAlign.center,
                                    style: TextStyle(
                                      fontSize: ScreenUtil().setSp(10),
                                      height: 1.0,
                                      fontWeight: FontWeight.w700,
                                      color: AppTheme.primaryTeal,
                                    ),
                                  ),
                                ),
                              Expanded(
                                child: LayoutBuilder(
                                  builder: (
                                    BuildContext ctx,
                                    BoxConstraints cons,
                                  ) {
                                    final double maxH = math.max(
                                      0,
                                      cons.maxHeight,
                                    );
                                    final double ratio =
                                        maxC > 0 ? c / maxC : 0;
                                    final double barH = c > 0
                                        ? (maxH * ratio).clamp(
                                            ScreenUtil().setHeight(4),
                                            maxH,
                                          )
                                        : ScreenUtil().setHeight(3);
                                    return Align(
                                      alignment: Alignment.bottomCenter,
                                      child: AnimatedContainer(
                                        duration: const Duration(
                                          milliseconds: 220,
                                        ),
                                        curve: Curves.easeOutCubic,
                                        width: double.infinity,
                                        height: barH,
                                        decoration: BoxDecoration(
                                          color: c > 0
                                              ? AppTheme.primaryTeal
                                                  .withValues(
                                                    alpha: 0.88,
                                                  )
                                              : cs.outlineVariant
                                                  .withValues(
                                                    alpha: 0.22,
                                                  ),
                                          borderRadius:
                                              BorderRadius.circular(
                                            ScreenUtil().radius(6),
                                          ),
                                        ),
                                      ),
                                    );
                                  },
                                ),
                              ),
                            ],
                          ),
                        ),
                      );
                    }),
                  ),
                ),
                SizedBox(height: ScreenUtil().setHeight(8)),
                SizedBox(
                  height: labelRowH,
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: List<Widget>.generate(7, (int i) {
                      final String lb =
                          i < labels.length ? labels[i] : '';
                      return Expanded(
                        child: Padding(
                          padding: EdgeInsets.symmetric(
                            horizontal: ScreenUtil().setWidth(2),
                          ),
                          child: Text(
                            lb,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              fontSize: ScreenUtil().setSp(10),
                              color: cs.onSurfaceVariant,
                              fontWeight: FontWeight.w600,
                              height: 1.1,
                            ),
                          ),
                        ),
                      );
                    }),
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}

class _SourceBreakdownCard extends StatelessWidget {
  const _SourceBreakdownCard({
    required this.controller,
    required this.cs,
  });

  final ProfileStatsLogic controller;
  final ColorScheme cs;

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 0,
      color: cs.surfaceContainerHighest.withValues(alpha: 0.35),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(ScreenUtil().radius(16)),
        side: BorderSide(
          color: cs.outlineVariant.withValues(alpha: 0.45),
        ),
      ),
      child: Obx(
        () {
          final List<SourceStatRow> rows = controller.sourceBreakdown.toList();
          if (rows.isEmpty) {
            return Padding(
              padding: EdgeInsets.all(ScreenUtil().setWidth(20)),
              child: Text(
                Lang.statsBySourceEmpty,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontSize: ScreenUtil().setSp(14),
                  color: cs.onSurfaceVariant,
                ),
              ),
            );
          }

          return Column(
            children: List<Widget>.generate(rows.length, (int i) {
              final SourceStatRow r = rows[i];
              final bool last = i == rows.length - 1;
              return Column(
                children: <Widget>[
                  Padding(
                    padding: EdgeInsets.symmetric(
                      horizontal: ScreenUtil().setWidth(16),
                      vertical: ScreenUtil().setHeight(12),
                    ),
                    child: Row(
                      children: <Widget>[
                        Container(
                          width: ScreenUtil().setWidth(8),
                          height: ScreenUtil().setWidth(8),
                          decoration: BoxDecoration(
                            color: AppTheme.primaryTeal.withValues(
                              alpha: 0.85,
                            ),
                            shape: BoxShape.circle,
                          ),
                        ),
                        SizedBox(width: ScreenUtil().setWidth(12)),
                        Expanded(
                          child: Text(
                            r.label,
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              fontSize: ScreenUtil().setSp(15),
                              fontWeight: FontWeight.w600,
                              color: cs.onSurface,
                              height: 1.25,
                            ),
                          ),
                        ),
                        SizedBox(width: ScreenUtil().setWidth(8)),
                        Flexible(
                          fit: FlexFit.loose,
                          child: Text(
                            '${r.count}${Lang.statsUnitTimes}',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            textAlign: TextAlign.end,
                            style: TextStyle(
                              fontSize: ScreenUtil().setSp(15),
                              fontWeight: FontWeight.w800,
                              color: cs.primary,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  if (!last)
                    Divider(
                      height: 1,
                      indent: ScreenUtil().setWidth(36),
                      color: cs.outlineVariant.withValues(alpha: 0.35),
                    ),
                ],
              );
            }),
          );
        },
      ),
    );
  }
}

class _StatCard extends StatelessWidget {
  const _StatCard({
    required this.label,
    required this.value,
    required this.icon,
    required this.color,
  });

  final String label;
  final String value;
  final IconData icon;
  final ColorScheme color;

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 0,
      color: color.surface,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(ScreenUtil().radius(16)),
        side: BorderSide(
          color: color.outlineVariant.withValues(alpha: 0.45),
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
          mainAxisAlignment: MainAxisAlignment.start,
          mainAxisSize: MainAxisSize.max,
          children: <Widget>[
            Icon(icon, color: color.primary, size: ScreenUtil().setSp(24)),
            SizedBox(height: ScreenUtil().setHeight(12)),
            Text(
              value,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                fontSize: ScreenUtil().setSp(21),
                fontWeight: FontWeight.w800,
                color: color.onSurface,
                height: 1.1,
              ),
            ),
            SizedBox(height: ScreenUtil().setHeight(4)),
            Text(
              label,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                fontSize: ScreenUtil().setSp(12),
                height: 1.3,
                color: color.onSurfaceVariant,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
