import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';

import '../../lang/lang.dart';
import 'gif_reverse_logic.dart';

const List<Color> _kReverseHeroGradient = <Color>[
  Color(0xFF4F46E5),
  Color(0xFF7C3AED),
  Color(0xFFC026D3),
];

class GifReverseView extends GetView<GifReverseLogic> {
  const GifReverseView({super.key});

  @override
  Widget build(BuildContext context) {
    final ColorScheme cs = Theme.of(context).colorScheme;

    return Scaffold(
      backgroundColor: cs.surface,
      appBar: AppBar(
        title: Text(
          Lang.featureGifReverse,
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
                      return _EmptyState(onPick: controller.pickGif);
                    }
                    return SingleChildScrollView(
                      padding: EdgeInsets.fromLTRB(
                        ScreenUtil().setWidth(20),
                        ScreenUtil().setHeight(8),
                        ScreenUtil().setWidth(20),
                        ScreenUtil().setHeight(16),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: <Widget>[
                          Row(
                            children: <Widget>[
                              Text(
                                Lang.reverseSectionPreview,
                                style: TextStyle(
                                  fontSize: ScreenUtil().setSp(16),
                                  fontWeight: FontWeight.w800,
                                  color: cs.onSurface,
                                ),
                              ),
                              SizedBox(width: ScreenUtil().setWidth(8)),
                              Obx(
                                () {
                                  final int n = controller.frameCount.value;
                                  if (n <= 0) {
                                    return const SizedBox.shrink();
                                  }
                                  return Container(
                                    padding: EdgeInsets.symmetric(
                                      horizontal: ScreenUtil().setWidth(10),
                                      vertical: ScreenUtil().setHeight(4),
                                    ),
                                    decoration: BoxDecoration(
                                      color: cs.tertiaryContainer.withValues(
                                        alpha: 0.75,
                                      ),
                                      borderRadius: BorderRadius.circular(
                                        ScreenUtil().radius(20),
                                      ),
                                    ),
                                    child: Text(
                                      '${Lang.gifFramesPrefix}'
                                      '$n'
                                      '${Lang.gifFramesSuffix}',
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: TextStyle(
                                        fontSize: ScreenUtil().setSp(12),
                                        fontWeight: FontWeight.w700,
                                        color: cs.onTertiaryContainer,
                                      ),
                                    ),
                                  );
                                },
                              ),
                            ],
                          ),
                          SizedBox(height: ScreenUtil().setHeight(10)),
                          _PreviewCard(filePath: path),
                          SizedBox(height: ScreenUtil().setHeight(16)),
                          Container(
                            padding: EdgeInsets.all(ScreenUtil().setWidth(14)),
                            decoration: BoxDecoration(
                              color: cs.primaryContainer.withValues(
                                alpha: 0.35,
                              ),
                              borderRadius: BorderRadius.circular(
                                ScreenUtil().radius(14),
                              ),
                              border: Border.all(
                                color: cs.outlineVariant.withValues(
                                  alpha: 0.45,
                                ),
                              ),
                            ),
                            child: Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: <Widget>[
                                Icon(
                                  Icons.swap_horiz_rounded,
                                  size: ScreenUtil().setSp(22),
                                  color: cs.primary,
                                ),
                                SizedBox(width: ScreenUtil().setWidth(10)),
                                Expanded(
                                  child: Text(
                                    Lang.reverseCardHint,
                                    maxLines: 4,
                                    overflow: TextOverflow.ellipsis,
                                    style: TextStyle(
                                      fontSize: ScreenUtil().setSp(12),
                                      height: 1.4,
                                      color: cs.onSurface,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                          SizedBox(height: ScreenUtil().setHeight(100)),
                        ],
                      ),
                    );
                  },
                ),
              ),
              Obx(
                () => controller.gifPath.value == null
                    ? const SizedBox.shrink()
                    : _BottomExportBar(
                        onExport: controller.exportReversed,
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
                            Lang.commonProcessing,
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
          colors: _kReverseHeroGradient,
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(ScreenUtil().radius(22)),
        boxShadow: <BoxShadow>[
          BoxShadow(
            color: const Color(0xFF7C3AED).withValues(alpha: 0.35),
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
                  Icons.u_turn_left_rounded,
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
                      Lang.reversePageSubtitle,
                      maxLines: 4,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: ScreenUtil().setSp(14),
                        height: 1.45,
                        color: Colors.white.withValues(alpha: 0.95),
                        fontWeight: FontWeight.w600,
                      ),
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
                color: _kReverseHeroGradient.first,
              ),
              style: FilledButton.styleFrom(
                backgroundColor: Colors.white,
                foregroundColor: _kReverseHeroGradient.first,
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

class _EmptyState extends StatelessWidget {
  const _EmptyState({required this.onPick});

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
                  const Color(0xFF6366F1).withValues(alpha: 0.22),
                  const Color(0xFFC026D3).withValues(alpha: 0.18),
                ],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
            ),
            child: Icon(
              Icons.swap_horiz_rounded,
              size: ScreenUtil().setSp(48),
              color: const Color(0xFF6366F1),
            ),
          ),
          SizedBox(height: ScreenUtil().setHeight(22)),
          Text(
            Lang.reverseEmptyTitle,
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
            Lang.reverseEmptyHint,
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

class _PreviewCard extends StatelessWidget {
  const _PreviewCard({required this.filePath});

  final String filePath;

  @override
  Widget build(BuildContext context) {
    final ColorScheme cs = Theme.of(context).colorScheme;

    return Container(
      width: double.infinity,
      constraints: BoxConstraints(
        maxHeight: ScreenUtil().setHeight(300),
        minHeight: ScreenUtil().setHeight(160),
      ),
      decoration: BoxDecoration(
        color: cs.surfaceContainerHighest.withValues(alpha: 0.5),
        borderRadius: BorderRadius.circular(ScreenUtil().radius(18)),
        border: Border.all(
          color: cs.outlineVariant.withValues(alpha: 0.55),
        ),
      ),
      clipBehavior: Clip.antiAlias,
      child: Center(
        child: Image.file(
          File(filePath),
          fit: BoxFit.contain,
          gaplessPlayback: true,
          filterQuality: FilterQuality.medium,
          errorBuilder:
              (BuildContext context, Object err, StackTrace? st) {
            return Padding(
              padding: EdgeInsets.all(ScreenUtil().setWidth(24)),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: <Widget>[
                  Icon(
                    Icons.broken_image_outlined,
                    size: ScreenUtil().setSp(40),
                    color: cs.error,
                  ),
                  SizedBox(height: ScreenUtil().setHeight(8)),
                  Text(
                    Lang.errDecodeGif,
                    textAlign: TextAlign.center,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: ScreenUtil().setSp(14),
                      color: cs.onSurfaceVariant,
                    ),
                  ),
                ],
              ),
            );
          },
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
                      Lang.reverseExportHint,
                      maxLines: 3,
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
                  Lang.reverseExportCta,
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
