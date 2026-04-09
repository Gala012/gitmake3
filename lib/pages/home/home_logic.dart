import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../lang/lang.dart';

class HomeFeatureItem {
  const HomeFeatureItem({
    required this.title,
    required this.icon,
    required this.gradient,
    required this.route,
  });

  final String Function() title;
  final IconData icon;
  final List<Color> gradient;
  final String route;
}

class HomeLogic extends GetxController {
  late final List<HomeFeatureItem> features = <HomeFeatureItem>[
    HomeFeatureItem(
      title: () => Lang.featureVideoToGif,
      icon: Icons.video_library_rounded,
      gradient: const <Color>[Color(0xFF0D9488), Color(0xFF14B8A6)],
      route: '/feature/video_to_gif',
    ),
    HomeFeatureItem(
      title: () => Lang.featureImagesToGif,
      icon: Icons.collections_rounded,
      gradient: const <Color>[Color(0xFF6366F1), Color(0xFF8B5CF6)],
      route: '/feature/images_to_gif',
    ),
    HomeFeatureItem(
      title: () => Lang.featureGifReverse,
      icon: Icons.swap_horiz_rounded,
      gradient: const <Color>[Color(0xFF6366F1), Color(0xFFC026D3)],
      route: '/feature/gif_reverse',
    ),
    HomeFeatureItem(
      title: () => Lang.featureGifSplit,
      icon: Icons.view_week_rounded,
      gradient: const <Color>[Color(0xFF0EA5E9), Color(0xFF06B6D4)],
      route: '/feature/gif_split',
    ),
    HomeFeatureItem(
      title: () => Lang.featureGifCompress,
      icon: Icons.compress_rounded,
      gradient: const <Color>[Color(0xFF10B981), Color(0xFF22C55E)],
      route: '/feature/gif_compress',
    ),
    HomeFeatureItem(
      title: () => Lang.featureGifBeautify,
      icon: Icons.brush_rounded,
      gradient: const <Color>[Color(0xFFA855F7), Color(0xFFD946EF)],
      route: '/feature/gif_beautify',
    ),
    HomeFeatureItem(
      title: () => Lang.featureGifMerge,
      icon: Icons.merge_type_rounded,
      gradient: const <Color>[Color(0xFFF59E0B), Color(0xFFEF4444)],
      route: '/feature/gif_merge',
    ),
  ];

  void openFeature(HomeFeatureItem item) {
    Get.toNamed<void>(item.route);
  }

  HomeFeatureItem get heroFeature => features[0];

  List<HomeFeatureItem> get spotlightFeatures =>
      <HomeFeatureItem>[features[1], features[6]];

  List<HomeFeatureItem> get moreFeatures => <HomeFeatureItem>[
        features[2],
        features[3],
        features[4],
        features[5],
      ];
}
