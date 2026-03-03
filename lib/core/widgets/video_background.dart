import 'package:flutter/material.dart';
import 'package:video_player/video_player.dart';
import '../../core/constants/app_colors.dart';

// Maps each sound category to a local asset video.
// To add videos: put them in assets/videos/ and declare in pubspec.yaml
// Free sources: pixabay.com/videos, pexels.com/videos, coverr.co
class VideoBackground extends StatefulWidget {
  final String soundCategory;

  const VideoBackground({super.key, required this.soundCategory});

  @override
  State<VideoBackground> createState() => _VideoBackgroundState();
}

class _VideoBackgroundState extends State<VideoBackground> {
  VideoPlayerController? _controller;
  bool _initialized = false;

  // ── Map category → local asset path ─────────────────────────
  // You need to add these MP4 files yourself.
  // If a video is missing, a gradient fallback is shown instead.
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
    // Reload when category changes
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
      final newController =
          VideoPlayerController.asset(path);
      await newController.initialize();
      newController.setLooping(true);
      newController.setVolume(0);  // Muted — audio comes from audioplayers
      newController.play();

      final old = _controller;
      setState(() {
        _controller = newController;
        _initialized = true;
      });
      old?.dispose();
    } catch (_) {
      // Video file not found — show gradient fallback silently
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
      // ── Gradient fallback when no video ──────────────────────
      return Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: AppColors.soundPalettes[widget.soundCategory] ??
                [AppColors.background, AppColors.surfaceDark],
          ),
        ),
      );
    }

    // ── Video fills the entire screen ─────────────────────────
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