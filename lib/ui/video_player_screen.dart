import 'package:flutter/material.dart';
import 'package:flutter/widgets.dart';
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

  @override
  void initState() {
    super.initState();

    player.open(Media('D:/Main3/1782897697485198.webm'));
  }

  @override
  void dispose() {
    player.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.center,
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      mainAxisSize: MainAxisSize.max,
      children: [
        Expanded(child: Video(controller: controller)),

        ControllsUI(controller: controller),
      ],
    );
  }
}

class ControllsUI extends StatefulWidget {
  final VideoController controller;

  const new({super.key, required this.controller});

  @override
  State<ControllsUI> createState() => _ControllsUIState();
}

class _ControllsUIState extends State<ControllsUI> {
  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        IconButton(
          icon: Icon(Icons.play_arrow),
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
