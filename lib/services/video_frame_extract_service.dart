import 'dart:typed_data';

import 'package:image/image.dart' as img;
import 'package:video_thumbnail/video_thumbnail.dart';

class VideoFrameExtractService {
  VideoFrameExtractService._();

  static Future<List<img.Image>> extractFrames({
    required String videoPath,
    required int startMs,
    required int endMs,
    required int fps,
    required int maxWidth,
  }) async {
    if (endMs <= startMs || fps < 1) {
      return <img.Image>[];
    }
    final int step = (1000 / fps).round().clamp(1, 1000);
    final List<img.Image> frames = <img.Image>[];
    for (int t = startMs; t < endMs; t += step) {
      final Uint8List? data = await VideoThumbnail.thumbnailData(
        video: videoPath,
        imageFormat: ImageFormat.PNG,
        maxWidth: maxWidth,
        timeMs: t,
        quality: 80,
      );
      if (data == null) continue;
      final img.Image? im = img.decodeImage(data);
      if (im != null) {
        frames.add(im);
      }
    }
    return frames;
  }
}
