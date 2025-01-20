import 'dart:io';
import 'package:flutter/material.dart';
import 'package:video_player/video_player.dart';

class VideoPlayerWidget extends StatefulWidget {
  final String? videoUrl;
  final File? videoFile;

  const VideoPlayerWidget({super.key, this.videoUrl, this.videoFile});

  @override
  State<VideoPlayerWidget> createState() => _VideoPlayerWidgetState();
}

class _VideoPlayerWidgetState extends State<VideoPlayerWidget> {
  VideoPlayerController? _controller;
  // String? _thumbnailPath;
  bool _isVideoCompleted = false;
  bool? isthumb;

  @override
  void initState() {
    super.initState();
    // _generateThumbnail();
    _initializeVideoPlayer();
  }


  void _initializeVideoPlayer() {
    if (widget.videoFile == null) {
      _controller =
          VideoPlayerController.networkUrl(Uri.parse(widget.videoUrl!));
    } else {
      _controller = VideoPlayerController.file(widget.videoFile!);
    }

    _controller!.initialize().then((_) {
      if (mounted) {
        setState(() {}); // Update UI after initialization
      }
      // _controller!.play();
      _controller!.setLooping(true);
    }).catchError((error) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Error playing the video')),
        );
      }
      // Handle the error here, e.g., display an error message
    });
  }

  @override
  void dispose() {
    _controller?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 200,
      child: AspectRatio(
        aspectRatio: _controller != null && _controller!.value.isInitialized
            ? _controller!.value.aspectRatio
            : 16 / 9, // Default aspect ratio
        child: Stack(
          children: [
            _controller != null && _controller!.value.isInitialized
                ? VideoPlayer(_controller!)
                : const Center(
                    child:
                        CircularProgressIndicator()), // Show loading indicator while initializing
            Positioned(
              // bottom: 10,
              // left: 10,
              // right: 10,
              child: Center(
                child: IconButton(
                  color:const Color.fromARGB(109, 249, 247, 247),
                  icon: Icon(
                    _isVideoCompleted
                        ? Icons.replay
                        : (_controller != null && _controller!.value.isPlaying
                            ? Icons.pause
                            : Icons.play_arrow),
                  ),
                  onPressed: () {
                    setState(() {
                      if (_isVideoCompleted) {
                        _controller!.seekTo(Duration.zero); // Restart the video
                        _controller!.play();
                        _isVideoCompleted = false; // Reset the completion state
                      } else {
                        _controller!.value.isPlaying
                            ? _controller!.pause()
                            : _controller!.play();
                      }
                    });
                  },
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// class CachedVideoPlayerWidget extends StatefulWidget {
//   final String url;

//   CachedVideoPlayerWidget({required this.url});

//   @override
//   _CachedVideoPlayerWidgetState createState() => _CachedVideoPlayerWidgetState();
// }

// class _CachedVideoPlayerWidgetState extends State<CachedVideoPlayerWidget> {
//   CachedVideoPlayerController _controller;

//   @override
//   void initState() {
//     super.initState();
//     _controller = CachedVideoPlayerController.network(
//       widget.url,
//     )..initialize().then((_) {
//         setState(() {});
//       });
//   }

//   @override
//   Widget build(BuildContext context) {
//     return Container(
//       width: MediaQuery.of(context).size.width,
//       height: 400,
//       child: _controller.value.isInitialized
//           ? AspectRatio(
//               aspectRatio: _controller.value.aspectRatio,
//               child: CachedVideoPlayer(_controller),
//             )
//           : Center(
//               child: CircularProgressIndicator(),
//             ),
//     );
//   }

//   @override
//   void dispose() {
//     _controller.dispose();
//     super.dispose();
//   }
// }