import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter/cupertino.dart';
import 'package:media_kit/media_kit.dart';
import 'package:media_kit_video/media_kit_video.dart';

Future<Uint8List?> getFrameAtPosition({
  required String videoPath,
  required Duration position,
}) async {
  // Create a background player
  final player = Player();
  final controller = VideoController(player);

  try {
    // Open video without auto-playing
    await player.open(Media(videoPath), play: false);

    // Seek to the target position
    await player.seek(position);

    // Give it a brief moment to decode the frame at the seek position
    await Future.delayed(const Duration(milliseconds: 100));

    // Capture the current frame (format: 'image/jpeg', 'image/png', or 'image/webp')
    final Uint8List? imageBytes = await player.screenshot(format: 'image/jpeg');

    return imageBytes;
  } finally {
    player.dispose();
  }
}

Future<ui.Image> decodeUint8ListToUiImage(Uint8List bytes) async {
  final ui.Codec codec = await ui.instantiateImageCodec(bytes);
  final ui.FrameInfo frameInfo = await codec.getNextFrame();
  return frameInfo.image;
}

class TileData {
  final ui.Image image;
  final Duration position;

  TileData({required this.image, required this.position});
}

class ThumbnailCache {
  final Map<int, Uint8List> cache = {};
  final Map<int, TileData> uiImageCache = {};

  Future<void> generateThumbnails({
    required String videoPath,
    required Duration totalDuration,
    required int maxTiles,
    int intervalInSeconds = 2,
    ValueChanged<Uint8List>? onLoaded,
    ValueChanged<TileData>? onLoadedImage,
  }) async {
    final player = Player();
    // 1. VideoController MUST be created so MediaKit initializes the video texture engine
    final _ = VideoController(player);

    await player.open(Media(videoPath), play: false);

    final totalSeconds = totalDuration.inSeconds;
    final step = (totalSeconds / maxTiles).toInt().clamp(
      1,
      totalSeconds > 0 ? totalSeconds : 1,
    );

    for (int second = 0; second < totalSeconds; second += step) {
      print("==> Building cache: $second; totalSeconds: $totalSeconds");
      final position = Duration(seconds: second);
      await player.seek(position);
      await Future.delayed(const Duration(milliseconds: 50));

      final bytes = await player.screenshot(format: 'image/jpeg');
      if (bytes != null) {
        cache[second] = bytes;
        onLoaded?.call(bytes);

        final uiImage = await decodeUint8ListToUiImage(bytes);
        final tileData = TileData(image: uiImage, position: position);
        uiImageCache[second] = tileData;
        onLoadedImage?.call(tileData);
      }
    }

    player.dispose();
  }

  Uint8List? getThumbnailBytes(int second) => cache[second];

  TileData? getThumbnail(int second) => uiImageCache[second];

  Map<int, TileData> getThumbnails() => uiImageCache;
}
