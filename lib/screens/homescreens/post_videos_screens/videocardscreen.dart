import 'package:contxt/models/video_post_model.dart';
// import 'package:contxt/screens/homescreens/post_videos_screens/video_desc_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:video_player/video_player.dart';
import 'package:timeago/timeago.dart' as timeago;
import '../../../controllers/auth/auth_provider.dart';
import '../../../models/user_model.dart';

class VideoCard extends ConsumerStatefulWidget {
  final VdoPostModel video;

  const VideoCard({super.key, required this.video});

  @override
  ConsumerState<VideoCard> createState() => _VideoCardState();
}

class _VideoCardState extends ConsumerState<VideoCard> {
  VideoPlayerController? _videoController;
  double opacity = 0.0;
  bool isInfo = false;
  bool _isPlaying = false;
  bool _isLoading = true;
  late Contxtuser? upldrData;

  @override
  void initState() {
    super.initState();
    videoInilize();
  }

  videoInilize() async {
    upldrData = await ref
        .read(authRepositoryProvider)
        .getotherUserData(widget.video.uplodrId);
    _videoController =
        VideoPlayerController.networkUrl(Uri.parse(widget.video.vdoPostUrl))
          ..setLooping(true)
          ..initialize().then((_) {
            setState(() {
              _isLoading = false;
            });
          });
  }

  @override
  void dispose() {
    _videoController?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return _isLoading
        ? const Center(child: CircularProgressIndicator())
        : Stack(
            children: [
              ColorFiltered(
                colorFilter: ColorFilter.mode(
                    Colors.black.withOpacity(opacity), BlendMode.darken),
                child: _buildVideoDisplay(),
              ),
              if (isInfo) _capDetails(widget.video.vdoPostDesc),
              if (!isInfo)
                Positioned(
                  bottom: 16,
                  left: 16,
                  child: IconButton(
                    icon: const Icon(size: 30, color: Colors.white, Icons.info),
                    onPressed: () {
                      setState(() {
                        opacity = 0.7;
                        isInfo = true;
                      });
                    },
                  ),
                ),
              if (isInfo)
                Positioned(
                  bottom: 16,
                  left: 16,
                  child: TextButton(
                    child: const Text(
                      'Close',
                      style: TextStyle(
                          fontSize: 20,
                          color: Colors.white,
                          fontWeight: FontWeight.bold),
                    ),
                    onPressed: () {
                      setState(() {
                        opacity = 0.0;
                        isInfo = false;
                      });
                    },
                  ),
                ),
            ],
          );
  }

  Widget _capDetails(List vdoDesc) {
    return upldrData == null
        ? const Center(child: Text('Detials fetch failed'))
        : Center(
            child: SizedBox(
              height: MediaQuery.of(context).size.height * 0.75,
              child: SingleChildScrollView(
                padding: const EdgeInsets.symmetric(horizontal: 10),
                child: Column(
                  children: [
                    Card(
                      child: ListTile(
                        leading: CircleAvatar(
                          radius: 40,
                          backgroundImage: NetworkImage(
                            upldrData!.profilePic,
                          ), // Replace with actual image URL
                        ),
                        title: Text(upldrData!.usrName),
                        subtitle: Text(timeago
                            .format(DateTime.parse(widget.video.uploadedTime))),
                        trailing: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            IconButton(
                              icon: const Icon(Icons.share),
                              onPressed: () {
                                // Implement share functionality
                              },
                            ),
                            IconButton(
                              icon: const Icon(Icons.thumb_up),
                              onPressed: () {
                                // Implement like functionality
                              },
                            ),
                            IconButton(
                              icon: const Icon(Icons.question_answer),
                              onPressed: () {
                                // Implement ask functionality
                              },
                            ),
                          ],
                        ),
                      ),
                    ),
                    Column(
                      mainAxisSize: MainAxisSize.min,
                      children: vdoDesc.map((captn) {
                        return Column(
                          mainAxisAlignment: MainAxisAlignment.start,
                          children: [
                            Text(
                              captn,
                              style: const TextStyle(
                                  color: Colors.white, fontSize: 20),
                              softWrap: true,
                              maxLines: null,
                              overflow: TextOverflow.visible,
                            ),
                          ],
                        );
                      }).toList(),
                    ),
                  ],
                ),
              ),
            ),
          );
  }

  Widget _buildVideoDisplay() {
    return ConstrainedBox(
      constraints: BoxConstraints(
          maxHeight: MediaQuery.of(context).size.height,
          maxWidth: MediaQuery.of(context).size.width),
      child: Stack(
        fit: StackFit.loose,
        children: [
          (_videoController != null &&
                  _videoController!.value.size.width >
                      _videoController!.value.size.height)
              ? Transform.rotate(
                  angle: 1.5708,
                  alignment: Alignment.center,
                  child: Transform.scale(
                      scaleX: 1.92,
                      scaleY: 0.6,
                      child: VideoPlayer(_videoController!)),
                )
              : _videoController != null
                  ? VideoPlayer(_videoController!)
                  : Container(),
          if (!isInfo)
            Positioned(
              bottom: 16,
              right: 16,
              child: FloatingActionButton(
                onPressed: () {
                  setState(() {
                    _isPlaying
                        ? _videoController!.pause()
                        : _videoController!.play();
                    _isPlaying = !_isPlaying;
                  });
                },
                child: Icon(_isPlaying ? Icons.pause : Icons.play_arrow),
              ),
            ),
        ],
      ),
    );
  }
}
