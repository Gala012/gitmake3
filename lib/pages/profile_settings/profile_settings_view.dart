import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';

import '../../lang/lang.dart';
import 'profile_settings_logic.dart';

class ProfileSettingsView extends GetView<ProfileSettingsLogic> {
  const ProfileSettingsView({super.key});

  String _themeLabel(ThemeMode m) {
    if (m == ThemeMode.light) return Lang.settingsThemeLight;
    if (m == ThemeMode.dark) return Lang.settingsThemeDark;
    return Lang.settingsThemeSystem;
  }

  void _showThemeSheet(BuildContext context) {
    showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      builder: (BuildContext sheetContext) {
        final ColorScheme sheetCs = Theme.of(sheetContext).colorScheme;
        return SafeArea(
          child: Padding(
            padding: EdgeInsets.fromLTRB(
              ScreenUtil().setWidth(20),
              ScreenUtil().setHeight(8),
              ScreenUtil().setWidth(20),
              ScreenUtil().setHeight(20),
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: <Widget>[
                Text(
                  Lang.settingsThemeSheetTitle,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: ScreenUtil().setSp(18),
                    fontWeight: FontWeight.w700,
                  ),
                ),
                SizedBox(height: ScreenUtil().setHeight(8)),
                Obx(
                  () => Column(
                    mainAxisSize: MainAxisSize.min,
                    children: <Widget>[
                      ListTile(
                        title: Text(
                          Lang.settingsThemeSystem,
                          style: TextStyle(fontSize: ScreenUtil().setSp(15)),
                        ),
                        trailing: controller.themeMode.value == ThemeMode.system
                            ? Icon(Icons.check_rounded, color: sheetCs.primary)
                            : null,
                        onTap: () async {
                          await controller.applyTheme(ThemeMode.system);
                          if (sheetContext.mounted) {
                            Navigator.of(sheetContext).pop();
                          }
                        },
                      ),
                      ListTile(
                        title: Text(
                          Lang.settingsThemeLight,
                          style: TextStyle(fontSize: ScreenUtil().setSp(15)),
                        ),
                        trailing: controller.themeMode.value == ThemeMode.light
                            ? Icon(Icons.check_rounded, color: sheetCs.primary)
                            : null,
                        onTap: () async {
                          await controller.applyTheme(ThemeMode.light);
                          if (sheetContext.mounted) {
                            Navigator.of(sheetContext).pop();
                          }
                        },
                      ),
                      ListTile(
                        title: Text(
                          Lang.settingsThemeDark,
                          style: TextStyle(fontSize: ScreenUtil().setSp(15)),
                        ),
                        trailing: controller.themeMode.value == ThemeMode.dark
                            ? Icon(Icons.check_rounded, color: sheetCs.primary)
                            : null,
                        onTap: () async {
                          await controller.applyTheme(ThemeMode.dark);
                          if (sheetContext.mounted) {
                            Navigator.of(sheetContext).pop();
                          }
                        },
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final ColorScheme cs = Theme.of(context).colorScheme;

    return Scaffold(
      appBar: AppBar(
        title: Text(
          Lang.settingsTitle,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: TextStyle(
            fontSize: ScreenUtil().setSp(18),
            fontWeight: FontWeight.w700,
          ),
        ),
      ),
      body: ListView(
        padding: EdgeInsets.all(ScreenUtil().setWidth(16)),
        children: <Widget>[
          Card(
            elevation: 0,
            color: cs.surfaceContainerHighest.withValues(alpha: 0.35),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(ScreenUtil().radius(16)),
            ),
            child: Column(
              children: <Widget>[
                Obx(
                  () => ListTile(
                    title: Text(
                      Lang.settingsTheme,
                      style: TextStyle(fontSize: ScreenUtil().setSp(16)),
                    ),
                    subtitle: Text(
                      _themeLabel(controller.themeMode.value),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(fontSize: ScreenUtil().setSp(13)),
                    ),
                    trailing: Icon(
                      Icons.chevron_right_rounded,
                      color: cs.onSurfaceVariant,
                    ),
                    onTap: () => _showThemeSheet(context),
                  ),
                ),
                const Divider(height: 1),
                Padding(
                  padding: EdgeInsets.fromLTRB(
                    ScreenUtil().setWidth(16),
                    ScreenUtil().setHeight(8),
                    ScreenUtil().setWidth(16),
                    ScreenUtil().setHeight(4),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      Text(
                        Lang.settingsDefaultFps,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: ScreenUtil().setSp(14),
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      Obx(
                        () => Row(
                          children: <Widget>[
                            Expanded(
                              child: Slider(
                                value: controller.maxFps.value
                                    .clamp(5, 20)
                                    .toDouble(),
                                min: 5,
                                max: 20,
                                divisions: 15,
                                label: '${controller.maxFps.value}',
                                onChanged: (double v) {
                                  controller.maxFps.value = v.round();
                                },
                                onChangeEnd: (double v) {
                                  controller.persistMaxFps(v.round());
                                },
                              ),
                            ),
                            SizedBox(
                              width: ScreenUtil().setWidth(36),
                              child: Text(
                                '${controller.maxFps.value}',
                                textAlign: TextAlign.end,
                                style: TextStyle(
                                  fontSize: ScreenUtil().setSp(14),
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
                const Divider(height: 1),
                Padding(
                  padding: EdgeInsets.fromLTRB(
                    ScreenUtil().setWidth(16),
                    ScreenUtil().setHeight(8),
                    ScreenUtil().setWidth(16),
                    ScreenUtil().setHeight(12),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      Text(
                        Lang.settingsDraftRetention,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: ScreenUtil().setSp(14),
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      Text(
                        Lang.settingsDraftRetentionSubtitle,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: ScreenUtil().setSp(12),
                          color: cs.onSurfaceVariant,
                        ),
                      ),
                      Obx(
                        () => Row(
                          children: <Widget>[
                            Expanded(
                              child: Slider(
                                value: controller.draftRetentionDays.value
                                    .clamp(1, 90)
                                    .toDouble(),
                                min: 1,
                                max: 90,
                                divisions: 89,
                                label: '${controller.draftRetentionDays.value}',
                                onChanged: (double v) {
                                  controller.draftRetentionDays.value =
                                      v.round();
                                },
                                onChangeEnd: (double v) {
                                  controller.persistDraftDays(v.round());
                                },
                              ),
                            ),
                            SizedBox(
                              width: ScreenUtil().setWidth(40),
                              child: Text(
                                '${controller.draftRetentionDays.value}',
                                textAlign: TextAlign.end,
                                style: TextStyle(
                                  fontSize: ScreenUtil().setSp(14),
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
