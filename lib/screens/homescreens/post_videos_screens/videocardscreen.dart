import 'package:contxt/models/video_post_model.dart';
// import 'package:contxt/screens/homescreens/post_videos_screens/video_desc_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:video_player/video_player.dart';
import 'package:timeago/timeago.dart' as timeago;
import '../../../commonutilities.dart';
import '../../../constant_items.dart';
import '../../../controllers/auth/auth_provider.dart';
import '../../../controllers/chatprovider.dart';
import '../../../controllers/posts/imagepost_provider.dart';
import '../../../models/user_model.dart';
import '../comments_screen.dart';

class VideoCard extends ConsumerStatefulWidget {
  final Contxtuser user;
  final VdoPostModel video;

  const VideoCard({super.key, required this.video, required this.user});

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
  late Contxtuser? userData;

  @override
  void initState() {
    super.initState();
    videoInilize();
  }

  videoInilize() async {
    upldrData = await ref
        .read(authRepositoryProvider)
        .getotherUserData(widget.video.uplodrId);
    userData = widget.user;
    try {
      _videoController =
      VideoPlayerController.networkUrl(Uri.parse(widget.video.vdoPostUrl))
        ..setLooping(true);
      await _videoController!.initialize();
      setState(() {
        _isLoading = false;
      });
    } catch (e) {
      print('Error initializing video: $e');
      // Handle the error appropriately, e.g., show an error message to the user
      setState(() {
        _isLoading = false; // Ensure loading indicator is hidden
      });
    }
  }

  void onReactionClick(
      BuildContext context, String event, WidgetRef ref) async {
    if (event == "Best" ||
        event == "Good" ||
        event == "Angry" ||
        event == "Reports") {
      final String rctnRes = await ref
          .read(imageRepositoryProvider)
          .likeRdislikePost(
              widget.video, event, 'Post_Video', widget.video.vdoPostId);
      if (!context.mounted) return;
      if (event == 'Reports' && rctnRes == 'Success') {
        !widget.video.reports.contains(userData!.userId)
            ? showSnackBar(
                context: context, content: 'You\'ve taken back the report.')
            : showSnackBar(
                context: context,
                content:
                    'Thankyou for reporting, our team will take necessory actions.');
      } else if (rctnRes.contains('Failure')) {
        showSnackBar(
            context: context, content: 'Some eror occurred, try again later.');
      }
    } else if (event == 'Suggestion') {
      Navigator.of(context).push(
        MaterialPageRoute(
          builder: (context) => CommentsScreen(
            userData: userData,
            postId: widget.video.vdoPostId,
            collection: 'Post_Video',
          ),
        ),
      );
    } else if (event == 'Message') {
      ref
          .read(chatRepositoryProvider)
          .fetchchatdetails(context, ref, widget.video.uplodrId);
    }
  }

  @override
  void dispose() {
    _videoController?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return _isLoading
        ? const Center(
            child: CircularProgressIndicator(
              color: Colors.red,
            ),
          )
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
    return (upldrData == null || userData == null)
        ? const Center(child: Text('Detials fetch failed'))
        : Center(
            child: SizedBox(
              height: MediaQuery.of(context).size.height * 0.75,
              child: SingleChildScrollView(
                padding: const EdgeInsets.symmetric(horizontal: 10),
                child: Column(
                  children: [
                    Card(
                      child: Column(
                        children: [
                          ListTile(
                            leading: CircleAvatar(
                              radius: 40,
                              backgroundImage: NetworkImage(
                                upldrData!.profilePic,
                              ), // Replace with actual image URL
                            ),
                            title: Text(upldrData!.usrName),
                            subtitle: Text(timeago.format(
                                DateTime.parse(widget.video.uploadedTime))),
                          ),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceAround,
                            children: reactions.entries.map((entry) {
                              if (widget.video.uplodrId == userData!.userId &&
                                  entry.key == 'Message') {
                                return const SizedBox();
                              } else {
                                return GestureDetector(
                                  onTap: () {
                                    onReactionClick(context, entry.key, ref);
                                  },
                                  child: Column(
                                    children: [
                                      Image.asset(
                                        entry.value,
                                        width: 45,
                                        height: 45,
                                      ),
                                      const SizedBox(
                                        height: 10,
                                      ),
                                      if ((widget.video.best
                                                  .contains(userData!.userId) &&
                                              entry.key == 'Best') ||
                                          (widget.video.good
                                                  .contains(userData!.userId) &&
                                              entry.key == 'Good') ||
                                          (widget.video.angry
                                                  .contains(userData!.userId) &&
                                              entry.key == 'Angry') ||
                                          (widget.video.reports
                                                  .contains(userData!.userId) &&
                                              entry.key == 'Reports'))
                                        Container(
                                          decoration: BoxDecoration(
                                            color: Colors.red,
                                            borderRadius: BorderRadius.circular(
                                                10.0), // Your border radius
                                            // ... other decoration properties
                                          ),
                                          width: 30,
                                          height: 8,
                                        )
                                    ],
                                  ),
                                );
                              }
                            }).toList(),
                          ),
                        ],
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
