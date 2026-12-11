import 'dart:async';

import 'package:Shebem/ui/ios_seekbar.dart';
import 'package:flutter/material.dart';
import 'package:media_kit/media_kit.dart';
import 'package:media_kit_video/media_kit_video.dart';

class VideoPlayerScreen extends StatefulWidget {
  const VideoPlayerScreen({super.key});

  @override
  State<VideoPlayerScreen> createState() => _VideoPlayerScreenState();
}

class _VideoPlayerScreenState extends State<VideoPlayerScreen> {
  late final Player player = Player();
  late final VideoController controller = VideoController(player);
  final String videoPath = 'D:/Main3/1782897697485198.webm';

  @override
  void initState() {
    super.initState();

    player.open(Media(videoPath));
  }

  @override
  void dispose() {
    player.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.center,
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      mainAxisSize: MainAxisSize.max,
      children: [
        Expanded(child: Video(controller: controller)),

        ControlsUI(controller: controller, videoPath: videoPath),
      ],
    );
  }
}

class ControlsUI extends StatefulWidget {
  final VideoController controller;
  final String videoPath;

  const ControlsUI({
    super.key,
    required this.controller,
    required this.videoPath,
  });

  @override
  State<ControlsUI> createState() => _ControlsUIState();
}

class _ControlsUIState extends State<ControlsUI> {
  late final StreamSubscription<Duration> _positionSub;
  late final StreamSubscription<Duration> _durationSub;

  Duration _position = Duration.zero;
  Duration _duration = Duration.zero;
  bool _isSeeking = false;
  double _seekingValue = 0.0;
  bool _wasPlayingBeforeSeek = false;

  @override
  void initState() {
    super.initState();

    _positionSub = widget.controller.player.stream.position.listen((pos) {
      if (!_isSeeking && mounted) {
        setState(() {
          _position = pos;
        });
      }
    });

    _durationSub = widget.controller.player.stream.duration.listen((dur) {
      if (mounted) {
        setState(() {
          _duration = dur;
        });
      }
    });
  }

  @override
  void dispose() {
    _positionSub.cancel();
    _durationSub.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final double maxSec = _duration.inMilliseconds > 0
        ? _duration.inMilliseconds / 1000.0
        : 0.0;
    final double currentSec = _isSeeking
        ? _seekingValue
        : (_position.inMilliseconds / 1000.0).clamp(
            0.0,
            maxSec > 0 ? maxSec : 1.0,
          );

    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        IOSSeekbar(
          value: currentSec,
          maxSec: maxSec,
          videoPath: widget.videoPath,
          maxTiles: 20,
          onChangeStart: (val) {
            _wasPlayingBeforeSeek = widget.controller.player.state.playing;
            setState(() {
              _isSeeking = true;
              _seekingValue = val;
            });
          },
          onChanged: (val) {
            setState(() {
              _seekingValue = val;
            });
            widget.controller.player.seek(
              Duration(milliseconds: (val * 1000).toInt()),
            );
          },
          onChangeEnd: (val) {
            widget.controller.player
                .seek(Duration(milliseconds: (val * 1000).toInt()))
                .then((_) {
                  if (_wasPlayingBeforeSeek) {
                    widget.controller.player.play();
                  }
                });
            setState(() {
              _isSeeking = false;
            });
          },
        ),
        ControlButtons(controller: widget.controller),
      ],
    );
  }
}

class ControlButtons extends StatefulWidget {
  final VideoController controller;

  const ControlButtons({super.key, required this.controller});

  @override
  State<ControlButtons> createState() => _ControlButtonsState();
}

class _ControlButtonsState extends State<ControlButtons> {
  late final StreamSubscription<bool> _playingSub;
  bool _isPlaying = false;

  @override
  void initState() {
    super.initState();
    _isPlaying = widget.controller.player.state.playing;
    _playingSub = widget.controller.player.stream.playing.listen((playing) {
      if (mounted) {
        setState(() {
          _isPlaying = playing;
        });
      }
    });
  }

  @override
  void dispose() {
    _playingSub.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        IconButton(
          icon: Icon(_isPlaying ? Icons.pause : Icons.play_arrow),
          iconSize: 64.0,
          color: Colors.white,
          onPressed: () {
            widget.controller.player.playOrPause();
          },
        ),
      ],
    );
  }
}
