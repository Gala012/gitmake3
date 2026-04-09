import 'dart:typed_data';

import 'package:image/image.dart' as img;

class GifCodecService {
  GifCodecService._();

  static List<img.Image> decodeGifAllFrames(Uint8List bytes) {
    final img.GifDecoder d = img.GifDecoder();
    if (d.startDecode(bytes) == null) {
      return <img.Image>[];
    }
    final int n = d.numFrames();
    final List<img.Image> out = <img.Image>[];
    for (int i = 0; i < n; i++) {
      final img.Image? frame = d.decodeFrame(i);
      if (frame != null) {
        out.add(frame);
      }
    }
    return out;
  }

  static Uint8List encodeAnimation(
    List<img.Image> frames, {
    required int durationCs,
    int repeat = 0,
    int samplingFactor = 10,
    int numColors = 256,
    img.QuantizerType quantizer = img.QuantizerType.neural,
    List<int>? durationsCs,
  }) {
    if (frames.isEmpty) {
      return Uint8List(0);
    }
    final img.GifEncoder enc = img.GifEncoder(
      repeat: repeat,
      samplingFactor: samplingFactor,
      numColors: numColors,
      quantizerType: quantizer,
    );
    int d(int i) {
      if (durationsCs != null && i < durationsCs.length) {
        return durationsCs[i].clamp(2, 655);
      }
      return durationCs.clamp(2, 655);
    }

    enc.addFrame(frames.first, duration: d(0));
    for (int i = 1; i < frames.length; i++) {
      enc.addFrame(frames[i], duration: d(i));
    }
    return enc.finish() ?? Uint8List(0);
  }

  static img.Image resizeContain(img.Image src, int maxSide) {
    if (src.width <= maxSide && src.height <= maxSide) return src;
    if (src.width >= src.height) {
      return img.copyResize(src, width: maxSide);
    }
    return img.copyResize(src, height: maxSide);
  }

  static List<img.Image> alignFrameSizes(List<img.Image> frames) {
    if (frames.isEmpty) {
      return frames;
    }
    int mw = 0;
    int mh = 0;
    for (final img.Image f in frames) {
      if (f.width > mw) mw = f.width;
      if (f.height > mh) mh = f.height;
    }
    return frames.map((img.Image f) {
      if (f.width == mw && f.height == mh) {
        return f;
      }
      final img.Image c = img.Image(width: mw, height: mh, numChannels: 4);
      img.fill(c, color: img.ColorRgba8(0, 0, 0, 0));
      img.compositeImage(
        c,
        f,
        dstX: (mw - f.width) ~/ 2,
        dstY: (mh - f.height) ~/ 2,
      );
      return c;
    }).toList();
  }

  static List<img.Image> takeEveryK(List<img.Image> frames, int k) {
    if (k <= 1) return frames;
    final List<img.Image> out = <img.Image>[];
    for (int i = 0; i < frames.length; i += k) {
      out.add(frames[i]);
    }
    return out.isEmpty ? <img.Image>[frames.last] : out;
  }

  static List<img.Image> reverseFrames(List<img.Image> frames) {
    if (frames.length <= 1) {
      return List<img.Image>.from(frames);
    }
    return frames.reversed.toList();
  }
}
