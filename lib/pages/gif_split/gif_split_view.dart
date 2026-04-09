import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';

import '../../lang/lang.dart';
import '../../theme/app_theme.dart';
import 'gif_split_logic.dart';

const List<Color> _kSplitHeroGradient = <Color>[
  Color(0xFF0F766E),
  Color(0xFF0D9488),
  Color(0xFF2DD4BF),
];

class GifSplitView extends GetView<GifSplitLogic> {
  const GifSplitView({super.key});

  @override
  Widget build(BuildContext context) {
    final ColorScheme cs = Theme.of(context).colorScheme;

    return Scaffold(
      backgroundColor: cs.surface,
      appBar: AppBar(
        title: Text(
          Lang.featureGifSplit,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: TextStyle(
            fontSize: ScreenUtil().setSp(18),
            fontWeight: FontWeight.w700,
          ),
        ),
        actions: <Widget>[
          IconButton(
            tooltip: Lang.commonSaveDraft,
            onPressed: controller.saveDraft,
            icon: Icon(
              Icons.bookmark_add_outlined,
              size: ScreenUtil().setSp(24),
            ),
          ),
        ],
      ),
      body: Stack(
        children: <Widget>[
          Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              Obx(
                () => Padding(
                  padding: EdgeInsets.fromLTRB(
                    ScreenUtil().setWidth(16),
                    ScreenUtil().setHeight(6),
                    ScreenUtil().setWidth(16),
                    ScreenUtil().setHeight(4),
                  ),
                  child: _HeroCard(
                    onPick: controller.pickGif,
                    hasGif: controller.gifPath.value != null,
                  ),
                ),
              ),
              Expanded(
                child: Obx(
                  () {
                    final String? path = controller.gifPath.value;
                    if (path == null) {
                      return _EmptySplitState(onPick: controller.pickGif);
                    }
                    if (controller.frames.isEmpty) {
                      if (controller.busy.value) {
                        return const SizedBox.shrink();
                      }
                      return _DecodeFailedState(onRetry: controller.pickGif);
                    }
                    return Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: <Widget>[
                        Padding(
                          padding: EdgeInsets.fromLTRB(
                            ScreenUtil().setWidth(20),
                            ScreenUtil().setHeight(10),
                            ScreenUtil().setWidth(20),
                            ScreenUtil().setHeight(8),
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: <Widget>[
                              Row(
                                children: <Widget>[
                                  Expanded(
                                    child: Text(
                                      Lang.splitSectionGrid,
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: TextStyle(
                                        fontSize: ScreenUtil().setSp(16),
                                        fontWeight: FontWeight.w800,
                                        color: cs.onSurface,
                                      ),
                                    ),
                                  ),
                                  Container(
                                    padding: EdgeInsets.symmetric(
                                      horizontal: ScreenUtil().setWidth(10),
                                      vertical: ScreenUtil().setHeight(4),
                                    ),
                                    decoration: BoxDecoration(
                                      color: cs.primaryContainer.withValues(
                                        alpha: 0.65,
                                      ),
                                      borderRadius: BorderRadius.circular(
                                        ScreenUtil().radius(20),
                                      ),
                                    ),
                                    child: Text(
                                      '${Lang.gifFramesPrefix}'
                                      '${controller.frames.length}'
                                      '${Lang.gifFramesSuffix}',
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: TextStyle(
                                        fontSize: ScreenUtil().setSp(12),
                                        fontWeight: FontWeight.w700,
                                        color: cs.onPrimaryContainer,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                              SizedBox(height: ScreenUtil().setHeight(8)),
                              Row(
                                children: <Widget>[
                                  Obx(
                                    () => Container(
                                      padding: EdgeInsets.symmetric(
                                        horizontal: ScreenUtil().setWidth(10),
                                        vertical: ScreenUtil().setHeight(4),
                                      ),
                                      decoration: BoxDecoration(
                                        color: cs.secondaryContainer
                                            .withValues(alpha: 0.65),
                                        borderRadius: BorderRadius.circular(
                                          ScreenUtil().radius(20),
                                        ),
                                      ),
                                      child: Text(
                                        '${Lang.splitSelectedPrefix}'
                                        '${controller.selected.length}'
                                        '${Lang.splitSelectedSuffix}',
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                        style: TextStyle(
                                          fontSize: ScreenUtil().setSp(12),
                                          fontWeight: FontWeight.w700,
                                          color: cs.onSecondaryContainer,
                                        ),
                                      ),
                                    ),
                                  ),
                                  const Spacer(),
                                  TextButton(
                                    onPressed: controller.selectAllFrames,
                                    child: Text(
                                      Lang.splitSelectAll,
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: TextStyle(
                                        fontSize: ScreenUtil().setSp(13),
                                        fontWeight: FontWeight.w600,
                                      ),
                                    ),
                                  ),
                                  TextButton(
                                    onPressed: controller.clearFrameSelection,
                                    child: Text(
                                      Lang.splitDeselectAll,
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: TextStyle(
                                        fontSize: ScreenUtil().setSp(13),
                                        fontWeight: FontWeight.w600,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                        Expanded(
                          child: GridView.builder(
                            padding: EdgeInsets.fromLTRB(
                              ScreenUtil().setWidth(16),
                              0,
                              ScreenUtil().setWidth(16),
                              ScreenUtil().setHeight(8),
                            ),
                            gridDelegate:
                                SliverGridDelegateWithFixedCrossAxisCount(
                              crossAxisCount: 3,
                              mainAxisSpacing: ScreenUtil().setHeight(10),
                              crossAxisSpacing: ScreenUtil().setWidth(10),
                              childAspectRatio: 1,
                            ),
                            itemCount: controller.frames.length,
                            itemBuilder: (BuildContext context, int index) {
                              return Obx(
                                () {
                                  final bool sel =
                                      controller.selected.contains(index);
                                  return _FrameTile(
                                    index: index,
                                    thumbBytes: controller.thumbs[index],
                                    selected: sel,
                                    onTap: () => controller.toggle(index),
                                  );
                                },
                              );
                            },
                          ),
                        ),
                      ],
                    );
                  },
                ),
              ),
              Obx(
                () =>
                    controller.frames.isEmpty
                    ? const SizedBox.shrink()
                    : _BottomExportBar(
                        onExport: controller.exportSelectedPng,
                      ),
              ),
            ],
          ),
          Obx(
            () => controller.busy.value
                ? ColoredBox(
                    color: cs.scrim.withValues(alpha: 0.45),
                    child: Center(
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: <Widget>[
                          const CircularProgressIndicator(),
                          SizedBox(height: ScreenUtil().setHeight(16)),
                          Text(
                            controller.frames.isEmpty
                                ? Lang.splitDecoding
                                : Lang.commonProcessing,
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              fontSize: ScreenUtil().setSp(15),
                              color: cs.onSurface,
                            ),
                          ),
                        ],
                      ),
                    ),
                  )
                : const SizedBox.shrink(),
          ),
        ],
      ),
    );
  }
}

class _HeroCard extends StatelessWidget {
  const _HeroCard({
    required this.onPick,
    required this.hasGif,
  });

  final VoidCallback onPick;
  final bool hasGif;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: EdgeInsets.all(ScreenUtil().setWidth(18)),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: _kSplitHeroGradient,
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
                  Icons.view_comfy_rounded,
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
                      Lang.splitPageSubtitle,
                      maxLines: 3,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: ScreenUtil().setSp(14),
                        height: 1.45,
                        color: Colors.white.withValues(alpha: 0.95),
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    SizedBox(height: ScreenUtil().setHeight(6)),
                    Row(
                      children: <Widget>[
                        Icon(
                          Icons.touch_app_rounded,
                          size: ScreenUtil().setSp(14),
                          color: Colors.white.withValues(alpha: 0.85),
                        ),
                        SizedBox(width: ScreenUtil().setWidth(6)),
                        Expanded(
                          child: Text(
                            Lang.splitCardHint,
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              fontSize: ScreenUtil().setSp(12),
                              height: 1.35,
                              color: Colors.white.withValues(alpha: 0.82),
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
          SizedBox(height: ScreenUtil().setHeight(16)),
          SizedBox(
            width: double.infinity,
            child: FilledButton.icon(
              onPressed: onPick,
              icon: Icon(
                Icons.gif_box_rounded,
                size: ScreenUtil().setSp(22),
                color: AppTheme.primaryTeal,
              ),
              style: FilledButton.styleFrom(
                backgroundColor: Colors.white,
                foregroundColor: AppTheme.primaryTeal,
                padding: EdgeInsets.symmetric(
                  vertical: ScreenUtil().setHeight(14),
                ),
                shape: RoundedRectangleBorder(
                  borderRadius:
                      BorderRadius.circular(ScreenUtil().radius(14)),
                ),
              ),
              label: Text(
                hasGif ? Lang.commonChangeGif : Lang.commonPickGif,
                style: TextStyle(
                  fontSize: ScreenUtil().setSp(16),
                  fontWeight: FontWeight.w800,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _EmptySplitState extends StatelessWidget {
  const _EmptySplitState({required this.onPick});

  final VoidCallback onPick;

  @override
  Widget build(BuildContext context) {
    final ColorScheme cs = Theme.of(context).colorScheme;

    return SingleChildScrollView(
      padding: EdgeInsets.symmetric(horizontal: ScreenUtil().setWidth(28)),
      child: Column(
        children: <Widget>[
          SizedBox(height: ScreenUtil().setHeight(24)),
          Container(
            width: ScreenUtil().setWidth(108),
            height: ScreenUtil().setWidth(108),
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              gradient: LinearGradient(
                colors: <Color>[
                  AppTheme.primaryTeal.withValues(alpha: 0.22),
                  AppTheme.accentMint.withValues(alpha: 0.18),
                ],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              boxShadow: <BoxShadow>[
                BoxShadow(
                  color: AppTheme.primaryTeal.withValues(alpha: 0.2),
                  blurRadius: 24,
                  offset: Offset(0, ScreenUtil().setHeight(10)),
                ),
              ],
            ),
            child: Icon(
              Icons.animation_rounded,
              size: ScreenUtil().setSp(48),
              color: AppTheme.primaryTeal,
            ),
          ),
          SizedBox(height: ScreenUtil().setHeight(22)),
          Text(
            Lang.splitEmptyTitle,
            textAlign: TextAlign.center,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              fontSize: ScreenUtil().setSp(20),
              fontWeight: FontWeight.w800,
              color: cs.onSurface,
            ),
          ),
          SizedBox(height: ScreenUtil().setHeight(10)),
          Text(
            Lang.splitEmptyHint,
            textAlign: TextAlign.center,
            maxLines: 4,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              fontSize: ScreenUtil().setSp(14),
              height: 1.45,
              color: cs.onSurfaceVariant,
            ),
          ),
          SizedBox(height: ScreenUtil().setHeight(26)),
          OutlinedButton.icon(
            onPressed: onPick,
            icon: Icon(
              Icons.folder_open_rounded,
              size: ScreenUtil().setSp(20),
            ),
            label: Text(
              Lang.commonPickGif,
              style: TextStyle(
                fontSize: ScreenUtil().setSp(15),
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _DecodeFailedState extends StatelessWidget {
  const _DecodeFailedState({required this.onRetry});

  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    final ColorScheme cs = Theme.of(context).colorScheme;

    return Center(
      child: Padding(
        padding: EdgeInsets.symmetric(horizontal: ScreenUtil().setWidth(32)),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            Icon(
              Icons.broken_image_outlined,
              size: ScreenUtil().setSp(48),
              color: cs.error,
            ),
            SizedBox(height: ScreenUtil().setHeight(14)),
            Text(
              Lang.errDecodeGif,
              textAlign: TextAlign.center,
              maxLines: 3,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                fontSize: ScreenUtil().setSp(15),
                height: 1.4,
                color: cs.onSurfaceVariant,
              ),
            ),
            SizedBox(height: ScreenUtil().setHeight(20)),
            FilledButton.icon(
              onPressed: onRetry,
              icon: Icon(Icons.refresh_rounded, size: ScreenUtil().setSp(20)),
              label: Text(
                Lang.commonPickGif,
                style: TextStyle(
                  fontSize: ScreenUtil().setSp(15),
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _FrameTile extends StatelessWidget {
  const _FrameTile({
    required this.index,
    required this.thumbBytes,
    required this.selected,
    required this.onTap,
  });

  final int index;
  final Uint8List thumbBytes;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final ColorScheme cs = Theme.of(context).colorScheme;

    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(ScreenUtil().radius(14)),
        child: Ink(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(ScreenUtil().radius(14)),
            border: Border.all(
              color: selected ? cs.primary : cs.outlineVariant.withValues(
                    alpha: 0.45,
                  ),
              width: selected
                  ? ScreenUtil().setWidth(2.5)
                  : ScreenUtil().setWidth(1),
            ),
            color: cs.surfaceContainerHighest.withValues(alpha: 0.25),
          ),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(ScreenUtil().radius(12)),
            child: Stack(
              fit: StackFit.expand,
              children: <Widget>[
                ColorFiltered(
                  colorFilter: ColorFilter.mode(
                    Colors.black.withValues(alpha: selected ? 0 : 0.22),
                    BlendMode.darken,
                  ),
                  child: Image.memory(
                    thumbBytes,
                    fit: BoxFit.cover,
                    gaplessPlayback: true,
                  ),
                ),
                if (selected)
                  Positioned(
                    top: ScreenUtil().setHeight(6),
                    right: ScreenUtil().setWidth(6),
                    child: Container(
                      width: ScreenUtil().setWidth(22),
                      height: ScreenUtil().setWidth(22),
                      decoration: BoxDecoration(
                        color: cs.primary,
                        shape: BoxShape.circle,
                        boxShadow: <BoxShadow>[
                          BoxShadow(
                            color: cs.shadow.withValues(alpha: 0.2),
                            blurRadius: 4,
                            offset: const Offset(0, 1),
                          ),
                        ],
                      ),
                      child: Icon(
                        Icons.check_rounded,
                        size: ScreenUtil().setSp(14),
                        color: cs.onPrimary,
                      ),
                    ),
                  ),
                Positioned(
                  left: ScreenUtil().setWidth(6),
                  bottom: ScreenUtil().setHeight(6),
                  child: Container(
                    padding: EdgeInsets.symmetric(
                      horizontal: ScreenUtil().setWidth(6),
                      vertical: ScreenUtil().setHeight(2),
                    ),
                    decoration: BoxDecoration(
                      color: Colors.black.withValues(alpha: 0.52),
                      borderRadius: BorderRadius.circular(
                        ScreenUtil().radius(6),
                      ),
                    ),
                    child: Text(
                      '${index + 1}',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: ScreenUtil().setSp(10),
                        fontWeight: FontWeight.w800,
                        color: Colors.white,
                        height: 1.1,
                      ),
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

class _BottomExportBar extends StatelessWidget {
  const _BottomExportBar({required this.onExport});

  final VoidCallback onExport;

  @override
  Widget build(BuildContext context) {
    final ColorScheme cs = Theme.of(context).colorScheme;

    return Material(
      elevation: 12,
      shadowColor: cs.shadow.withValues(alpha: 0.18),
      color: cs.surface,
      surfaceTintColor: cs.surfaceTint,
      child: SafeArea(
        top: false,
        child: Padding(
          padding: EdgeInsets.fromLTRB(
            ScreenUtil().setWidth(20),
            ScreenUtil().setHeight(14),
            ScreenUtil().setWidth(20),
            ScreenUtil().setHeight(12),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Icon(
                    Icons.info_outline_rounded,
                    size: ScreenUtil().setSp(18),
                    color: cs.primary,
                  ),
                  SizedBox(width: ScreenUtil().setWidth(8)),
                  Expanded(
                    child: Text(
                      Lang.splitExportHint,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: ScreenUtil().setSp(12),
                        height: 1.35,
                        color: cs.onSurfaceVariant,
                      ),
                    ),
                  ),
                ],
              ),
              SizedBox(height: ScreenUtil().setHeight(10)),
              FilledButton(
                onPressed: onExport,
                style: FilledButton.styleFrom(
                  minimumSize: Size(
                    double.infinity,
                    ScreenUtil().setHeight(52),
                  ),
                  backgroundColor: cs.primary,
                  foregroundColor: cs.onPrimary,
                  shape: RoundedRectangleBorder(
                    borderRadius:
                        BorderRadius.circular(ScreenUtil().radius(14)),
                  ),
                ),
                child: Text(
                  Lang.commonExportPng,
                  style: TextStyle(
                    fontSize: ScreenUtil().setSp(16),
                    fontWeight: FontWeight.w800,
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
