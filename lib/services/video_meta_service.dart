import 'dart:io';

import 'package:video_player/video_player.dart';

class VideoMetaService {
  VideoMetaService._();

  static Future<Duration?> videoDuration(String filePath) async {
    final VideoPlayerController c =
        VideoPlayerController.file(File(filePath));
    try {
      await c.initialize();
      return c.value.duration;
    } finally {
      await c.dispose();
    }
  }
}
