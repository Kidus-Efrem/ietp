import 'package:flutter/material.dart';
import 'package:video_player/video_player.dart';
// import 'package:video';

class StackCameraVideo extends StatefulWidget {
  final int elapsedDays;

  const StackCameraVideo({
    super.key,
    required this.elapsedDays,
  });

  @override
  State<StackCameraVideo> createState() => _StackCameraVideoState();
}

class _StackCameraVideoState extends State<StackCameraVideo> {
  late VideoPlayerController _controller;

  static const int totalGrowthDays = 8;
  static const int videoDurationSeconds = 120;

  @override
  void initState() {
    super.initState();

    _controller =
        VideoPlayerController.asset('assets/videos/fodder_timelapse.mp4')
          ..initialize().then((_) {
            debugPrint("video Initialised");
            final secondsPerDay = videoDurationSeconds / totalGrowthDays;

            final startSecond = (widget.elapsedDays * secondsPerDay)
                .clamp(0, videoDurationSeconds - 2);

            _controller.seekTo(
              Duration(seconds: startSecond.toInt()),
            );

            _controller.setLooping(true);
            _controller.play();

            setState(() {});
          });
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (!_controller.value.isInitialized) {
      return const SizedBox(
        height: 160,
        child: Center(child: CircularProgressIndicator()),
      );
    }

    return ClipRRect(
      borderRadius: BorderRadius.circular(12),
      child: Stack(
        children: [
          AspectRatio(
            aspectRatio: _controller.value.aspectRatio,
            child: VideoPlayer(_controller),
          ),

          // Camera overlay
          Positioned(
            top: 8,
            left: 8,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
              decoration: BoxDecoration(
                color: Colors.black54,
                borderRadius: BorderRadius.circular(8),
              ),
              child: Row(
                children: const [
                  Icon(Icons.videocam, size: 14, color: Colors.red),
                  SizedBox(width: 4),
                  Text(
                    "LIVE",
                    style: TextStyle(color: Colors.white, fontSize: 12),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
