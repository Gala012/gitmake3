import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';

import '../../db_gif_make3/db_gif_make3_entity.dart';
import '../../lang/lang.dart';
import '../export_preview/export_preview_view.dart';
import 'export_history_logic.dart';

class ExportHistoryView extends GetView<ExportHistoryLogic> {
  const ExportHistoryView({super.key});

  static String _formatTime(int ms) {
    final DateTime d = DateTime.fromMillisecondsSinceEpoch(ms);
    String two(int v) => v.toString().padLeft(2, '0');
    return '${d.year}-${two(d.month)}-${two(d.day)} ${two(d.hour)}:${two(d.minute)}';
  }

  static void openPreview(ExportRecord r) {
    ExportPreviewView.open(r);
  }

  @override
  Widget build(BuildContext context) {
    final ColorScheme cs = Theme.of(context).colorScheme;

    return Scaffold(
      appBar: AppBar(
        title: Text(
          Lang.profileExportHistory,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: TextStyle(
            fontSize: ScreenUtil().setSp(18),
            fontWeight: FontWeight.w700,
          ),
        ),
      ),
      body: Obx(
        () {
          if (controller.loading.value && controller.items.isEmpty) {
            return const Center(child: CircularProgressIndicator());
          }
          if (controller.items.isEmpty) {
            return Center(
              child: Padding(
                padding: EdgeInsets.symmetric(
                  horizontal: ScreenUtil().setWidth(32),
                ),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: <Widget>[
                    Icon(
                      Icons.folder_off_outlined,
                      size: ScreenUtil().setSp(64),
                      color: cs.outline,
                    ),
                    SizedBox(height: ScreenUtil().setHeight(16)),
                    Text(
                      Lang.exportHistoryEmpty,
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: ScreenUtil().setSp(18),
                        fontWeight: FontWeight.w700,
                        color: cs.onSurface,
                      ),
                    ),
                    SizedBox(height: ScreenUtil().setHeight(8)),
                    Text(
                      Lang.exportHistoryEmptyHint,
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: ScreenUtil().setSp(14),
                        height: 1.4,
                        color: cs.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
            );
          }
          return RefreshIndicator(
            onRefresh: controller.reload,
            child: ListView.separated(
              physics: const AlwaysScrollableScrollPhysics(),
              padding: EdgeInsets.fromLTRB(
                ScreenUtil().setWidth(16),
                ScreenUtil().setHeight(8),
                ScreenUtil().setWidth(16),
                ScreenUtil().setHeight(24),
              ),
              itemCount: controller.items.length,
              separatorBuilder:
                  (BuildContext context, int index) =>
                  SizedBox(height: ScreenUtil().setHeight(10)),
              itemBuilder: (BuildContext context, int index) {
                final ExportRecord r = controller.items[index];
                final File file = File(r.filePath);
                final bool exists = file.existsSync();
                return Material(
                  color: Colors.transparent,
                  child: InkWell(
                    onTap: () => openPreview(r),
                    borderRadius:
                        BorderRadius.circular(ScreenUtil().radius(16)),
                    child: Ink(
                      decoration: BoxDecoration(
                        borderRadius:
                            BorderRadius.circular(ScreenUtil().radius(16)),
                        border: Border.all(
                          color:
                              cs.outlineVariant.withValues(alpha: 0.55),
                        ),
                        color: cs.surfaceContainerHighest
                            .withValues(alpha: 0.32),
                      ),
                      child: Padding(
                        padding: EdgeInsets.all(ScreenUtil().setWidth(12)),
                        child: Row(
                          children: <Widget>[
                            ClipRRect(
                              borderRadius: BorderRadius.circular(
                                ScreenUtil().radius(12),
                              ),
                              child: exists
                                  ? Image.file(
                                      file,
                                      width: ScreenUtil().setWidth(72),
                                      height: ScreenUtil().setWidth(72),
                                      fit: BoxFit.cover,
                                      errorBuilder:
                                          (BuildContext ctx, Object e,
                                              StackTrace? st) {
                                        return ColoredBox(
                                          color: cs.errorContainer
                                              .withValues(alpha: 0.5),
                                          child: SizedBox(
                                            width:
                                                ScreenUtil().setWidth(72),
                                            height:
                                                ScreenUtil().setWidth(72),
                                            child: Icon(
                                              Icons.broken_image_outlined,
                                              color: cs.error,
                                            ),
                                          ),
                                        );
                                      },
                                    )
                                  : SizedBox(
                                      width: ScreenUtil().setWidth(72),
                                      height: ScreenUtil().setWidth(72),
                                      child: ColoredBox(
                                        color: cs.surfaceContainerHighest,
                                        child: Icon(
                                          Icons.hide_image_outlined,
                                          color: cs.outline,
                                        ),
                                      ),
                                    ),
                            ),
                            SizedBox(width: ScreenUtil().setWidth(12)),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: <Widget>[
                                  Text(
                                    r.fileName,
                                    maxLines: 2,
                                    overflow: TextOverflow.ellipsis,
                                    style: TextStyle(
                                      fontSize: ScreenUtil().setSp(15),
                                      fontWeight: FontWeight.w700,
                                      color: cs.onSurface,
                                      height: 1.25,
                                    ),
                                  ),
                                  SizedBox(height: ScreenUtil().setHeight(6)),
                                  Text(
                                    '${r.sourceType} · ${(r.sizeBytes / 1024).toStringAsFixed(1)} KB · ${_formatTime(r.createdAt)}',
                                    maxLines: 2,
                                    overflow: TextOverflow.ellipsis,
                                    style: TextStyle(
                                      fontSize: ScreenUtil().setSp(12),
                                      height: 1.3,
                                      color: cs.onSurfaceVariant,
                                    ),
                                  ),
                                  SizedBox(height: ScreenUtil().setHeight(6)),
                                  Text(
                                    Lang.exportHistoryTapPreview,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: TextStyle(
                                      fontSize: ScreenUtil().setSp(12),
                                      fontWeight: FontWeight.w600,
                                      color: cs.primary,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            Icon(
                              Icons.zoom_in_rounded,
                              color: cs.primary,
                              size: ScreenUtil().setSp(22),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                );
              },
            ),
          );
        },
      ),
    );
  }
}
