import 'package:audioplayers/audioplayers.dart';
import 'package:contxt/controllers/auth/auth_provider.dart';
import 'package:contxt/controllers/posts/imagepost_provider.dart';
import 'package:contxt/models/audio_post_model.dart';
import 'package:contxt/models/user_model.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:timeago/timeago.dart' as timeago;
import '../../../commonutilities.dart';
import '../../../constant_items.dart';
import '../../../controllers/chatprovider.dart';
import '../comments_screen.dart';

class AudioCard extends ConsumerStatefulWidget {
  final AdoPostModel audioFile;
  final dynamic user;

  const AudioCard({super.key, required this.audioFile, required this.user});

  @override
  ConsumerState<AudioCard> createState() => _AudioCardState();
}

class _AudioCardState extends ConsumerState<AudioCard>
    with SingleTickerProviderStateMixin {
  bool _isPlaying = false;
  late AnimationController _animationController;
  late AudioPlayer _audioPlayer;
  bool _isDisposed = false;
  PlayerState _playerState = PlayerState.stopped;

  @override
  void initState() {
    super.initState();
    adufetch();
  }

  @override
  void dispose() {
    _isDisposed = true;
    _animationController.dispose(); // Dispose of the animation controller
    _audioPlayer.dispose();
    super.dispose();
  }

  void adufetch() async {
    _animationController = AnimationController(
      duration: const Duration(seconds: 30), // Faster rotation
      vsync: this,
    )..repeat();
    _audioPlayer = AudioPlayer();

    _audioPlayer.onPlayerStateChanged.listen((state) {
      if (!_isDisposed) {
        setState(() {
          _playerState = state; // Update the current state

          if (state == PlayerState.completed) {
            _isPlaying = false; // Reset to "Play"
          } else if (state == PlayerState.playing) {
            _isPlaying = true; // Update to "Pause"
          } else if (state == PlayerState.paused) {
            _isPlaying = false; // Update to "Play"
          } else if (state == PlayerState.stopped) {
            _isPlaying = false; // Update to "Play"
          }
        });
      }
    });

    //   _audioPlayer.((msg) {
    //   if (!mounted) return;
    //   ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Error playing audio: $msg')));
    //   setState(() {
    //     _isPlaying = false; // Ensure button is in correct state
    //     _playerState = PlayerState.stopped; // Update player state
    //   });
    // });
  }

  void _togglePlayback(String audioUrl) async {
    try {
      if (audioUrl.isEmpty) {
        showSnackBar(context: context, content: "Audio URL is not valid!");
        return;
      }

      Uri uri = Uri.parse(audioUrl);
      String encodedUrl = uri.toString();

      if (_isPlaying) {
        await _audioPlayer.pause();
      } else {
        await _audioPlayer.play(UrlSource(encodedUrl));
      }
    } catch (e) {
      if (!mounted) return;
      showSnackBar(context: context, content: "Unable to play audio!!!");
      if (!_isDisposed) {
        setState(() {
          _isPlaying = false; // Ensure button is in correct state
          _playerState = PlayerState.stopped; // Update player state
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      color: const Color.fromARGB(0, 255, 254, 254),
      child: Center(
        child: Stack(
          alignment: Alignment.center,
          children: [
            // Rotating disc animation
            AnimatedBuilder(
              animation: _animationController,
              builder: (context, child) {
                return Transform.rotate(
                  angle: !_isPlaying
                      ? 0
                      : _animationController.value *
                          2 *
                          3.14159, // Full rotation
                  child: Container(
                    width: MediaQuery.of(context).size.height * 0.9,
                    height: MediaQuery.of(context).size.width * 0.9,
                    decoration: const BoxDecoration(
                      shape: BoxShape.circle,
                      image: DecorationImage(
                        image: AssetImage(
                          'assets/images/music_back_disc.png',
                        ),
                      ),
                    ),
                  ),
                );
              },
            ),
            // Network image in the center
            Positioned(
              child: CircleAvatar(
                radius: MediaQuery.of(context).size.width / 10.5,
                backgroundImage: NetworkImage(
                  widget.audioFile.adoImgUrl,
                ), // Replace with actual image URL
              ),
            ),
            // Play and Pause buttons
            Positioned(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  IconButton(
                    icon: Icon(
                      (!_isPlaying || _playerState == PlayerState.stopped)
                          ? Icons.play_arrow
                          : Icons.pause,
                      size: 40,
                      color: Colors.white,
                    ),
                    onPressed: () =>
                        _togglePlayback(widget.audioFile.adoPostUrl),
                  ),
                ],
              ),
            ),
            Positioned(
              left: 1,
              bottom: 1,
              child: IconButton(
                icon: const Icon(
                  Icons.info_outlined,
                  size: 30,
                  color: Colors.black,
                ),
                onPressed: () async {
                  _showCommentBottomSheet(widget.audioFile, ref);
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  _showCommentBottomSheet(AdoPostModel audiofile, WidgetRef ref) async {
    void onReactionClick(
        BuildContext context, String event, WidgetRef ref) async {
      if (event == "Best" ||
          event == "Good" ||
          event == "Angry" ||
          event == "Reports") {
        final String rctnRes = await ref
            .read(imageRepositoryProvider)
            .likeRdislikePost(widget.audioFile, event, 'Post_Audio',
                widget.audioFile.adoPostId);
        if (!context.mounted) return;
        if (event == 'Reports' && rctnRes == 'Success') {
          !widget.audioFile.reports.contains(widget.user.userId)
              ? showSnackBar(
                  context: context, content: 'You\'ve taken back the report.')
              : showSnackBar(
                  context: context,
                  content:
                      'Thank you for reporting, our team will take necessary actions.');
        } else if (rctnRes.contains('Failure')) {
          showSnackBar(
              context: context,
              content: 'Some error occurred, try again later.');
        }
        Navigator.pop(context);
      } else if (event == 'Suggestion') {
        Navigator.of(context).push(
          MaterialPageRoute(
            builder: (context) => CommentsScreen(
                userData: widget.user,
                postId: widget.audioFile.adoPostId,
                collection: 'Post_Audio'),
          ),
        );
      } else if (event == 'Message') {
        ref
            .read(chatRepositoryProvider)
            .fetchchatdetails(context, ref, widget.audioFile.uplodrId);
      }
    }

    Contxtuser? upldrData = await ref
        .read(authRepositoryProvider)
        .getotherUserData(audiofile.uplodrId);
    bool isdesc =
        audiofile.adoPostDesc.any((string) => string.trim().isNotEmpty);

    if (!mounted) {
      return;
    } else {
      return showModalBottomSheet(
        backgroundColor: const Color.fromARGB(198, 255, 255, 255),
        context: context,
        builder: (context) {
          if (upldrData == null) {
            return const Center(
              child: Text('Details fetch failed, please try later'),
            );
          }
          return Padding(
            padding: const EdgeInsets.symmetric(horizontal: 5.0, vertical: 10),
            child: Column(
              children: [
                Card(
                  child: Column(
                    children: [
                      ListTile(
                        leading: CircleAvatar(
                          radius: 40,
                          backgroundImage: NetworkImage(
                            upldrData.profilePic,
                          ), // Replace with actual image URL
                        ),
                        title: Text(
                          upldrData.usrName,
                          style: const TextStyle(
                              fontSize: 20, fontWeight: FontWeight.bold),
                        ),
                        subtitle: Text(timeago
                            .format(DateTime.parse(audiofile.uploadedTime))),
                      ),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceAround,
                        children: reactions.entries.map((entry) {
                          if (widget.audioFile.uplodrId == widget.user.userId &&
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
                                  if ((widget.audioFile.best
                                              .contains(widget.user.userId) &&
                                          entry.key == 'Best') ||
                                      (widget.audioFile.good
                                              .contains(widget.user.userId) &&
                                          entry.key == 'Good') ||
                                      (widget.audioFile.angry
                                              .contains(widget.user.userId) &&
                                          entry.key == 'Angry') ||
                                      (widget.audioFile.reports
                                              .contains(widget.user.userId) &&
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
                const SizedBox(
                  height: 10,
                ),
                if (isdesc)
                  Container(
                    decoration: BoxDecoration(
                        border: Border.all(
                            color: Colors.black,
                            width: 3.0,
                            style: BorderStyle.solid,
                            strokeAlign: BorderSide.strokeAlignInside)),
                    child: SizedBox(
                      height: 300,
                      width: MediaQuery.of(context).size.width,
                      child: SingleChildScrollView(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 10, vertical: 10),
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: audiofile.adoPostDesc.map((captn) {
                            return Column(
                              mainAxisAlignment: MainAxisAlignment.start,
                              children: [
                                Text(
                                  captn,
                                  style: const TextStyle(
                                      color: Colors.black, fontSize: 18),
                                  softWrap: true,
                                  maxLines: null,
                                  overflow: TextOverflow.visible,
                                ),
                              ],
                            );
                          }).toList(),
                        ),
                      ),
                    ),
                  )
              ],
            ),
          );
        },
      );
    }
  }
}
