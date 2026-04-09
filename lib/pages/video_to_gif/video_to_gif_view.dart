import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';

import '../../lang/lang.dart';
import 'video_to_gif_logic.dart';

class VideoToGifView extends GetView<VideoToGifLogic> {
  const VideoToGifView({super.key});

  @override
  Widget build(BuildContext context) {
    final ColorScheme cs = Theme.of(context).colorScheme;

    return Scaffold(
      appBar: AppBar(
        title: Text(
          Lang.featureVideoToGif,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: TextStyle(
            fontSize: ScreenUtil().setSp(18),
            fontWeight: FontWeight.w700,
          ),
        ),
        actions: <Widget>[
          TextButton(
            onPressed: controller.saveDraft,
            child: Text(
              Lang.commonSaveDraft,
              style: TextStyle(fontSize: ScreenUtil().setSp(14)),
            ),
          ),
        ],
      ),
      body: Obx(
        () => controller.busy.value
            ? Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: <Widget>[
                    const CircularProgressIndicator(),
                    SizedBox(height: ScreenUtil().setHeight(16)),
                    Text(
                      Lang.commonProcessing,
                      style: TextStyle(fontSize: ScreenUtil().setSp(15)),
                    ),
                  ],
                ),
              )
            : ListView(
                padding: EdgeInsets.all(ScreenUtil().setWidth(20)),
                children: <Widget>[
                  FilledButton.icon(
                    onPressed: controller.pickVideo,
                    icon: const Icon(Icons.video_library_rounded),
                    label: Text(Lang.commonPickVideo),
                  ),
                  SizedBox(height: ScreenUtil().setHeight(12)),
                  Obx(
                    () => Text(
                      controller.videoPath.value ?? Lang.errNoFile,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: ScreenUtil().setSp(13),
                        color: cs.onSurfaceVariant,
                      ),
                    ),
                  ),
                  SizedBox(height: ScreenUtil().setHeight(20)),
                  Text(
                    Lang.videoTimeRange,
                    style: TextStyle(
                      fontSize: ScreenUtil().setSp(15),
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  Obx(
                    () {
                      final double mx = controller.durationMs.value > 0
                          ? controller.durationMs.value.toDouble()
                          : 1;
                      final double s = controller.startMs.value
                          .toDouble()
                          .clamp(0, mx);
                      final double e =
                          controller.endMs.value.toDouble().clamp(0, mx);
                      return RangeSlider(
                        values: RangeValues(
                          s < e ? s : e,
                          e > s ? e : s,
                        ),
                        min: 0,
                        max: mx,
                        onChanged: (RangeValues v) {
                          controller.startMs.value = v.start.round();
                          controller.endMs.value = v.end.round();
                        },
                      );
                    },
                  ),
                  Obx(
                    () => Text(
                      '${controller.startMs.value} ms — ${controller.endMs.value} ms',
                      style: TextStyle(fontSize: ScreenUtil().setSp(13)),
                    ),
                  ),
                  SizedBox(height: ScreenUtil().setHeight(16)),
                  Text(
                    Lang.videoFps,
                    style: TextStyle(
                      fontSize: ScreenUtil().setSp(15),
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  Obx(
                    () => Row(
                      children: <Widget>[
                        Expanded(
                          child: Slider(
                            value: controller.fps.value.toDouble().clamp(
                                  1,
                                  controller.fpsCap.toDouble(),
                                ),
                            min: 1,
                            max: controller.fpsCap.toDouble(),
                            divisions: controller.fpsCap - 1,
                            label: '${controller.fps.value}',
                            onChanged: (double v) {
                              controller.fps.value = v.round();
                            },
                          ),
                        ),
                        Text('${controller.fps.value}'),
                      ],
                    ),
                  ),
                  Text(
                    Lang.videoMaxWidth,
                    style: TextStyle(
                      fontSize: ScreenUtil().setSp(15),
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  Obx(
                    () => Row(
                      children: <Widget>[
                        Expanded(
                          child: Slider(
                            value: controller.maxWidth.value
                                .toDouble()
                                .clamp(160, 720),
                            min: 160,
                            max: 720,
                            divisions: 14,
                            label: '${controller.maxWidth.value}',
                            onChanged: (double v) {
                              controller.maxWidth.value = v.round();
                            },
                          ),
                        ),
                        Text('${controller.maxWidth.value}px'),
                      ],
                    ),
                  ),
                  Obx(
                    () => SwitchListTile(
                      title: Text(
                        Lang.videoReverse,
                        style: TextStyle(fontSize: ScreenUtil().setSp(15)),
                      ),
                      value: controller.reverse.value,
                      onChanged: (bool v) => controller.reverse.value = v,
                    ),
                  ),
                  SizedBox(height: ScreenUtil().setHeight(24)),
                  FilledButton(
                    onPressed: controller.exportGif,
                    style: FilledButton.styleFrom(
                      minimumSize: Size(
                        double.infinity,
                        ScreenUtil().setHeight(50),
                      ),
                    ),
                    child: Text(Lang.commonExportGif),
                  ),
                ],
              ),
      ),
    );
  }
}
