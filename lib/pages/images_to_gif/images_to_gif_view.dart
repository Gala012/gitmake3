import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';

import '../../lang/lang.dart';
import 'images_to_gif_logic.dart';

const List<Color> _kImagesToGifGradient = <Color>[
  Color(0xFF6366F1),
  Color(0xFF7C3AED),
  Color(0xFFA855F7),
];

class ImagesToGifView extends GetView<ImagesToGifLogic> {
  const ImagesToGifView({super.key});

  @override
  Widget build(BuildContext context) {
    final ColorScheme cs = Theme.of(context).colorScheme;

    return Scaffold(
      backgroundColor: cs.surface,
      appBar: AppBar(
        title: Text(
          Lang.featureImagesToGif,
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
                  child: _IntroCard(
                    onPick: controller.pickImages,
                    imageCount: controller.paths.length,
                  ),
                ),
              ),
              Obx(
                () {
                  if (controller.paths.isEmpty) {
                    return const SizedBox.shrink();
                  }
                  return Padding(
                    padding: EdgeInsets.fromLTRB(
                      ScreenUtil().setWidth(20),
                      ScreenUtil().setHeight(10),
                      ScreenUtil().setWidth(20),
                      ScreenUtil().setHeight(4),
                    ),
                    child: Row(
                      children: <Widget>[
                        Text(
                          Lang.imagesSectionOrder,
                          style: TextStyle(
                            fontSize: ScreenUtil().setSp(16),
                            fontWeight: FontWeight.w800,
                            color: cs.onSurface,
                          ),
                        ),
                        SizedBox(width: ScreenUtil().setWidth(8)),
                        Container(
                          padding: EdgeInsets.symmetric(
                            horizontal: ScreenUtil().setWidth(10),
                            vertical: ScreenUtil().setHeight(4),
                          ),
                          decoration: BoxDecoration(
                            color: cs.primaryContainer.withValues(alpha: 0.65),
                            borderRadius: BorderRadius.circular(
                              ScreenUtil().radius(20),
                            ),
                          ),
                          child: Text(
                            '${controller.paths.length}${Lang.imagesCountUnit}',
                            style: TextStyle(
                              fontSize: ScreenUtil().setSp(12),
                              fontWeight: FontWeight.w700,
                              color: cs.onPrimaryContainer,
                            ),
                          ),
                        ),
                        const Spacer(),
                        TextButton.icon(
                          onPressed: controller.pickImages,
                          icon: Icon(
                            Icons.add_photo_alternate_outlined,
                            size: ScreenUtil().setSp(18),
                          ),
                          label: Text(
                            Lang.imagesAddMore,
                            style: TextStyle(fontSize: ScreenUtil().setSp(14)),
                          ),
                        ),
                      ],
                    ),
                  );
                },
              ),
              Expanded(
                child: Obx(
                  () {
                    if (controller.paths.isEmpty) {
                      return _EmptyState(onPick: controller.pickImages);
                    }
                    return ReorderableListView.builder(
                      padding: EdgeInsets.fromLTRB(
                        ScreenUtil().setWidth(12),
                        ScreenUtil().setHeight(4),
                        ScreenUtil().setWidth(12),
                        ScreenUtil().setHeight(12),
                      ),
                      buildDefaultDragHandles: false,
                      itemCount: controller.paths.length,
                      onReorder: controller.reorder,
                      proxyDecorator: (Widget child, int index, Animation<double> a) {
                        return AnimatedBuilder(
                          animation: a,
                          builder: (BuildContext context, Widget? c) {
                            final double v = Curves.easeOut.transform(a.value);
                            return Transform.scale(
                              scale: 1.0 + 0.03 * v,
                              child: Material(
                                elevation: 8 * v,
                                borderRadius: BorderRadius.circular(
                                  ScreenUtil().radius(18),
                                ),
                                shadowColor:
                                    cs.shadow.withValues(alpha: 0.35),
                                color: Colors.transparent,
                                child: c,
                              ),
                            );
                          },
                          child: child,
                        );
                      },
                      itemBuilder: (BuildContext context, int index) {
                        final String p = controller.paths[index];
                        final String name = p.split('/').last;
                        return _OrderableImageTile(
                          key: ValueKey<String>('$p-$index'),
                          index: index,
                          path: p,
                          name: name,
                          onRemove: () => controller.removeAt(index),
                        );
                      },
                    );
                  },
                ),
              ),
              _BottomTimingBar(
                frameDurationCs: controller.frameDurationCs,
                onExport: controller.exportGif,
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

class _IntroCard extends StatelessWidget {
  const _IntroCard({
    required this.onPick,
    required this.imageCount,
  });

  final VoidCallback onPick;
  final int imageCount;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: EdgeInsets.all(ScreenUtil().setWidth(18)),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: _kImagesToGifGradient,
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(ScreenUtil().radius(22)),
        boxShadow: <BoxShadow>[
          BoxShadow(
            color: const Color(0xFF6366F1).withValues(alpha: 0.35),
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
                  Icons.burst_mode_rounded,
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
                      Lang.imagesPageSubtitle,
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
                          color: Colors.white.withValues(alpha: 0.8),
                        ),
                        SizedBox(width: ScreenUtil().setWidth(6)),
                        Expanded(
                          child: Text(
                            Lang.imagesReorderHint,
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
                Icons.add_photo_alternate_rounded,
                size: ScreenUtil().setSp(22),
                color: const Color(0xFF4F46E5),
              ),
              style: FilledButton.styleFrom(
                backgroundColor: Colors.white,
                foregroundColor: const Color(0xFF4F46E5),
                padding: EdgeInsets.symmetric(
                  vertical: ScreenUtil().setHeight(14)),
                shape: RoundedRectangleBorder(
                  borderRadius:
                      BorderRadius.circular(ScreenUtil().radius(14)),
                ),
              ),
              label: Text(
                imageCount == 0
                    ? Lang.imagesAddPhotos
                    : Lang.imagesAddMore,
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
                  cs.primaryContainer.withValues(alpha: 0.55),
                  cs.tertiaryContainer.withValues(alpha: 0.45),
                ],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              boxShadow: <BoxShadow>[
                BoxShadow(
                  color: cs.primary.withValues(alpha: 0.18),
                  blurRadius: 24,
                  offset: Offset(0, ScreenUtil().setHeight(10)),
                ),
              ],
            ),
            child: Icon(
              Icons.photo_library_outlined,
              size: ScreenUtil().setSp(48),
              color: cs.primary,
            ),
          ),
          SizedBox(height: ScreenUtil().setHeight(22)),
          Text(
            Lang.imagesEmptyTitle,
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
            Lang.imagesEmptyHint,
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
            icon: const Icon(Icons.folder_open_rounded),
            label: Text(
              Lang.commonPickImages,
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

class _OrderableImageTile extends StatelessWidget {
  const _OrderableImageTile({
    super.key,
    required this.index,
    required this.path,
    required this.name,
    required this.onRemove,
  });

  final int index;
  final String path;
  final String name;
  final VoidCallback onRemove;

  @override
  Widget build(BuildContext context) {
    final ColorScheme cs = Theme.of(context).colorScheme;

    return Padding(
      padding: EdgeInsets.only(bottom: ScreenUtil().setHeight(10)),
      child: Material(
        color: cs.surface,
        elevation: 0,
        borderRadius: BorderRadius.circular(ScreenUtil().radius(18)),
        child: DecoratedBox(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(ScreenUtil().radius(18)),
            border: Border.all(
              color: cs.outlineVariant.withValues(alpha: 0.55),
            ),
            color: cs.surfaceContainerHighest.withValues(alpha: 0.35),
          ),
          child: Padding(
            padding: EdgeInsets.symmetric(
              horizontal: ScreenUtil().setWidth(8),
              vertical: ScreenUtil().setHeight(8),
            ),
            child: Row(
              children: <Widget>[
                ReorderableDragStartListener(
                  index: index,
                  child: Padding(
                    padding:
                        EdgeInsets.symmetric(horizontal: ScreenUtil().setWidth(4)),
                    child: Icon(
                      Icons.drag_indicator_rounded,
                      color: cs.onSurfaceVariant,
                      size: ScreenUtil().setSp(26),
                    ),
                  ),
                ),
                Container(
                  width: ScreenUtil().setWidth(28),
                  alignment: Alignment.center,
                  child: Text(
                    '${index + 1}',
                    style: TextStyle(
                      fontSize: ScreenUtil().setSp(14),
                      fontWeight: FontWeight.w800,
                      color: cs.primary,
                    ),
                  ),
                ),
                ClipRRect(
                  borderRadius:
                      BorderRadius.circular(ScreenUtil().radius(12)),
                  child: Image.file(
                    File(path),
                    width: ScreenUtil().setWidth(64),
                    height: ScreenUtil().setWidth(64),
                    fit: BoxFit.cover,
                    errorBuilder:
                        (BuildContext context, Object err, StackTrace? st) {
                      return SizedBox(
                        width: ScreenUtil().setWidth(64),
                        height: ScreenUtil().setWidth(64),
                        child: ColoredBox(
                          color: cs.errorContainer.withValues(alpha: 0.4),
                          child: Icon(
                            Icons.broken_image_outlined,
                            color: cs.error,
                            size: ScreenUtil().setSp(32),
                          ),
                        ),
                      );
                    },
                  ),
                ),
                SizedBox(width: ScreenUtil().setWidth(10)),
                Expanded(
                  child: Text(
                    name,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: ScreenUtil().setSp(14),
                      fontWeight: FontWeight.w600,
                      color: cs.onSurface,
                      height: 1.25,
                    ),
                  ),
                ),
                IconButton(
                  onPressed: onRemove,
                  icon: Icon(
                    Icons.close_rounded,
                    size: ScreenUtil().setSp(22),
                    color: cs.onSurfaceVariant,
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

class _BottomTimingBar extends StatelessWidget {
  const _BottomTimingBar({
    required this.frameDurationCs,
    required this.onExport,
  });

  final RxInt frameDurationCs;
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
                children: <Widget>[
                  Icon(
                    Icons.timer_outlined,
                    size: ScreenUtil().setSp(20),
                    color: cs.primary,
                  ),
                  SizedBox(width: ScreenUtil().setWidth(8)),
                  Text(
                    Lang.imagesSectionTiming,
                    style: TextStyle(
                      fontSize: ScreenUtil().setSp(15),
                      fontWeight: FontWeight.w800,
                      color: cs.onSurface,
                    ),
                  ),
                  const Spacer(),
                  Obx(
                    () {
                      final int csVal = frameDurationCs.value.clamp(2, 50);
                      final int approxMs = csVal * 10;
                      return Container(
                        padding: EdgeInsets.symmetric(
                          horizontal: ScreenUtil().setWidth(12),
                          vertical: ScreenUtil().setHeight(6),
                        ),
                        decoration: BoxDecoration(
                          color: cs.secondaryContainer
                              .withValues(alpha: 0.65),
                          borderRadius: BorderRadius.circular(
                            ScreenUtil().radius(12),
                          ),
                        ),
                        child: Text(
                          '${Lang.imagesApproxPrefix} $approxMs ${Lang.imagesApproxSuffix}',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontSize: ScreenUtil().setSp(13),
                            fontWeight: FontWeight.w700,
                            color: cs.onSecondaryContainer,
                          ),
                        ),
                      );
                    },
                  ),
                ],
              ),
              Text(
                Lang.imagesTimingHint,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontSize: ScreenUtil().setSp(12),
                  color: cs.onSurfaceVariant,
                ),
              ),
              SizedBox(height: ScreenUtil().setHeight(4)),
              Obx(
                () => SliderTheme(
                  data: SliderTheme.of(context).copyWith(
                    activeTrackColor: cs.primary,
                    inactiveTrackColor:
                        cs.surfaceContainerHighest.withValues(alpha: 0.9),
                    thumbColor: cs.primary,
                    overlayColor: cs.primary.withValues(alpha: 0.12),
                  ),
                  child: Slider(
                    value: frameDurationCs.value.toDouble().clamp(2, 50),
                    min: 2,
                    max: 50,
                    divisions: 48,
                    label: '${frameDurationCs.value}',
                    onChanged: (double v) {
                      frameDurationCs.value = v.round();
                    },
                  ),
                ),
              ),
              SizedBox(height: ScreenUtil().setHeight(4)),
              FilledButton(
                onPressed: onExport,
                style: FilledButton.styleFrom(
                  minimumSize: Size(
                    double.infinity,
                    ScreenUtil().setHeight(52),
                  ),
                  backgroundColor: const Color(0xFF6366F1),
                  foregroundColor: Colors.white,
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
