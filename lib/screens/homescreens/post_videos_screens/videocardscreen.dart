import 'package:contxt/models/video_post_model.dart';
import 'package:contxt/screens/homescreens/post_videos_screens/video_desc_screen.dart';
import 'package:flutter/material.dart';
import 'package:video_player/video_player.dart';

class VideoCard extends StatefulWidget {
  final VdoPostModel video;

  const VideoCard({super.key, required this.video});

  @override
  State<VideoCard> createState() => _VideoCardState();
}

class _VideoCardState extends State<VideoCard> {
  late VideoPlayerController _controller;

  @override
  void initState() {
    super.initState();
    _controller =
        VideoPlayerController.networkUrl(Uri.parse(widget.video.vdoPostUrl))
          ..setLooping(true)
          ..initialize().then((_) {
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
    return Card(
      margin: const EdgeInsets.all(8.0),
      child: Column(
        children: [
          // Video Player Container
          SizedBox(
            width: MediaQuery.of(context).size.width,
            height: 400, // Set a fixed height for the video player
            child: AspectRatio(
              aspectRatio: 9 / 1, // Set the aspect ratio to 9:1
              child: _controller.value.isInitialized
                  ? VideoPlayer(_controller)
                  : const Center(child: CircularProgressIndicator()),
            ),
          ),
          // Details below the video player
          ListTile(
            title: Text(widget.video.uplodrId),
            subtitle: Text(widget.video.vdoPostDesc),
            trailing: IconButton(
              icon: const Icon(Icons.play_arrow),
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) =>
                        VideoPlayerScreen(videoUrl: widget.video.vdoPostUrl),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
