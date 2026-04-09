import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';

import '../../db_gif_make3/db_gif_make3_entity.dart';
import '../../lang/lang.dart';
import '../../theme/app_theme.dart';
import '../export_preview/export_preview_view.dart';
import 'works_logic.dart';

const List<Color> _kWorksHeaderGradient = <Color>[
  Color(0xFF0F766E),
  Color(0xFF0D9488),
  Color(0xFF2DD4BF),
];

class WorksView extends GetView<WorksLogic> {
  const WorksView({super.key});

  static String _formatTime(int ms) {
    final DateTime d = DateTime.fromMillisecondsSinceEpoch(ms);
    String two(int v) => v.toString().padLeft(2, '0');
    return '${d.year}-${two(d.month)}-${two(d.day)} ${two(d.hour)}:${two(d.minute)}';
  }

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

  static String _sourceTypeLabel(String t) {
    switch (t) {
      case 'video_to_gif':
        return Lang.featureVideoToGif;
      case 'images_to_gif':
        return Lang.featureImagesToGif;
      case 'gif_reverse':
        return Lang.featureGifReverse;
      case 'gif_caption':
        return Lang.exportSourceLegacyGifCaption;
      case 'gif_merge':
        return Lang.featureGifMerge;
      case 'gif_compress':
        return Lang.featureGifCompress;
      case 'split_frame':
        return Lang.featureGifSplit;
      default:
        return t;
    }
  }

  static String _draftFeatureLabel(String t) {
    switch (t) {
      case 'video':
        return Lang.featureVideoToGif;
      case 'images':
        return Lang.featureImagesToGif;
      case 'reverse':
        return Lang.featureGifReverse;
      case 'split':
        return Lang.featureGifSplit;
      case 'compress':
        return Lang.featureGifCompress;
      case 'merge':
        return Lang.featureGifMerge;
      default:
        return t;
    }
  }

  Future<void> _confirmDeleteExport(BuildContext context, ExportRecord r) async {
    final ColorScheme cs = Theme.of(context).colorScheme;
    final bool? ok = await showModalBottomSheet<bool>(
      context: context,
      showDragHandle: true,
      useSafeArea: true,
      builder: (BuildContext sheetContext) {
        return Padding(
          padding: EdgeInsets.fromLTRB(
            ScreenUtil().setWidth(20),
            ScreenUtil().setHeight(8),
            ScreenUtil().setWidth(20),
            ScreenUtil().setHeight(24),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              Text(
                Lang.worksDeleteExportTitle,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontSize: ScreenUtil().setSp(18),
                  fontWeight: FontWeight.w800,
                  color: cs.onSurface,
                ),
              ),
              SizedBox(height: ScreenUtil().setHeight(10)),
              Text(
                Lang.worksDeleteExportBody,
                maxLines: 4,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontSize: ScreenUtil().setSp(14),
                  height: 1.45,
                  color: cs.onSurfaceVariant,
                ),
              ),
              SizedBox(height: ScreenUtil().setHeight(22)),
              Row(
                children: <Widget>[
                  Expanded(
                    child: OutlinedButton(
                      onPressed: () => Navigator.of(sheetContext).pop(false),
                      child: Text(
                        Lang.commonBack,
                        style: TextStyle(fontSize: ScreenUtil().setSp(15)),
                      ),
                    ),
                  ),
                  SizedBox(width: ScreenUtil().setWidth(12)),
                  Expanded(
                    child: FilledButton(
                      onPressed: () => Navigator.of(sheetContext).pop(true),
                      style: FilledButton.styleFrom(
                        backgroundColor: cs.error,
                        foregroundColor: cs.onError,
                      ),
                      child: Text(
                        Lang.commonDelete,
                        style: TextStyle(fontSize: ScreenUtil().setSp(15)),
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        );
      },
    );
    if (ok == true) await controller.deleteExport(r);
  }

  Future<void> _confirmDeleteDraft(BuildContext context, DraftRecord r) async {
    final ColorScheme cs = Theme.of(context).colorScheme;
    final bool? ok = await showModalBottomSheet<bool>(
      context: context,
      showDragHandle: true,
      useSafeArea: true,
      builder: (BuildContext sheetContext) {
        return Padding(
          padding: EdgeInsets.fromLTRB(
            ScreenUtil().setWidth(20),
            ScreenUtil().setHeight(8),
            ScreenUtil().setWidth(20),
            ScreenUtil().setHeight(24),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              Text(
                Lang.worksDeleteDraftTitle,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontSize: ScreenUtil().setSp(18),
                  fontWeight: FontWeight.w800,
                  color: cs.onSurface,
                ),
              ),
              SizedBox(height: ScreenUtil().setHeight(10)),
              Text(
                Lang.worksDeleteDraftBody,
                maxLines: 4,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontSize: ScreenUtil().setSp(14),
                  height: 1.45,
                  color: cs.onSurfaceVariant,
                ),
              ),
              SizedBox(height: ScreenUtil().setHeight(22)),
              Row(
                children: <Widget>[
                  Expanded(
                    child: OutlinedButton(
                      onPressed: () => Navigator.of(sheetContext).pop(false),
                      child: Text(
                        Lang.commonBack,
                        style: TextStyle(fontSize: ScreenUtil().setSp(15)),
                      ),
                    ),
                  ),
                  SizedBox(width: ScreenUtil().setWidth(12)),
                  Expanded(
                    child: FilledButton(
                      onPressed: () => Navigator.of(sheetContext).pop(true),
                      style: FilledButton.styleFrom(
                        backgroundColor: cs.error,
                        foregroundColor: cs.onError,
                      ),
                      child: Text(
                        Lang.commonDelete,
                        style: TextStyle(fontSize: ScreenUtil().setSp(15)),
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        );
      },
    );
    if (ok == true) await controller.deleteDraft(r);
  }

  @override
  Widget build(BuildContext context) {
    final ColorScheme cs = Theme.of(context).colorScheme;

    return Scaffold(
      backgroundColor: cs.surface,
      appBar: AppBar(
        title: Text(
          Lang.tabWorks,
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
        child: Obx(
          () {
            final int seg = controller.segmentIndex.value;
            final bool exportEmpty = controller.exports.isEmpty;
            final bool draftEmpty = controller.drafts.isEmpty;

            final List<Widget> slivers = <Widget>[
              SliverToBoxAdapter(
                child: _WorksHeroBlock(controller: controller),
              ),
              SliverToBoxAdapter(
                child: Padding(
                  padding: EdgeInsets.fromLTRB(
                    ScreenUtil().setWidth(20),
                    ScreenUtil().setHeight(16),
                    ScreenUtil().setWidth(20),
                    ScreenUtil().setHeight(8),
                  ),
                  child: _CapsuleTabBar(controller: controller),
                ),
              ),
              SliverToBoxAdapter(
                child: Padding(
                  padding: EdgeInsets.symmetric(
                    horizontal: ScreenUtil().setWidth(20),
                  ),
                  child: Row(
                    children: <Widget>[
                      Icon(
                        seg == 0
                            ? Icons.folder_special_rounded
                            : Icons.edit_note_rounded,
                        size: ScreenUtil().setSp(20),
                        color: cs.primary,
                      ),
                      SizedBox(width: ScreenUtil().setWidth(8)),
                      Expanded(
                        child: Text(
                          seg == 0
                              ? Lang.worksSectionRecentExports
                              : Lang.worksSectionDraftsList,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontSize: ScreenUtil().setSp(17),
                            fontWeight: FontWeight.w800,
                            color: cs.onSurface,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              SliverToBoxAdapter(
                child: SizedBox(height: ScreenUtil().setHeight(12)),
              ),
            ];

            if (seg == 0 && exportEmpty) {
              slivers.add(
                SliverFillRemaining(
                  hasScrollBody: false,
                  child: _EmptyState(
                    icon: Icons.movie_creation_outlined,
                    title: Lang.worksEmptyExports,
                    subtitle: Lang.worksEmptyExportsHint,
                  ),
                ),
              );
            } else if (seg == 1 && draftEmpty) {
              slivers.add(
                SliverFillRemaining(
                  hasScrollBody: false,
                  child: _EmptyState(
                    icon: Icons.edit_note_rounded,
                    title: Lang.worksEmptyDrafts,
                    subtitle: Lang.worksEmptyDraftsHint,
                  ),
                ),
              );
            } else if (seg == 0) {
              final int n = controller.exports.length;
              final double bottomPad =
                  ScreenUtil().setHeight(92) +
                  MediaQuery.paddingOf(context).bottom;
              slivers.add(
                SliverPadding(
                  padding: EdgeInsets.fromLTRB(
                    ScreenUtil().setWidth(20),
                    0,
                    ScreenUtil().setWidth(20),
                    bottomPad,
                  ),
                  sliver: SliverList(
                    delegate: SliverChildBuilderDelegate(
                      (BuildContext context, int i) {
                        final ExportRecord r = controller.exports[i];
                        return Padding(
                          padding: EdgeInsets.only(
                            bottom: i < n - 1
                                ? ScreenUtil().setHeight(14)
                                : 0,
                          ),
                          child: _ExportWorkCard(
                            record: r,
                            onOpen: () => ExportPreviewView.open(r),
                            onDelete: () =>
                                _confirmDeleteExport(context, r),
                            sourceLabel:
                                _sourceTypeLabel(r.sourceType),
                            timeLabel: _formatTime(r.createdAt),
                            sizeLabel: _formatBytes(r.sizeBytes),
                          ),
                        );
                      },
                      childCount: n,
                    ),
                  ),
                ),
              );
            } else {
              final int n = controller.drafts.length;
              final double bottomPad =
                  ScreenUtil().setHeight(92) +
                  MediaQuery.paddingOf(context).bottom;
              slivers.add(
                SliverPadding(
                  padding: EdgeInsets.fromLTRB(
                    ScreenUtil().setWidth(20),
                    0,
                    ScreenUtil().setWidth(20),
                    bottomPad,
                  ),
                  sliver: SliverList(
                    delegate: SliverChildBuilderDelegate(
                      (BuildContext context, int i) {
                        final DraftRecord d = controller.drafts[i];
                        return Padding(
                          padding: EdgeInsets.only(
                            bottom: i < n - 1
                                ? ScreenUtil().setHeight(14)
                                : 0,
                          ),
                          child: _DraftWorkCard(
                            draft: d,
                            featureLabel: _draftFeatureLabel(
                              d.featureType,
                            ),
                            timeLabel: _formatTime(d.updatedAt),
                            onOpen: () => controller.openDraft(d),
                            onDelete: () =>
                                _confirmDeleteDraft(context, d),
                          ),
                        );
                      },
                      childCount: n,
                    ),
                  ),
                ),
              );
            }

            return CustomScrollView(
              physics: const AlwaysScrollableScrollPhysics(
                parent: BouncingScrollPhysics(),
              ),
              slivers: slivers,
            );
          },
        ),
      ),
    );
  }
}

class _WorksHeroBlock extends StatelessWidget {
  const _WorksHeroBlock({required this.controller});

  final WorksLogic controller;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      margin: EdgeInsets.fromLTRB(
        ScreenUtil().setWidth(16),
        ScreenUtil().setHeight(6),
        ScreenUtil().setWidth(16),
        0,
      ),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: _kWorksHeaderGradient,
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(ScreenUtil().radius(24)),
        boxShadow: <BoxShadow>[
          BoxShadow(
            color: AppTheme.primaryTeal.withValues(alpha: 0.25),
            blurRadius: 18,
            offset: Offset(0, ScreenUtil().setHeight(8)),
          ),
        ],
      ),
      clipBehavior: Clip.antiAlias,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          Padding(
            padding: EdgeInsets.fromLTRB(
              ScreenUtil().setWidth(18),
              ScreenUtil().setHeight(18),
              ScreenUtil().setWidth(18),
              ScreenUtil().setHeight(4),
            ),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Container(
                  padding: EdgeInsets.all(ScreenUtil().setWidth(8)),
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.2),
                    borderRadius:
                        BorderRadius.circular(ScreenUtil().radius(12)),
                  ),
                  child: Icon(
                    Icons.palette_rounded,
                    color: Colors.white,
                    size: ScreenUtil().setSp(22),
                  ),
                ),
                SizedBox(width: ScreenUtil().setWidth(12)),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      Text(
                        Lang.worksHeroTitle,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: ScreenUtil().setSp(13),
                          fontWeight: FontWeight.w700,
                          letterSpacing: 0.5,
                          color: Colors.white.withValues(alpha: 0.9),
                        ),
                      ),
                      SizedBox(height: ScreenUtil().setHeight(4)),
                      Text(
                        Lang.worksPageLead,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: ScreenUtil().setSp(13),
                          height: 1.35,
                          color: Colors.white.withValues(alpha: 0.88),
                        ),
                      ),
                    ],
                  ),
                ),
                Material(
                  color: Colors.white.withValues(alpha: 0.2),
                  shape: const CircleBorder(),
                  clipBehavior: Clip.antiAlias,
                  child: IconButton(
                    onPressed: controller.reload,
                    icon: Icon(
                      Icons.refresh_rounded,
                      color: Colors.white,
                      size: ScreenUtil().setSp(22),
                    ),
                  ),
                ),
              ],
            ),
          ),
          Padding(
            padding: EdgeInsets.symmetric(
              horizontal: ScreenUtil().setWidth(18),
            ),
            child: Container(
              height: ScreenUtil().setHeight(1),
              color: Colors.white.withValues(alpha: 0.22),
            ),
          ),
          SizedBox(height: ScreenUtil().setHeight(12)),
          Obx(
            () {
              final int seg = controller.segmentIndex.value;
              return Padding(
                padding: EdgeInsets.only(
                  left: ScreenUtil().setWidth(6),
                  right: ScreenUtil().setWidth(6),
                  bottom: ScreenUtil().setHeight(16),
                ),
                child: Row(
                  children: <Widget>[
                    Expanded(
                      child: _UnifiedStatHalf(
                        value: '${controller.exports.length}',
                        caption: Lang.worksStatExportsLabel,
                        selected: seg == 0,
                        alignEnd: false,
                        onTap: () {
                          controller.openExportsTab();
                          controller.setSegment(0);
                        },
                      ),
                    ),
                    Container(
                      width: ScreenUtil().setWidth(1),
                      height: ScreenUtil().setHeight(44),
                      color: Colors.white.withValues(alpha: 0.25),
                    ),
                    Expanded(
                      child: _UnifiedStatHalf(
                        value: '${controller.drafts.length}',
                        caption: Lang.worksStatDraftsLabel,
                        selected: seg == 1,
                        alignEnd: true,
                        onTap: () {
                          controller.openDraftsTab();
                          controller.setSegment(1);
                        },
                      ),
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

class _UnifiedStatHalf extends StatelessWidget {
  const _UnifiedStatHalf({
    required this.value,
    required this.caption,
    required this.selected,
    required this.alignEnd,
    required this.onTap,
  });

  final String value;
  final String caption;
  final bool selected;
  final bool alignEnd;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        splashColor: Colors.white.withValues(alpha: 0.12),
        highlightColor: Colors.white.withValues(alpha: 0.06),
        borderRadius: BorderRadius.circular(ScreenUtil().radius(12)),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          curve: Curves.easeOut,
          padding: EdgeInsets.symmetric(
            horizontal: ScreenUtil().setWidth(12),
            vertical: ScreenUtil().setHeight(14),
          ),
          decoration: BoxDecoration(
            border: Border(
              bottom: BorderSide(
                color: selected
                    ? Colors.white.withValues(alpha: 0.95)
                    : Colors.transparent,
                width: ScreenUtil().setWidth(2.5),
              ),
            ),
          ),
          child: Column(
            crossAxisAlignment: alignEnd
                ? CrossAxisAlignment.end
                : CrossAxisAlignment.start,
            children: <Widget>[
              Text(
                value,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontSize: ScreenUtil().setSp(22),
                  fontWeight:
                      selected ? FontWeight.w900 : FontWeight.w800,
                  color: Colors.white,
                  height: 1,
                ),
              ),
              SizedBox(height: ScreenUtil().setHeight(4)),
              Text(
                caption,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontSize: ScreenUtil().setSp(11),
                  fontWeight: FontWeight.w600,
                  color: Colors.white.withValues(
                    alpha: selected ? 0.92 : 0.82,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _CapsuleTabBar extends StatelessWidget {
  const _CapsuleTabBar({required this.controller});

  final WorksLogic controller;

  @override
  Widget build(BuildContext context) {
    final ColorScheme cs = Theme.of(context).colorScheme;

    return Obx(
      () {
        final int seg = controller.segmentIndex.value;
        return Container(
          padding: EdgeInsets.all(ScreenUtil().setWidth(4)),
          decoration: BoxDecoration(
            color: cs.surfaceContainerHighest.withValues(alpha: 0.55),
            borderRadius:
                BorderRadius.circular(ScreenUtil().radius(16)),
            border: Border.all(
              color: cs.outlineVariant.withValues(alpha: 0.4),
            ),
          ),
          child: Row(
            children: <Widget>[
              Expanded(
                child: _CapsuleTab(
                  label: Lang.worksTabExports,
                  selected: seg == 0,
                  onTap: () {
                    controller.openExportsTab();
                    controller.setSegment(0);
                  },
                ),
              ),
              SizedBox(width: ScreenUtil().setWidth(6)),
              Expanded(
                child: _CapsuleTab(
                  label: Lang.worksTabDrafts,
                  selected: seg == 1,
                  onTap: () {
                    controller.openDraftsTab();
                    controller.setSegment(1);
                  },
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

class _CapsuleTab extends StatelessWidget {
  const _CapsuleTab({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final ColorScheme cs = Theme.of(context).colorScheme;

    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(ScreenUtil().radius(12)),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          curve: Curves.easeOut,
          padding: EdgeInsets.symmetric(
            vertical: ScreenUtil().setHeight(12),
          ),
          decoration: BoxDecoration(
            color: selected ? cs.primary : Colors.transparent,
            borderRadius:
                BorderRadius.circular(ScreenUtil().radius(12)),
            boxShadow: selected
                ? <BoxShadow>[
                    BoxShadow(
                      color: cs.primary.withValues(alpha: 0.28),
                      blurRadius: 8,
                      offset: Offset(0, ScreenUtil().setHeight(2)),
                    ),
                  ]
                : null,
          ),
          alignment: Alignment.center,
          child: Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              fontSize: ScreenUtil().setSp(14),
              fontWeight: FontWeight.w800,
              color: selected ? cs.onPrimary : cs.onSurface,
            ),
          ),
        ),
      ),
    );
  }
}

class _ExportWorkCard extends StatelessWidget {
  const _ExportWorkCard({
    required this.record,
    required this.onOpen,
    required this.onDelete,
    required this.sourceLabel,
    required this.timeLabel,
    required this.sizeLabel,
  });

  final ExportRecord record;
  final VoidCallback onOpen;
  final VoidCallback onDelete;
  final String sourceLabel;
  final String timeLabel;
  final String sizeLabel;

  @override
  Widget build(BuildContext context) {
    final ColorScheme cs = Theme.of(context).colorScheme;
    final File f = File(record.filePath);
    final bool exists = f.existsSync();

    return Material(
      color: Colors.transparent,
      elevation: 0,
      shadowColor: Colors.transparent,
      child: InkWell(
        onTap: onOpen,
        borderRadius: BorderRadius.circular(ScreenUtil().radius(20)),
        child: Ink(
          decoration: BoxDecoration(
            color: cs.surface,
            borderRadius: BorderRadius.circular(ScreenUtil().radius(20)),
            border: Border.all(
              color: cs.outlineVariant.withValues(alpha: 0.45),
            ),
            boxShadow: <BoxShadow>[
              BoxShadow(
                color: cs.shadow.withValues(alpha: 0.06),
                blurRadius: 16,
                offset: Offset(0, ScreenUtil().setHeight(4)),
              ),
            ],
          ),
          child: IntrinsicHeight(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: <Widget>[
                Container(
                  width: ScreenUtil().setWidth(5),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.horizontal(
                      left: Radius.circular(ScreenUtil().radius(20)),
                    ),
                    gradient: LinearGradient(
                      colors: <Color>[
                        AppTheme.primaryTeal,
                        AppTheme.accentMint,
                      ],
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                    ),
                  ),
                ),
                Expanded(
                  child: Padding(
                    padding: EdgeInsets.fromLTRB(
                      ScreenUtil().setWidth(12),
                      ScreenUtil().setHeight(12),
                      ScreenUtil().setWidth(4),
                      ScreenUtil().setHeight(12),
                    ),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: <Widget>[
                        Stack(
                          clipBehavior: Clip.none,
                          children: <Widget>[
                            ClipRRect(
                              borderRadius: BorderRadius.circular(
                                ScreenUtil().radius(16),
                              ),
                              child: exists
                                  ? Image.file(
                                      f,
                                      width: ScreenUtil().setWidth(80),
                                      height: ScreenUtil().setWidth(80),
                                      fit: BoxFit.cover,
                                      errorBuilder: (
                                        BuildContext context,
                                        Object err,
                                        StackTrace? st,
                                      ) {
                                        return _BrokenThumb(
                                          size: ScreenUtil().setWidth(80),
                                          cs: cs,
                                        );
                                      },
                                    )
                                  : _BrokenThumb(
                                      size: ScreenUtil().setWidth(80),
                                      cs: cs,
                                    ),
                            ),
                            Positioned(
                              right: -ScreenUtil().setWidth(2),
                              bottom: -ScreenUtil().setHeight(2),
                              child: Container(
                                padding: EdgeInsets.symmetric(
                                  horizontal: ScreenUtil().setWidth(6),
                                  vertical: ScreenUtil().setHeight(2),
                                ),
                                decoration: BoxDecoration(
                                  color: cs.primary,
                                  borderRadius: BorderRadius.circular(
                                    ScreenUtil().radius(8),
                                  ),
                                  boxShadow: <BoxShadow>[
                                    BoxShadow(
                                      color: cs.shadow.withValues(
                                        alpha: 0.12,
                                      ),
                                      blurRadius: 4,
                                    ),
                                  ],
                                ),
                                child: Text(
                                  record.sourceType == 'split_frame'
                                      ? Lang.worksThumbBadgePng
                                      : Lang.mergeGifBadge,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: TextStyle(
                                    fontSize: ScreenUtil().setSp(9),
                                    fontWeight: FontWeight.w800,
                                    color: cs.onPrimary,
                                    height: 1,
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                        SizedBox(width: ScreenUtil().setWidth(14)),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: <Widget>[
                              Text(
                                record.fileName,
                                maxLines: 2,
                                overflow: TextOverflow.ellipsis,
                                style: TextStyle(
                                  fontSize: ScreenUtil().setSp(15),
                                  fontWeight: FontWeight.w800,
                                  height: 1.25,
                                  color: cs.onSurface,
                                ),
                              ),
                              SizedBox(height: ScreenUtil().setHeight(8)),
                              Text(
                                '$sourceLabel'
                                ' · '
                                '$sizeLabel'
                                ' · '
                                '${Lang.gifFramesPrefix}'
                                      '${record.frameCount}'
                                      '${Lang.gifFramesSuffix}',
                                maxLines: 2,
                                overflow: TextOverflow.ellipsis,
                                style: TextStyle(
                                  fontSize: ScreenUtil().setSp(12),
                                  height: 1.35,
                                  color: cs.onSurfaceVariant,
                                ),
                              ),
                              SizedBox(height: ScreenUtil().setHeight(6)),
                              Text(
                                timeLabel,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: TextStyle(
                                  fontSize: ScreenUtil().setSp(11),
                                  color: cs.onSurfaceVariant
                                      .withValues(alpha: 0.85),
                                ),
                              ),
                              SizedBox(height: ScreenUtil().setHeight(6)),
                              Row(
                                children: <Widget>[
                                  Icon(
                                    Icons.touch_app_rounded,
                                    size: ScreenUtil().setSp(14),
                                    color: cs.primary,
                                  ),
                                  SizedBox(width: ScreenUtil().setWidth(4)),
                                  Expanded(
                                    child: Text(
                                      Lang.worksTapRowPreview,
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: TextStyle(
                                        fontSize: ScreenUtil().setSp(12),
                                        fontWeight: FontWeight.w700,
                                        color: cs.primary,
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
                  ),
                ),
                Padding(
                  padding: EdgeInsets.only(
                    top: ScreenUtil().setHeight(4),
                    right: ScreenUtil().setWidth(4),
                  ),
                  child: IconButton(
                    onPressed: onDelete,
                    icon: Icon(
                      Icons.delete_outline_rounded,
                      color: cs.onSurfaceVariant,
                      size: ScreenUtil().setSp(22),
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

class _BrokenThumb extends StatelessWidget {
  const _BrokenThumb({
    required this.size,
    required this.cs,
  });

  final double size;
  final ColorScheme cs;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: size,
      height: size,
      child: ColoredBox(
        color: cs.surfaceContainerHighest.withValues(alpha: 0.7),
        child: Icon(
          Icons.broken_image_outlined,
          color: cs.onSurfaceVariant,
          size: ScreenUtil().setSp(32),
        ),
      ),
    );
  }
}

class _DraftWorkCard extends StatelessWidget {
  const _DraftWorkCard({
    required this.draft,
    required this.featureLabel,
    required this.timeLabel,
    required this.onOpen,
    required this.onDelete,
  });

  final DraftRecord draft;
  final String featureLabel;
  final String timeLabel;
  final VoidCallback onOpen;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    final ColorScheme cs = Theme.of(context).colorScheme;
    final String? tp = draft.thumbPath;
    final bool hasThumb =
        tp != null && tp.isNotEmpty && File(tp).existsSync();

    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onOpen,
        borderRadius: BorderRadius.circular(ScreenUtil().radius(20)),
        child: Ink(
          decoration: BoxDecoration(
            color: cs.surface,
            borderRadius: BorderRadius.circular(ScreenUtil().radius(20)),
            border: Border.all(
              color: cs.outlineVariant.withValues(alpha: 0.45),
            ),
            boxShadow: <BoxShadow>[
              BoxShadow(
                color: cs.shadow.withValues(alpha: 0.06),
                blurRadius: 16,
                offset: Offset(0, ScreenUtil().setHeight(4)),
              ),
            ],
          ),
          child: IntrinsicHeight(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: <Widget>[
                Container(
                  width: ScreenUtil().setWidth(5),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.horizontal(
                      left: Radius.circular(ScreenUtil().radius(20)),
                    ),
                    gradient: LinearGradient(
                      colors: <Color>[
                        cs.tertiary,
                        cs.tertiary.withValues(alpha: 0.65),
                      ],
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                    ),
                  ),
                ),
                Expanded(
                  child: Padding(
                    padding: EdgeInsets.fromLTRB(
                      ScreenUtil().setWidth(12),
                      ScreenUtil().setHeight(12),
                      ScreenUtil().setWidth(4),
                      ScreenUtil().setHeight(12),
                    ),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: <Widget>[
                        ClipRRect(
                          borderRadius: BorderRadius.circular(
                            ScreenUtil().radius(16),
                          ),
                          child: hasThumb
                              ? Image.file(
                                  File(tp),
                                  width: ScreenUtil().setWidth(80),
                                  height: ScreenUtil().setWidth(80),
                                  fit: BoxFit.cover,
                                  errorBuilder: (
                                    BuildContext context,
                                    Object err,
                                    StackTrace? st,
                                  ) {
                                    return _DraftPlaceholderBox(
                                      cs: cs,
                                      size: ScreenUtil().setWidth(80),
                                    );
                                  },
                                )
                              : _DraftPlaceholderBox(
                                  cs: cs,
                                  size: ScreenUtil().setWidth(80),
                                ),
                        ),
                        SizedBox(width: ScreenUtil().setWidth(14)),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: <Widget>[
                              Text(
                                draft.title,
                                maxLines: 2,
                                overflow: TextOverflow.ellipsis,
                                style: TextStyle(
                                  fontSize: ScreenUtil().setSp(15),
                                  fontWeight: FontWeight.w800,
                                  height: 1.25,
                                  color: cs.onSurface,
                                ),
                              ),
                              SizedBox(height: ScreenUtil().setHeight(8)),
                              Container(
                                padding: EdgeInsets.symmetric(
                                  horizontal: ScreenUtil().setWidth(8),
                                  vertical: ScreenUtil().setHeight(3),
                                ),
                                decoration: BoxDecoration(
                                  color: cs.tertiaryContainer
                                      .withValues(alpha: 0.55),
                                  borderRadius: BorderRadius.circular(
                                    ScreenUtil().radius(8),
                                  ),
                                ),
                                child: Text(
                                  featureLabel,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: TextStyle(
                                    fontSize: ScreenUtil().setSp(11),
                                    fontWeight: FontWeight.w700,
                                    color: cs.onTertiaryContainer,
                                  ),
                                ),
                              ),
                              SizedBox(height: ScreenUtil().setHeight(6)),
                              Text(
                                '${Lang.worksDraftUpdated} $timeLabel',
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: TextStyle(
                                  fontSize: ScreenUtil().setSp(11),
                                  color: cs.onSurfaceVariant
                                      .withValues(alpha: 0.85),
                                ),
                              ),
                              SizedBox(height: ScreenUtil().setHeight(6)),
                              Row(
                                children: <Widget>[
                                  Icon(
                                    Icons.open_in_new_rounded,
                                    size: ScreenUtil().setSp(14),
                                    color: cs.primary,
                                  ),
                                  SizedBox(width: ScreenUtil().setWidth(4)),
                                  Expanded(
                                    child: Text(
                                      Lang.worksTapRowContinue,
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: TextStyle(
                                        fontSize: ScreenUtil().setSp(12),
                                        fontWeight: FontWeight.w700,
                                        color: cs.primary,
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
                  ),
                ),
                Padding(
                  padding: EdgeInsets.only(
                    top: ScreenUtil().setHeight(4),
                    right: ScreenUtil().setWidth(4),
                  ),
                  child: IconButton(
                    onPressed: onDelete,
                    icon: Icon(
                      Icons.delete_outline_rounded,
                      color: cs.onSurfaceVariant,
                      size: ScreenUtil().setSp(22),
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

class _DraftPlaceholderBox extends StatelessWidget {
  const _DraftPlaceholderBox({
    required this.cs,
    required this.size,
  });

  final ColorScheme cs;
  final double size;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      alignment: Alignment.center,
      color: cs.tertiaryContainer.withValues(alpha: 0.35),
      child: Icon(
        Icons.layers_outlined,
        color: cs.tertiary,
        size: ScreenUtil().setSp(30),
      ),
    );
  }
}

class _EmptyState extends StatelessWidget {
  const _EmptyState({
    required this.icon,
    required this.title,
    required this.subtitle,
  });

  final IconData icon;
  final String title;
  final String subtitle;

  @override
  Widget build(BuildContext context) {
    final ColorScheme cs = Theme.of(context).colorScheme;

    return Center(
      child: Padding(
        padding: EdgeInsets.symmetric(horizontal: ScreenUtil().setWidth(36)),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: <Widget>[
            Container(
              width: ScreenUtil().setWidth(104),
              height: ScreenUtil().setWidth(104),
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: LinearGradient(
                  colors: <Color>[
                    AppTheme.primaryTeal.withValues(alpha: 0.18),
                    AppTheme.accentMint.withValues(alpha: 0.1),
                  ],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
              ),
              child: Icon(
                icon,
                size: ScreenUtil().setSp(46),
                color: AppTheme.primaryTeal,
              ),
            ),
            SizedBox(height: ScreenUtil().setHeight(22)),
            Text(
              title,
              textAlign: TextAlign.center,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                fontSize: ScreenUtil().setSp(18),
                fontWeight: FontWeight.w800,
                color: cs.onSurface,
              ),
            ),
            SizedBox(height: ScreenUtil().setHeight(10)),
            Text(
              subtitle,
              textAlign: TextAlign.center,
              maxLines: 3,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                fontSize: ScreenUtil().setSp(14),
                height: 1.45,
                color: cs.onSurfaceVariant,
              ),
            ),
            SizedBox(height: ScreenUtil().setHeight(48)),
          ],
        ),
      ),
    );
  }
}
