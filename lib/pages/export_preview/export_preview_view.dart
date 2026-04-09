import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';

import '../../db_gif_make3/db_gif_make3_entity.dart';
import '../../lang/lang.dart';

class ExportPreviewView extends StatelessWidget {
  const ExportPreviewView({super.key});

  static String _formatTime(int ms) {
    final DateTime d = DateTime.fromMillisecondsSinceEpoch(ms);
    String two(int v) => v.toString().padLeft(2, '0');
    return '${d.year}-${two(d.month)}-${two(d.day)} ${two(d.hour)}:${two(d.minute)}';
  }

  static void open(ExportRecord r) {
    Get.toNamed<void>('/export/preview', arguments: r);
  }

  @override
  Widget build(BuildContext context) {
    final ColorScheme cs = Theme.of(context).colorScheme;
    final Object? raw = Get.arguments;
    if (raw is! ExportRecord) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        Get.back<void>();
      });
      return Scaffold(
        backgroundColor: cs.surface,
        appBar: AppBar(),
        body: Center(
          child: Padding(
            padding: EdgeInsets.symmetric(horizontal: ScreenUtil().setWidth(32)),
            child: Text(
              Lang.errGeneric,
              textAlign: TextAlign.center,
              maxLines: 3,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                fontSize: ScreenUtil().setSp(15),
                color: cs.onSurfaceVariant,
              ),
            ),
          ),
        ),
      );
    }
    final ExportRecord r = raw;
    final File f = File(r.filePath);
    final bool exists = f.existsSync();

    return Scaffold(
      backgroundColor: cs.surface,
      appBar: AppBar(
        title: Text(
          Lang.exportHistoryPreviewTitle,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: TextStyle(
            fontSize: ScreenUtil().setSp(18),
            fontWeight: FontWeight.w700,
          ),
        ),
      ),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          Padding(
            padding: EdgeInsets.fromLTRB(
              ScreenUtil().setWidth(20),
              ScreenUtil().setHeight(8),
              ScreenUtil().setWidth(20),
              ScreenUtil().setHeight(4),
            ),
            child: Text(
              r.fileName,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                fontSize: ScreenUtil().setSp(17),
                fontWeight: FontWeight.w800,
                color: cs.onSurface,
              ),
            ),
          ),
          Padding(
            padding: EdgeInsets.symmetric(horizontal: ScreenUtil().setWidth(20)),
            child: Wrap(
              spacing: ScreenUtil().setWidth(8),
              runSpacing: ScreenUtil().setHeight(6),
              children: <Widget>[
                _PreviewMetaChip(
                  icon: Icons.category_outlined,
                  label:
                      '${Lang.exportHistorySourceType}: ${r.sourceType}',
                ),
                _PreviewMetaChip(
                  icon: Icons.layers_outlined,
                  label: '${r.frameCount} ${Lang.exportHistoryFrames}',
                ),
                _PreviewMetaChip(
                  icon: Icons.data_usage_outlined,
                  label:
                      '${(r.sizeBytes / 1024).toStringAsFixed(1)} KB',
                ),
                _PreviewMetaChip(
                  icon: Icons.schedule_outlined,
                  label:
                      '${Lang.exportHistoryCreated}: ${_formatTime(r.createdAt)}',
                ),
              ],
            ),
          ),
          SizedBox(height: ScreenUtil().setHeight(12)),
          Expanded(
            child: Padding(
              padding: EdgeInsets.fromLTRB(
                ScreenUtil().setWidth(16),
                0,
                ScreenUtil().setWidth(16),
                ScreenUtil().setHeight(16) +
                    MediaQuery.paddingOf(context).bottom,
              ),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(
                  ScreenUtil().radius(16),
                ),
                child: exists
                    ? ColoredBox(
                        color: cs.surfaceContainerHighest.withValues(
                          alpha: 0.45,
                        ),
                        child: Center(
                          child: Image.file(
                            f,
                            fit: BoxFit.contain,
                            filterQuality: FilterQuality.medium,
                            errorBuilder:
                                (
                                BuildContext context,
                                Object err,
                                StackTrace? st,
                                ) {
                              return Padding(
                                padding: EdgeInsets.all(
                                  ScreenUtil().setWidth(24),
                                ),
                                child: Column(
                                  mainAxisAlignment:
                                      MainAxisAlignment.center,
                                  children: <Widget>[
                                    Icon(
                                      Icons.broken_image_outlined,
                                      size: ScreenUtil().setSp(56),
                                      color: cs.error,
                                    ),
                                    SizedBox(
                                      height:
                                          ScreenUtil().setHeight(12),
                                    ),
                                    Text(
                                      Lang.exportHistoryFileMissing,
                                      textAlign: TextAlign.center,
                                      maxLines: 3,
                                      overflow: TextOverflow.ellipsis,
                                      style: TextStyle(
                                        fontSize:
                                            ScreenUtil().setSp(14),
                                        color: cs.onSurfaceVariant,
                                      ),
                                    ),
                                  ],
                                ),
                              );
                            },
                          ),
                        ),
                      )
                    : Center(
                        child: Padding(
                          padding: EdgeInsets.all(
                            ScreenUtil().setWidth(24),
                          ),
                          child: Text(
                            Lang.exportHistoryFileMissing,
                            textAlign: TextAlign.center,
                            maxLines: 4,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              fontSize: ScreenUtil().setSp(15),
                              color: cs.onSurfaceVariant,
                            ),
                          ),
                        ),
                      ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _PreviewMetaChip extends StatelessWidget {
  const _PreviewMetaChip({
    required this.icon,
    required this.label,
  });

  final IconData icon;
  final String label;

  @override
  Widget build(BuildContext context) {
    final ColorScheme cs = Theme.of(context).colorScheme;

    return Container(
      padding: EdgeInsets.symmetric(
        horizontal: ScreenUtil().setWidth(10),
        vertical: ScreenUtil().setHeight(6),
      ),
      decoration: BoxDecoration(
        color: cs.surfaceContainerHighest.withValues(alpha: 0.75),
        borderRadius: BorderRadius.circular(ScreenUtil().radius(10)),
        border: Border.all(
          color: cs.outlineVariant.withValues(alpha: 0.45),
        ),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          Icon(icon, size: ScreenUtil().setSp(16), color: cs.primary),
          SizedBox(width: ScreenUtil().setWidth(6)),
          Flexible(
            child: Text(
              label,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                fontSize: ScreenUtil().setSp(11),
                fontWeight: FontWeight.w600,
                color: cs.onSurface,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
