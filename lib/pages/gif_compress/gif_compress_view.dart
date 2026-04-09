import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';

import '../../lang/lang.dart';
import '../../theme/app_theme.dart';
import 'gif_compress_logic.dart';

const List<Color> _kCompressHeroGradient = <Color>[
  Color(0xFF0F766E),
  Color(0xFF0D9488),
  Color(0xFF2DD4BF),
];

class GifCompressView extends GetView<GifCompressLogic> {
  const GifCompressView({super.key});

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
          Lang.featureGifCompress,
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
                      return _EmptyCompressState(onPick: controller.pickGif);
                    }
                    return SingleChildScrollView(
                      padding: EdgeInsets.fromLTRB(
                        ScreenUtil().setWidth(20),
                        ScreenUtil().setHeight(8),
                        ScreenUtil().setWidth(20),
                        ScreenUtil().setHeight(8),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: <Widget>[
                          _FileInfoCard(
                            fileLabel: path.split('/').last,
                            sizeFormatted: _formatBytes(
                              controller.originalBytes.value,
                            ),
                          ),
                          SizedBox(height: ScreenUtil().setHeight(20)),
                          Text(
                            Lang.compressSectionTuning,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              fontSize: ScreenUtil().setSp(16),
                              fontWeight: FontWeight.w800,
                              color: cs.onSurface,
                            ),
                          ),
                          SizedBox(height: ScreenUtil().setHeight(12)),
                          _SliderCard(
                            icon: Icons.photo_size_select_small_rounded,
                            title: Lang.compressScale,
                            hint: Lang.compressScaleHint,
                            child: Obx(
                              () => Column(
                                crossAxisAlignment:
                                    CrossAxisAlignment.stretch,
                                children: <Widget>[
                                  Row(
                                    children: <Widget>[
                                      Text(
                                        '${(controller.scale.value * 100).round()}%',
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                        style: TextStyle(
                                          fontSize: ScreenUtil().setSp(13),
                                          fontWeight: FontWeight.w800,
                                          color: cs.primary,
                                        ),
                                      ),
                                    ],
                                  ),
                                  SizedBox(height: ScreenUtil().setHeight(4)),
                                  SliderTheme(
                                    data: SliderTheme.of(context).copyWith(
                                      activeTrackColor: cs.primary,
                                      inactiveTrackColor: cs
                                          .surfaceContainerHighest
                                          .withValues(alpha: 0.9),
                                      thumbColor: cs.primary,
                                      overlayColor:
                                          cs.primary.withValues(alpha: 0.12),
                                    ),
                                    child: Slider(
                                      value: controller.scale.value,
                                      min: 0.25,
                                      max: 1,
                                      divisions: 15,
                                      label:
                                          '${(controller.scale.value * 100).round()}%',
                                      onChanged: (double v) {
                                        controller.scale.value = v;
                                      },
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                          SizedBox(height: ScreenUtil().setHeight(12)),
                          _SliderCard(
                            icon: Icons.video_stable_rounded,
                            title: Lang.compressFrameSkip,
                            hint: Lang.compressSkipHint,
                            child: Obx(
                              () => Column(
                                crossAxisAlignment:
                                    CrossAxisAlignment.stretch,
                                children: <Widget>[
                                  Row(
                                    children: <Widget>[
                                      Container(
                                        padding: EdgeInsets.symmetric(
                                          horizontal:
                                              ScreenUtil().setWidth(10),
                                          vertical:
                                              ScreenUtil().setHeight(4),
                                        ),
                                        decoration: BoxDecoration(
                                          color: cs.secondaryContainer
                                              .withValues(alpha: 0.65),
                                          borderRadius:
                                              BorderRadius.circular(
                                                ScreenUtil().radius(20),
                                              ),
                                        ),
                                        child: Text(
                                          '${Lang.compressSkipChipLabel}'
                                          '${controller.frameSkip.value}',
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis,
                                          style: TextStyle(
                                            fontSize: ScreenUtil().setSp(12),
                                            fontWeight: FontWeight.w700,
                                            color: cs.onSecondaryContainer,
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                  SizedBox(height: ScreenUtil().setHeight(4)),
                                  SliderTheme(
                                    data: SliderTheme.of(context).copyWith(
                                      activeTrackColor: cs.primary,
                                      inactiveTrackColor: cs
                                          .surfaceContainerHighest
                                          .withValues(alpha: 0.9),
                                      thumbColor: cs.primary,
                                      overlayColor:
                                          cs.primary.withValues(alpha: 0.12),
                                    ),
                                    child: Slider(
                                      value: controller.frameSkip.value
                                          .toDouble(),
                                      min: 1,
                                      max: 5,
                                      divisions: 4,
                                      label:
                                          '${controller.frameSkip.value}',
                                      onChanged: (double v) {
                                        controller.frameSkip.value =
                                            v.round();
                                      },
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                          SizedBox(height: ScreenUtil().setHeight(12)),
                          _SliderCard(
                            icon: Icons.palette_rounded,
                            title: Lang.compressColors,
                            hint: Lang.compressColorsHint,
                            child: Obx(
                              () => Column(
                                crossAxisAlignment:
                                    CrossAxisAlignment.stretch,
                                children: <Widget>[
                                  Row(
                                    children: <Widget>[
                                      Text(
                                        '${controller.numColors.value}',
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                        style: TextStyle(
                                          fontSize: ScreenUtil().setSp(13),
                                          fontWeight: FontWeight.w800,
                                          color: cs.primary,
                                        ),
                                      ),
                                    ],
                                  ),
                                  SizedBox(height: ScreenUtil().setHeight(4)),
                                  SliderTheme(
                                    data: SliderTheme.of(context).copyWith(
                                      activeTrackColor: cs.primary,
                                      inactiveTrackColor: cs
                                          .surfaceContainerHighest
                                          .withValues(alpha: 0.9),
                                      thumbColor: cs.primary,
                                      overlayColor:
                                          cs.primary.withValues(alpha: 0.12),
                                    ),
                                    child: Slider(
                                      value: controller.numColors.value
                                          .toDouble(),
                                      min: 32,
                                      max: 256,
                                      divisions: 14,
                                      label:
                                          '${controller.numColors.value}',
                                      onChanged: (double v) {
                                        controller.numColors.value =
                                            v.round().clamp(32, 256);
                                      },
                                    ),
                                  ),
                                ],
                              ),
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
                    : _BottomExportBar(onExport: controller.exportGif),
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
          colors: _kCompressHeroGradient,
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
                  Icons.compress_rounded,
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
                      Lang.compressPageSubtitle,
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
                          Icons.shield_outlined,
                          size: ScreenUtil().setSp(14),
                          color: Colors.white.withValues(alpha: 0.85),
                        ),
                        SizedBox(width: ScreenUtil().setWidth(6)),
                        Expanded(
                          child: Text(
                            Lang.compressCardHint,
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

class _EmptyCompressState extends StatelessWidget {
  const _EmptyCompressState({required this.onPick});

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
              Icons.folder_zip_outlined,
              size: ScreenUtil().setSp(48),
              color: AppTheme.primaryTeal,
            ),
          ),
          SizedBox(height: ScreenUtil().setHeight(22)),
          Text(
            Lang.compressEmptyTitle,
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
            Lang.compressEmptyHint,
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

class _FileInfoCard extends StatelessWidget {
  const _FileInfoCard({
    required this.fileLabel,
    required this.sizeFormatted,
  });

  final String fileLabel;
  final String sizeFormatted;

  @override
  Widget build(BuildContext context) {
    final ColorScheme cs = Theme.of(context).colorScheme;

    return Container(
      width: double.infinity,
      padding: EdgeInsets.all(ScreenUtil().setWidth(16)),
      decoration: BoxDecoration(
        color: cs.surfaceContainerHighest.withValues(alpha: 0.4),
        borderRadius: BorderRadius.circular(ScreenUtil().radius(18)),
        border: Border.all(
          color: cs.outlineVariant.withValues(alpha: 0.55),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Text(
            Lang.compressSectionInfo,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              fontSize: ScreenUtil().setSp(13),
              fontWeight: FontWeight.w700,
              color: cs.primary,
            ),
          ),
          SizedBox(height: ScreenUtil().setHeight(10)),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Icon(
                Icons.insert_drive_file_outlined,
                size: ScreenUtil().setSp(22),
                color: cs.onSurfaceVariant,
              ),
              SizedBox(width: ScreenUtil().setWidth(10)),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Text(
                      fileLabel,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: ScreenUtil().setSp(15),
                        fontWeight: FontWeight.w700,
                        height: 1.25,
                        color: cs.onSurface,
                      ),
                    ),
                    SizedBox(height: ScreenUtil().setHeight(6)),
                    Text(
                      '${Lang.compressOriginalSize}：$sizeFormatted',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: ScreenUtil().setSp(13),
                        color: cs.onSurfaceVariant,
                      ),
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

class _SliderCard extends StatelessWidget {
  const _SliderCard({
    required this.icon,
    required this.title,
    required this.hint,
    required this.child,
  });

  final IconData icon;
  final String title;
  final String hint;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final ColorScheme cs = Theme.of(context).colorScheme;

    return Container(
      width: double.infinity,
      padding: EdgeInsets.fromLTRB(
        ScreenUtil().setWidth(14),
        ScreenUtil().setHeight(14),
        ScreenUtil().setWidth(14),
        ScreenUtil().setHeight(10),
      ),
      decoration: BoxDecoration(
        color: cs.surfaceContainerHighest.withValues(alpha: 0.28),
        borderRadius: BorderRadius.circular(ScreenUtil().radius(16)),
        border: Border.all(
          color: cs.outlineVariant.withValues(alpha: 0.45),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          Row(
            children: <Widget>[
              Icon(icon, size: ScreenUtil().setSp(20), color: cs.primary),
              SizedBox(width: ScreenUtil().setWidth(8)),
              Expanded(
                child: Text(
                  title,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: ScreenUtil().setSp(15),
                    fontWeight: FontWeight.w700,
                    color: cs.onSurface,
                  ),
                ),
              ),
            ],
          ),
          SizedBox(height: ScreenUtil().setHeight(4)),
          Text(
            hint,
            maxLines: 3,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              fontSize: ScreenUtil().setSp(12),
              height: 1.35,
              color: cs.onSurfaceVariant,
            ),
          ),
          child,
        ],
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
                      Lang.compressExportHint,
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
                  Lang.commonExportGif,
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
