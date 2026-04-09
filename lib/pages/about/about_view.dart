import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';

import '../../lang/lang.dart';
import '../../theme/app_theme.dart';
import 'about_logic.dart';

class AboutView extends GetView<AboutLogic> {
  const AboutView({super.key});

  @override
  Widget build(BuildContext context) {
    final ColorScheme cs = Theme.of(context).colorScheme;
    final TextStyle bodyStyle = TextStyle(
      fontSize: ScreenUtil().setSp(15),
      height: 1.55,
      color: cs.onSurface,
    );

    return Scaffold(
      appBar: AppBar(
        title: Text(
          Lang.aboutPageTitle,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: TextStyle(
            fontSize: ScreenUtil().setSp(18),
            fontWeight: FontWeight.w700,
          ),
        ),
      ),
      body: SingleChildScrollView(
        padding: EdgeInsets.all(ScreenUtil().setWidth(24)),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: <Widget>[
            Container(
              width: ScreenUtil().setWidth(88),
              height: ScreenUtil().setWidth(88),
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: const LinearGradient(
                  colors: <Color>[AppTheme.primaryTeal, AppTheme.accentMint],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                boxShadow: <BoxShadow>[
                  BoxShadow(
                    color: AppTheme.primaryTeal.withValues(alpha: 0.35),
                    blurRadius: 20,
                    offset: const Offset(0, 10),
                  ),
                ],
              ),
              child: Icon(
                Icons.auto_awesome_motion_rounded,
                color: Colors.white,
                size: ScreenUtil().setSp(44),
              ),
            ),
            SizedBox(height: ScreenUtil().setHeight(18)),
            Text(
              Lang.aboutAppNameEn,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                fontSize: ScreenUtil().setSp(22),
                fontWeight: FontWeight.w800,
                color: cs.onSurface,
              ),
            ),
            SizedBox(height: ScreenUtil().setHeight(6)),
            Text(
              Lang.aboutTagline,
              textAlign: TextAlign.center,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                fontSize: ScreenUtil().setSp(14),
                color: cs.onSurfaceVariant,
              ),
            ),
            SizedBox(height: ScreenUtil().setHeight(10)),
            Text(
              '${Lang.aboutVersionLabel} ${Lang.aboutVersionValue}',
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                fontSize: ScreenUtil().setSp(13),
                fontWeight: FontWeight.w600,
                color: cs.primary,
              ),
            ),
            SizedBox(height: ScreenUtil().setHeight(22)),
            Align(
              alignment: Alignment.centerLeft,
              child: Text(Lang.aboutBody, style: bodyStyle),
            ),
          ],
        ),
      ),
    );
  }
}
