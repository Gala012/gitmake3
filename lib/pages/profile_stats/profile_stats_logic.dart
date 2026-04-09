import 'package:get/get.dart';

import '../../db_gif_make3/db_gif_make3_helper.dart';
import '../../lang/lang.dart';

class SourceStatRow {
  const SourceStatRow({
    required this.sourceType,
    required this.count,
    required this.label,
  });

  final String sourceType;
  final int count;
  final String label;
}

class ProfileStatsLogic extends GetxController {
  final RxInt exportsThisWeek = 0.obs;
  final RxInt exportsTotal = 0.obs;
  final RxInt savedBytes = 0.obs;
  final RxInt totalExportBytes = 0.obs;
  final RxDouble avgCompressionPercent = 0.0.obs;
  final RxInt draftsTotal = 0.obs;
  final RxBool hasCompressionSamples = false.obs;

  final RxList<int> trendCounts = <int>[0, 0, 0, 0, 0, 0, 0].obs;
  final RxList<String> trendLabels = <String>[].obs;

  final RxList<SourceStatRow> sourceBreakdown = <SourceStatRow>[].obs;

  static String sourceTypeLabel(String t) {
    switch (t) {
      case 'video_to_gif':
        return Lang.featureVideoToGif;
      case 'images_to_gif':
        return Lang.featureImagesToGif;
      case 'gif_reverse':
        return Lang.featureGifReverse;
      case 'gif_caption':
        return Lang.exportSourceLegacyGifCaption;
      case 'gif_merge':
        return Lang.featureGifMerge;
      case 'gif_compress':
        return Lang.featureGifCompress;
      case 'split_frame':
        return Lang.featureGifSplit;
      default:
        return t;
    }
  }

  @override
  void onInit() {
    super.onInit();
    reload();
  }

  Future<void> reload() async {
    final Map<String, Object?> m = await DbGifMake3Helper.exportStats();
    exportsThisWeek.value = (m['weekCount'] as int?) ?? 0;
    exportsTotal.value = (m['totalCount'] as int?) ?? 0;
    savedBytes.value = (m['savedBytes'] as int?) ?? 0;
    totalExportBytes.value = (m['totalSizeBytes'] as int?) ?? 0;

    final Object? a = m['avgCompression'];
    if (a is double) {
      avgCompressionPercent.value = a;
    } else if (a is int) {
      avgCompressionPercent.value = a.toDouble();
    } else {
      avgCompressionPercent.value = 0;
    }

    final Object? sc = m['compressionSampleCount'];
    final int n = sc is int ? sc : (sc is num ? sc.toInt() : 0);
    hasCompressionSamples.value = n > 0;

    draftsTotal.value = await DbGifMake3Helper.draftsCount();

    final DateTime today = DateTime.now();
    final DateTime startDay =
        DateTime(today.year, today.month, today.day)
            .subtract(const Duration(days: 6));
    final int startMs = startDay.millisecondsSinceEpoch;

    final List<Map<String, Object?>> daily =
        await DbGifMake3Helper.exportDailyCountsFrom(startMs);
    final Map<String, int> dayMap = <String, int>{};
    for (final Map<String, Object?> r in daily) {
      final String? d = r['d'] as String?;
      if (d == null) {
        continue;
      }
      final Object? c = r['cnt'];
      dayMap[d] = c is int ? c : (c is num ? c.toInt() : 0);
    }

    final List<int> counts = <int>[];
    final List<String> labels = <String>[];
    for (int i = 0; i < 7; i++) {
      final DateTime day = startDay.add(Duration(days: i));
      final String k =
          '${day.year.toString().padLeft(4, '0')}-'
          '${day.month.toString().padLeft(2, '0')}-'
          '${day.day.toString().padLeft(2, '0')}';
      counts.add(dayMap[k] ?? 0);
      labels.add('${day.month}/${day.day}');
    }
    trendCounts.assignAll(counts);
    trendLabels.assignAll(labels);

    final List<Map<String, Object?>> srcRows =
        await DbGifMake3Helper.exportCountsBySourceType();
    final List<SourceStatRow> src = <SourceStatRow>[];
    for (final Map<String, Object?> r in srcRows) {
      final String? st = r['source_type'] as String?;
      if (st == null) {
        continue;
      }
      final Object? c = r['cnt'];
      final int cnt = c is int ? c : (c is num ? c.toInt() : 0);
      src.add(
        SourceStatRow(
          sourceType: st,
          count: cnt,
          label: sourceTypeLabel(st),
        ),
      );
    }
    sourceBreakdown.assignAll(src);
  }
}
