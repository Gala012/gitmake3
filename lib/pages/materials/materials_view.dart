import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';

import '../../lang/lang.dart';
import 'materials_logic.dart';

class MaterialsView extends GetView<MaterialsLogic> {
  const MaterialsView({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(
          Lang.featureMaterials,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: TextStyle(
            fontSize: ScreenUtil().setSp(18),
            fontWeight: FontWeight.w700,
          ),
        ),
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: controller.importFiles,
        child: const Icon(Icons.add_rounded),
      ),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          Padding(
            padding: EdgeInsets.all(ScreenUtil().setWidth(16)),
            child: Text(
              Lang.materialsOpenFolder,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                fontSize: ScreenUtil().setSp(13),
                color: Theme.of(context).colorScheme.onSurfaceVariant,
              ),
            ),
          ),
          Expanded(
            child: Obx(
              () {
                if (controller.items.isEmpty) {
                  return Center(
                    child: Text(
                      Lang.materialsEmpty,
                      textAlign: TextAlign.center,
                      style: TextStyle(fontSize: ScreenUtil().setSp(15)),
                    ),
                  );
                }
                return GridView.builder(
                  padding: EdgeInsets.all(ScreenUtil().setWidth(12)),
                  gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 3,
                    mainAxisSpacing: ScreenUtil().setHeight(8),
                    crossAxisSpacing: ScreenUtil().setWidth(8),
                    childAspectRatio: 1,
                  ),
                  itemCount: controller.items.length,
                  itemBuilder: (BuildContext context, int index) {
                    final File f = 
                        controller.items[index] as File;
                    final String low = f.path.toLowerCase();
                    final bool isGif = low.endsWith('.gif');
                    return GestureDetector(
                      onTap: () {
                        if (isGif) controller.openMergeWith(f);
                      },
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(8),
                        child: isGif
                            ? Image.file(
                                f,
                                fit: BoxFit.cover,
                              )
                            : Image.file(
                                f,
                                fit: BoxFit.cover,
                              ),
                      ),
                    );
                  },
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
