import 'package:flutter/material.dart';
import 'package:video_player/video_player.dart';
import '../constants/app_colors.dart';

class VideoBackground extends StatefulWidget {
  final String soundCategory;

  // ← NO child parameter here
  const VideoBackground({super.key, required this.soundCategory});

  @override
  State<VideoBackground> createState() => _VideoBackgroundState();
}

class _VideoBackgroundState extends State<VideoBackground> {
  VideoPlayerController? _controller;
  bool _initialized = false;

  static const Map<String, String> _videos = {
    'rain':   'assets/videos/rain.mp4',
    'fire':   'assets/videos/fire.mp4',
    'ocean':  'assets/videos/ocean.mp4',
    'forest': 'assets/videos/forest.mp4',
    'wind':   'assets/videos/wind.mp4',
    'night':  'assets/videos/night.mp4',
    'white':  'assets/videos/white.mp4',
  };

  @override
  void initState() {
    super.initState();
    _loadVideo(widget.soundCategory);
  }

  @override
  void didUpdateWidget(VideoBackground old) {
    super.didUpdateWidget(old);
    if (old.soundCategory != widget.soundCategory) {
      _loadVideo(widget.soundCategory);
    }
  }

  Future<void> _loadVideo(String category) async {
    final path = _videos[category];
    if (path == null) {
      setState(() => _initialized = false);
      return;
    }
    try {
      final next = VideoPlayerController.asset(path);
      await next.initialize();
      next.setLooping(true);
      next.setVolume(0); // muted — audio comes from audioplayers
      next.play();

      final old = _controller;
      setState(() {
        _controller   = next;
        _initialized  = true;
      });
      old?.dispose();
    } catch (_) {
      // Video file missing → show gradient fallback
      setState(() => _initialized = false);
    }
  }

  @override
  void dispose() {
    _controller?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (!_initialized || _controller == null) {
      // Gradient fallback when no video file exists yet
      return Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end:   Alignment.bottomCenter,
            colors: AppColors.soundPalettes[widget.soundCategory] ??
                [AppColors.background, AppColors.surfaceDark],
          ),
        ),
      );
    }

    return SizedBox.expand(
      child: FittedBox(
        fit: BoxFit.cover,
        child: SizedBox(
          width:  _controller!.value.size.width,
          height: _controller!.value.size.height,
          child:  VideoPlayer(_controller!),
        ),
      ),
    );
  }
}