import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:gif_make3/pages/about/about_binding.dart';

import 'lang/lang.dart';
import 'db_gif_make3/db_gif_make3_helper.dart';
import '../pages/about/about_view.dart';
import '../pages/export_history/export_history_binding.dart';
import '../pages/export_history/export_history_view.dart';
import '../pages/export_preview/export_preview_binding.dart';
import '../pages/export_preview/export_preview_view.dart';
import '../pages/gif_beautify/gif_beautify_binding.dart';
import '../pages/gif_beautify/gif_beautify_view.dart';
import '../pages/gif_reverse/gif_reverse_binding.dart';
import '../pages/gif_reverse/gif_reverse_view.dart';
import '../pages/gif_compress/gif_compress_binding.dart';
import '../pages/gif_compress/gif_compress_view.dart';
import '../pages/gif_merge/gif_merge_binding.dart';
import '../pages/gif_merge/gif_merge_view.dart';
import '../pages/gif_split/gif_split_binding.dart';
import '../pages/gif_split/gif_split_view.dart';
import '../pages/help/help_binding.dart';
import '../pages/help/help_view.dart';
import '../pages/images_to_gif/images_to_gif_binding.dart';
import '../pages/images_to_gif/images_to_gif_view.dart';
import '../pages/main_shell/main_shell_binding.dart';
import '../pages/main_shell/main_shell_view.dart';
import '../pages/materials/materials_binding.dart';
import '../pages/materials/materials_view.dart';
import '../pages/onboarding/onboarding_binding.dart';
import '../pages/onboarding/onboarding_view.dart';
import '../pages/profile_settings/profile_settings_binding.dart';
import '../pages/profile_settings/profile_settings_view.dart';
import '../pages/profile_stats/profile_stats_binding.dart';
import '../pages/profile_stats/profile_stats_view.dart';
import '../pages/video_to_gif/video_to_gif_binding.dart';
import '../pages/video_to_gif/video_to_gif_view.dart';
import 'services/app_prefs.dart';
import 'theme/app_theme.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await SystemChrome.setPreferredOrientations(<DeviceOrientation>[
    DeviceOrientation.portraitUp,
  ]);
  await DbGifMake3Helper.instance();
  final int draftDays = await AppPrefs.getDraftRetentionDays();
  await DbGifMake3Helper.pruneDraftsOlderThanDays(draftDays);
  final bool onboardingDone = await AppPrefs.isOnboardingDone();
  final ThemeMode themeMode = await AppPrefs.getThemeMode();
  runApp(
    GifMakeApp(
      showOnboarding: !onboardingDone,
      initialThemeMode: themeMode,
    ),
  );
}

class GifMakeApp extends StatelessWidget {
  const GifMakeApp({
    super.key,
    required this.showOnboarding,
    required this.initialThemeMode,
  });

  final bool showOnboarding;
  final ThemeMode initialThemeMode;

  @override
  Widget build(BuildContext context) {
    return ScreenUtilInit(
      designSize: const Size(375, 812),
      minTextAdapt: true,
      splitScreenMode: true,
      builder: (BuildContext context, Widget? child) {
        return GetMaterialApp(
          title: Lang.appName,
          debugShowCheckedModeBanner: false,
          theme: AppTheme.light(),
          darkTheme: AppTheme.dark(),
          themeMode: initialThemeMode,
          initialRoute:
              showOnboarding ? '/onboarding' : '/main',
          getPages: Mouse,
        );
      },
    );
  }
}
List<GetPage<dynamic>> Mouse = [
  GetPage<void>(
    name: '/onboarding',
    page: () => const OnboardingView(),
    binding: OnboardingBinding(),
  ),
  GetPage<void>(
    name: '/main',
    page: () => const MainShellView(),
    binding: MainShellBinding(),
  ),
  GetPage<void>(
    name: '/feature/video_to_gif',
    page: () => const VideoToGifView(),
    binding: VideoToGifBinding(),
  ),
  GetPage<void>(
    name: '/feature/images_to_gif',
    page: () => const ImagesToGifView(),
    binding: ImagesToGifBinding(),
  ),
  GetPage<void>(
    name: '/feature/gif_reverse',
    page: () => const GifReverseView(),
    binding: GifReverseBinding(),
  ),
  GetPage<void>(
    name: '/feature/gif_split',
    page: () => const GifSplitView(),
    binding: GifSplitBinding(),
  ),
  GetPage<void>(
    name: '/feature/gif_compress',
    page: () => const GifCompressView(),
    binding: GifCompressBinding(),
  ),
  GetPage<void>(
    name: '/feature/gif_merge',
    page: () => const GifMergeView(),
    binding: GifMergeBinding(),
  ),
  GetPage<void>(
    name: '/feature/gif_beautify',
    page: () => const GifBeautifyView(),
    binding: GifBeautifyBinding(),
  ),
  GetPage<void>(
    name: '/feature/materials',
    page: () => const MaterialsView(),
    binding: MaterialsBinding(),
  ),
  GetPage<void>(
    name: '/profile/stats',
    page: () => const ProfileStatsView(),
    binding: ProfileStatsBinding(),
  ),
  GetPage<void>(
    name: '/profile/export_history',
    page: () => const ExportHistoryView(),
    binding: ExportHistoryBinding(),
  ),
  GetPage<void>(
    name: '/export/preview',
    page: () => const ExportPreviewView(),
    binding: ExportPreviewBinding(),
  ),
  GetPage<void>(
    name: '/profile/settings',
    page: () => const ProfileSettingsView(),
    binding: ProfileSettingsBinding(),
  ),
  GetPage<void>(
    name: '/profile/help',
    page: () => const HelpView(),
    binding: HelpBinding(),
  ),
  GetPage<void>(
    name: '/profile/about',
    page: () => const AboutView(),
    binding: AboutBinding(),
  ),
];