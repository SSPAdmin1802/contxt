import 'dart:io';
import 'package:audioplayers/audioplayers.dart';
import 'package:contxt/controllers/auth/auth_provider.dart';
import 'package:contxt/controllers/posts/imagepost_provider.dart';
import 'package:contxt/models/audio_post_model.dart';
import 'package:contxt/models/user_model.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:timeago/timeago.dart' as timeago;

class AudioCard extends ConsumerStatefulWidget {
  final AdoPostModel audioFile;

  const AudioCard({super.key, required this.audioFile});

  @override
  ConsumerState<AudioCard> createState() => _AudioCardState();
}

class _AudioCardState extends ConsumerState<AudioCard>
    with SingleTickerProviderStateMixin {
  bool _isPlaying = false;
  late AnimationController _animationController;
  late AudioPlayer _audioPlayer = AudioPlayer();
  late File audiofile;

  @override
  void initState() {
    super.initState();

    adufetch();
  }

  @override
  void dispose() {
    _animationController.dispose(); // Dispose of the animation controller
    _audioPlayer.dispose();
    super.dispose();
  }

  void adufetch() async {
    _animationController = AnimationController(
      duration: const Duration(seconds: 30), // Faster rotation
      vsync: this,
    )..repeat();
    final tempDir = Directory.systemTemp;
    final tempFile = '${tempDir.path}/audiofile.mp3';
    audiofile = await ref
        .read(imageRepositoryProvider)
        .binaryStringToAudioFile(widget.audioFile.adoData, tempFile);
    _audioPlayer = AudioPlayer();
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      color: const Color.fromARGB(255, 255, 254, 254),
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
                    width: MediaQuery.of(context).size.height,
                    height: MediaQuery.of(context).size.width,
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
                radius: MediaQuery.of(context).size.width / 10,
                backgroundImage: NetworkImage(
                  widget.audioFile.adoPostUrl,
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
                      _isPlaying ? Icons.pause : Icons.play_arrow,
                      size: 40,
                      color: Colors.white,
                    ),
                    onPressed: () async {
                      // Start the animation

                      setState(() {
                        _isPlaying
                            ? _audioPlayer.pause()
                            : _audioPlayer.play(DeviceFileSource(audiofile
                                .path)); // Updated to use DeviceFileSource
                        _isPlaying = !_isPlaying;
                      });
                    },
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
                  color: Color.fromARGB(255, 44, 54, 103),
                ),
                onPressed: () async {
                  // Start the animation
                  _showCommentBottomSheet(widget.audioFile);
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _showCommentBottomSheet(AdoPostModel audiofile) async {
    Contxtuser? upldrData = await ref
        .read(authRepositoryProvider)
        .getotherUserData(audiofile.uplodrId);
    if (!mounted) return;
    showModalBottomSheet(
      backgroundColor:const Color.fromARGB(198, 255, 255, 255), 
      context: context,
      builder: (context) {
        if (upldrData == null) {
          return const Center(
            child: Text('Details fetch failed, please try later'),
          );
        }
        return Padding(
          padding: const EdgeInsets.symmetric(horizontal: 5.0,vertical: 10),
          child: Column(
            children: [
              Card(
                child: ListTile(
                  leading: CircleAvatar(
                    radius: 40,
                    backgroundImage: NetworkImage(
                      upldrData.profilePic,
                    ), // Replace with actual image URL
                  ),
                  title: Text(upldrData.usrName),
                  subtitle:  Text(
                      timeago.format(DateTime.parse(audiofile.uploadedTime))),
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
              const SizedBox(
                height: 10,
              ),
              Container(
                decoration: BoxDecoration(
                    border: Border.all(
                        color: Colors.black,
                        width: 3.0,
                        style: BorderStyle.solid,
                        strokeAlign: BorderSide.strokeAlignInside)),
                child: SizedBox(
                  height: 360,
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
