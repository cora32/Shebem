import 'package:Shebem/thumbnail_cache.dart';
import 'package:flutter/material.dart';

class IOSSeekbar extends StatefulWidget {
  final int maxTiles;
  final double value;
  final double maxSec;
  final String videoPath;
  final ValueChanged<double>? onChangeStart;
  final ValueChanged<double>? onChanged;
  final ValueChanged<double>? onChangeEnd;

  const IOSSeekbar({
    super.key,
    required this.maxTiles,
    required this.value,
    required this.maxSec,
    required this.videoPath,
    this.onChangeStart,
    this.onChanged,
    this.onChangeEnd,
  });

  @override
  State<IOSSeekbar> createState() => _IOSSeekbarState();
}

class _IOSSeekbarState extends State<IOSSeekbar> {
  final ThumbnailCache _cache = ThumbnailCache();
  bool _isGenerating = false;

  void _initThumbnails() {
    if (widget.maxSec <= 0 ||
        _isGenerating ||
        _cache.getThumbnails().isNotEmpty) {
      return;
    }

    _isGenerating = true;
    _cache.generateThumbnails(
      videoPath: widget.videoPath,
      totalDuration: Duration(seconds: widget.maxSec.toInt()),
      maxTiles: widget.maxTiles,
      onLoadedImage: (image) {
        if (mounted) {
          setState(() {});
        }
      },
    );
  }

  @override
  void initState() {
    super.initState();
    _initThumbnails();
  }

  @override
  void didUpdateWidget(covariant IOSSeekbar oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.maxSec != widget.maxSec ||
        oldWidget.videoPath != widget.videoPath) {
      _initThumbnails();
    }
  }

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final size = MediaQuery.of(context).size;

        return Stack(
          children: [
            CustomPaint(
              size: Size(size.width, 100),
              painter: ThumbnailPainter(
                maxTiles: widget.maxTiles,
                maxSec: widget.maxSec,
                tileMap: Map.from(_cache.getThumbnails()),
              ),
            ),

            SliderTheme(
              data: SliderTheme.of(context).copyWith(
                trackHeight: 2.0,
                trackShape: const RectangularSliderTrackShape(),
                thumbShape: const RoundSliderThumbShape(enabledThumbRadius: 6),
                overlayShape: const RoundSliderOverlayShape(overlayRadius: 12),
              ),
              child: Slider(
                value: widget.value.clamp(
                  0.0,
                  widget.maxSec > 0 ? widget.maxSec : 1.0,
                ),
                min: 0.0,
                max: widget.maxSec > 0 ? widget.maxSec : 1.0,
                onChangeStart: (val) {
                  widget.onChangeStart?.call(val);
                },
                onChanged: (val) {
                  widget.onChanged?.call(val);
                },
                onChangeEnd: (val) {
                  widget.onChangeEnd?.call(val);
                },
              ),
            ),
          ],
        );
      },
    );
  }
}

class ThumbnailPainter extends CustomPainter {
  final Map<int, TileData> tileMap;
  final int maxTiles;
  final double maxSec;
  final Paint _paint = Paint()..isAntiAlias = true;

  ThumbnailPainter({
    required this.tileMap,
    required this.maxTiles,
    required this.maxSec,
  });

  @override
  void paint(Canvas canvas, Size size) {
    if (tileMap.isEmpty || maxSec <= 0) return;

    final tileWidth = size.width / maxTiles;

    for (var i = 0; i < maxTiles; i++) {
      final tile = tileMap.values.elementAtOrNull(i);
      if (tile == null) continue;

      final image = tile.image;

      final src = Rect.fromLTWH(
        0,
        0,
        image.width.toDouble(),
        image.height.toDouble(),
      );

      final dst = Rect.fromLTWH(i * tileWidth, 0, tileWidth, size.height);

      canvas.drawImageRect(image, src, dst, _paint);
    }
  }

  @override
  bool shouldRepaint(covariant ThumbnailPainter oldDelegate) {
    return oldDelegate.tileMap.length != tileMap.length ||
        oldDelegate.maxSec != maxSec;
  }
}
