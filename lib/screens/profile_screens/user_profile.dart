import 'dart:io';

import 'package:audioplayers/audioplayers.dart';
import 'package:contxt/controllers/auth/auth_controller.dart';
import 'package:contxt/controllers/auth/auth_provider.dart';
import 'package:contxt/models/user_model.dart';
import 'package:contxt/screens/profile_screens/edit_profile.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:video_player/video_player.dart';

class UserProfileScreen extends ConsumerStatefulWidget {
  static const routeName = '/user-profile-screen';
  const UserProfileScreen({super.key, this.srchUser});
  final Contxtuser? srchUser;
  @override
  ConsumerState<UserProfileScreen> createState() => _UserProfileScreenState();
}

class _UserProfileScreenState extends ConsumerState<UserProfileScreen> {
  int _selectedIndex = 0;
  File? edtdprofimg;
  String? edtdBio;
  String? edtdName;
  String? edtdphno;
  bool _isLoading = true;
  final List<List<String>> _content = [];
  late User? curusrid;

  Future<void> _fetchMediaUrls() async {
    try {
      final storage = FirebaseStorage.instance;
      final mediaRefs = await storage.ref('Post/${curusrid!.uid}').listAll();

      final images = <String>[];
      final videos = <String>[];
      final audios = <String>[];

      for (var ref in mediaRefs.items) {
        final url = await ref.getDownloadURL();
        if (ref.name.contains('img_')) {
          images.add(url);
        } else if (ref.name.contains('vid_')) {
          videos.add(url);
        } else if (ref.name.contains('aud_')) {
          audios.add(url);
        }
      }
      setState(() {
        _content.addAll([images, videos, audios]);
        _isLoading = false;
      });
    } catch (e) {
      setState(() {
        _isLoading = false;
      });
      // Handle error
    }
  }

  @override
  void initState() {
    super.initState();
    curusrid = ref.read(authRepositoryProvider).currentUser;
    _fetchMediaUrls();
  }

  getuserdata() {
    final user = ref.watch(authControllerProvider).getUserData();
    return user;
  }

  @override
  Widget build(BuildContext context) {
    //   var user =
    //       widget.srchUser ?? ref.watch(authControllerProvider).getUserData();
    //   if (user == null) {
    //   return const Center(child: CircularProgressIndicator());
    // }

    final size = MediaQuery.of(context).size;
    return FutureBuilder<Contxtuser?>(
      future: widget.srchUser != null
          ? Future.value(widget.srchUser)
          : ref.watch(authControllerProvider).getUserData(),
      builder: (context, usersnap) {
        if (usersnap.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator());
        } else if (usersnap.hasError) {
          return Center(child: Text('Error: ${usersnap.error}'));
        } else if (!usersnap.hasData || usersnap.data == null) {
          return const Center(child: Text('User  not found'));
        }

        final user = usersnap.data!;
        // print('user: $user');
        return Scaffold(
          appBar: AppBar(
            title: const Text('User profile'),
            actions: [
              IconButton(
                onPressed: () => {ref.read(authRepositoryProvider).exitapp()},
                icon: const Icon(Icons.logout),
              ),
              IconButton(
                onPressed: () async {
                  final edtdval = await Navigator.pushNamed(
                      context, EditProfileScreen.routeName,
                      arguments: {
                        'name': user.usrName,
                        'uid': user.userId,
                        'bio': user.bio,
                        'profilePic': user.profilePic,
                        'phno': user.phoneNumber,
                      });
                  if (edtdval != null && edtdval is Map) {
                    setState(() {
                      edtdName = edtdval['username'] ??
                          ''; // Assuming 'username' is returned
                      edtdBio =
                          edtdval['bio'] ?? ''; // Assuming 'bio' is returned
                      edtdphno = edtdval['phonenumber'] ??
                          ''; // Assuming 'phonenumber' is returned
                      edtdprofimg =
                          edtdval['profimg']; // Assuming 'profimg' is returned
                    });
                  }
                },
                icon: const Icon(Icons.edit),
              )
            ],
          ),
          body: Container(
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [
                  Color(0xff60696b),
                  Color(0xffFFFFFF),
                ],
              ),
            ),
            child: LayoutBuilder(
              builder: (BuildContext context, BoxConstraints constraints) {
                return SingleChildScrollView(
                  child: ConstrainedBox(
                    constraints:
                        BoxConstraints(minHeight: constraints.maxHeight),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Row(
                          children: [
                            Expanded(
                              child: Padding(
                                padding: const EdgeInsets.all(16.0),
                                child: Column(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  crossAxisAlignment: CrossAxisAlignment.center,
                                  children: [
                                    _rankStreak('Rank', user.rank.toString()),
                                    const SizedBox(height: 40),
                                    _rankStreak(
                                        'Streak', user.streak.toString()),
                                    const SizedBox(height: 40),
                                    _rankStreak(
                                        'Posts', user.posts.length.toString()),
                                  ],
                                ),
                              ),
                            ),
                            Container(
                              width: size.width * 0.6,
                              height: size.height * 0.4,
                              margin: const EdgeInsets.all(16.0),
                              decoration: BoxDecoration(
                                color: Colors.white.withOpacity(0.7),
                                borderRadius: BorderRadius.circular(10),
                                boxShadow: const [
                                  BoxShadow(
                                    color: Colors.black26,
                                    blurRadius: 8.0,
                                    offset: Offset(0, 4),
                                  ),
                                ],
                              ),
                              child: Stack(
                                alignment: Alignment.center,
                                children: [
                                  Container(
                                    width: size.width * 0.58,
                                    height: size.width * 0.78,
                                    decoration: BoxDecoration(
                                      shape: BoxShape.rectangle,
                                      image: DecorationImage(
                                        image: user.profilePic.isNotEmpty
                                            ? NetworkImage(user.profilePic)
                                            : edtdprofimg != null
                                                ? FileImage(edtdprofimg!)
                                                : const AssetImage(
                                                    'assets/images/sampleprof.jpeg'),
                                        fit: BoxFit.cover,
                                      ),
                                    ),
                                  ),
                                  Positioned(
                                    bottom: 10,
                                    child: Container(
                                      color: Colors.white.withOpacity(0.7),
                                      padding: const EdgeInsets.symmetric(
                                          horizontal: 8, vertical: 4),
                                      child: Text(
                                        edtdName != null
                                            ? edtdName!
                                            : user.usrName,
                                        style: const TextStyle(
                                            fontSize: 16,
                                            fontWeight: FontWeight.bold),
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                        Padding(
                          padding: const EdgeInsets.all(10),
                          child: Text(
                            edtdBio != null ? edtdBio! : user.bio,
                            style: const TextStyle(
                                fontSize: 16, fontStyle: FontStyle.italic),
                            textAlign: TextAlign.justify,
                          ),
                        ),
                        Padding(
                          padding: const EdgeInsets.all(8.0),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                            children: [
                              _buildBox(
                                text: "Connect",
                                onTap: () {},
                                color: const Color.fromARGB(144, 0, 0, 0),
                              ),
                              _buildBox(
                                text: "Collab",
                                onTap: () {},
                                color: const Color.fromARGB(144, 0, 0, 0),
                              ),
                              _buildBox(
                                text: "Chat",
                                onTap: () {},
                                color: const Color.fromARGB(144, 0, 0, 0),
                              ),
                            ],
                          ),
                        ),
                        if (_content.isNotEmpty)
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                            children: [
                              if (_content[0].isNotEmpty)
                                _buildButton('Images', 0),
                              if (_content[1].isNotEmpty)
                                _buildButton('Videos', 1),
                              if (_content[2].isNotEmpty)
                                _buildButton('Music', 2),
                              // _buildButton(' Polls', 3),
                            ],
                          ),
                        Padding(
                          padding: const EdgeInsets.all(8.0),
                          child: SizedBox(
                            height: 400,
                            child: _isLoading
                                ? const Center(
                                    child: CircularProgressIndicator())
                                : GridView.builder(
                                    gridDelegate:
                                        const SliverGridDelegateWithFixedCrossAxisCount(
                                      crossAxisCount: 2,
                                      childAspectRatio: 1,
                                    ),
                                    itemCount: _content[_selectedIndex].length,
                                    itemBuilder: (context, index) {
                                      return _buildMediaWidget(
                                          _selectedIndex, index);
                                    },
                                  ),
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
          ),
        );
      },
    );
  }

  Widget _buildBox(
      {required String text,
      required VoidCallback onTap,
      required Color color}) {
    return GestureDetector(
      // Use GestureDetector for tap events
      onTap: onTap,
      child: Container(
        height: 50,
        width: 100,
        padding: const EdgeInsets.all(5.0), // Add padding
        decoration: BoxDecoration(
          border: Border.all(
            color: color,
            width: 3.0, // Set border width here
          ),
          borderRadius: BorderRadius.circular(25), // Add border (optional)
        ),
        child: Center(
          // Center the text
          child: Text(
            text,
            style: TextStyle(
                color: color,
                fontWeight: FontWeight.bold,
                fontSize: 16), // Example text color
          ),
        ),
      ),
    );
  }

  Widget _buildButton(String title, int index) {
    return ElevatedButton(
      onPressed: () {
        setState(() {
          _selectedIndex = index;
        });
      },
      child: Text(title),
    );
  }

  Widget _rankStreak(String title, String value) {
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Text(title,
            style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
        Text(value, style: const TextStyle(fontSize: 20)),
      ],
    );
  }

  Widget _buildMediaWidget(int selectedIndex, int index) {
    switch (selectedIndex) {
      case 0: // Images
        return Card(
          child: Image.network(
            _content[selectedIndex][index],
            fit: BoxFit.cover,
          ),
        );
      case 1: // Videos
        return Card(
          child: VideoPlayerWidget(videoUrl: _content[selectedIndex][index]),
        );
      case 2: // Music
        return Card(
          child: AudioPlayerWidget(audioUrl: _content[selectedIndex][index]),
        );
      case 3: // Polls
        return Card(
          child: Center(
            child: Text(_content[selectedIndex][index]),
          ),
        );
      default:
        return Container();
    }
  }
}

class VideoPlayerWidget extends StatefulWidget {
  final String videoUrl;

  const VideoPlayerWidget({super.key, required this.videoUrl});

  @override
  State<VideoPlayerWidget> createState() => _VideoPlayerWidgetState();
}

class _VideoPlayerWidgetState extends State<VideoPlayerWidget> {
  late VideoPlayerController _controller;

  @override
  void initState() {
    super.initState();
    _controller = VideoPlayerController.networkUrl(Uri.parse(widget.videoUrl))
      ..initialize().then((_) {
        setState(() {});
      })
      ..addListener(() {
        if (_controller.value.position >= _controller.value.duration) {
          _controller.pause();
          _controller.seekTo(Duration.zero);
          setState(() {});
        }
      });
  }

  @override
  Widget build(BuildContext context) {
    if (!_controller.value.isInitialized) {
      return const Center(child: CircularProgressIndicator());
    }

    return Stack(
      alignment: Alignment.center,
      children: [
        AspectRatio(
          aspectRatio: _controller.value.aspectRatio,
          child: VideoPlayer(_controller),
        ),
        // if (!_controller.value.isPlaying)
        Positioned(
          child: IconButton(
            icon: Icon(
              _controller.value.isPlaying ? Icons.pause : Icons.play_arrow,
              size: 50,
              color: Colors.white,
            ),
            onPressed: () {
              setState(() {
                _controller.value.isPlaying
                    ? _controller.pause()
                    : _controller.play();
              });
              // _controller.value.isPlaying ? _controller.play() : _controller.pause();
            },
          ),
        ),
      ],
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }
}

class AudioPlayerWidget extends StatefulWidget {
  final String audioUrl;

  const AudioPlayerWidget({super.key, required this.audioUrl});

  @override
  State<AudioPlayerWidget> createState() => _AudioPlayerWidgetState();
}

class _AudioPlayerWidgetState extends State<AudioPlayerWidget> {
  late AudioPlayer _audioPlayer;
  bool _isPlaying = false;

  @override
  void initState() {
    super.initState();
    _audioPlayer = AudioPlayer();
    _audioPlayer.onPlayerStateChanged.listen((state) {
      if (state == PlayerState.completed) {
        setState(() {
          _isPlaying = false;
        });
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        IconButton(
          icon: Icon(_isPlaying ? Icons.pause : Icons.play_arrow),
          onPressed: () async {
            if (_isPlaying) {
              await _audioPlayer.pause();
            } else {
              await _audioPlayer.play(UrlSource(widget.audioUrl));
            }
            setState(() {
              _isPlaying = !_isPlaying;
            });
          },
        ),
        const SizedBox(height: 8),
        const Text('Audio Player'),
      ],
    );
  }

  @override
  void dispose() {
    _audioPlayer.dispose();
    super.dispose();
  }
}
