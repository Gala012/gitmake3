import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';

import '../../lang/lang.dart';
import 'help_logic.dart';

class HelpView extends GetView<HelpLogic> {
  const HelpView({super.key});

  @override
  Widget build(BuildContext context) {
    final ColorScheme cs = Theme.of(context).colorScheme;
    final TextStyle bodyStyle = TextStyle(
      fontSize: ScreenUtil().setSp(15),
      height: 1.55,
      color: cs.onSurface,
    );
    final TextStyle headingStyle = TextStyle(
      fontSize: ScreenUtil().setSp(17),
      fontWeight: FontWeight.w700,
      color: cs.onSurface,
    );

    return Scaffold(
      appBar: AppBar(
        title: Text(
          Lang.helpPageTitle,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: TextStyle(
            fontSize: ScreenUtil().setSp(18),
            fontWeight: FontWeight.w700,
          ),
        ),
      ),
      body: SingleChildScrollView(
        padding: EdgeInsets.all(ScreenUtil().setWidth(20)),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Text(Lang.helpLead, style: bodyStyle),
            SizedBox(height: ScreenUtil().setHeight(22)),
            Text(Lang.helpSection1Title, style: headingStyle),
            SizedBox(height: ScreenUtil().setHeight(10)),
            Text(Lang.helpSection1Body, style: bodyStyle),
            SizedBox(height: ScreenUtil().setHeight(22)),
            Text(Lang.helpSection2Title, style: headingStyle),
            SizedBox(height: ScreenUtil().setHeight(10)),
            Text(Lang.helpSection2Body, style: bodyStyle),
          ],
        ),
      ),
    );
  }
}
