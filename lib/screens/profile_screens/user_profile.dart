import 'dart:io';
import 'package:audioplayers/audioplayers.dart';
import 'package:contxt/commonutilities.dart';
import 'package:contxt/controllers/auth/auth_controller.dart';
import 'package:contxt/controllers/auth/auth_provider.dart';
import 'package:contxt/controllers/posts/imagepost_provider.dart';
import 'package:contxt/models/user_model.dart';
import 'package:contxt/screens/authscreen/term_cond.dart';
import 'package:contxt/screens/profile_screens/edit_profile.dart';
import 'package:contxt/widgets/appbar.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:video_player/video_player.dart';
import '../../controllers/chatprovider.dart';
import '../homescreens/post_images_screens/image_desc_screen.dart';
import '../homescreens/post_videos_screens/video_desc_screen.dart';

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
  // String? edtdName;
  String? edtdphno;
  bool _isLoading = true;
  final List<List<String>> _content = [];
  late Contxtuser? curusrid;
  bool flagconnects = false;
  bool flagcollabs = false;

  Future<void> _fetchMediaUrls() async {
    curusrid = await ref.read(authRepositoryProvider).getCurrentUserData();
    try {
      final storage = FirebaseStorage.instance;
      final mediaRefs = await storage
          .ref(
              'Post/${widget.srchUser == null ? curusrid!.userId : widget.srchUser!.userId}')
          .listAll();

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
      // for (var audlist in curusrid!.posts) {
      //   List<String> audStrs = [];
      //   if (audlist.contains('aud_')) {
      //     audStrs.add(audlist);
      //   }
      //   final List<String> adofiles = await ref
      //       .read(audioRepositoryProvider)
      //       .getaudioLists('Post_Audio', audStrs, 'adoData');

      //   audios.addAll(adofiles);
      // }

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

  void _handleMenuItemSelected(
      BuildContext context, String value, Contxtuser usrdata) async {
    // Handle the selected menu item here
    switch (value) {
      case 'Edit profile':
        final edtdval = await Navigator.pushNamed(
            context, EditProfileScreen.routeName,
            arguments: {
              'name': usrdata.usrName,
              'uid': usrdata.userId,
              'bio': usrdata.bio,
              'profilePic': usrdata.profilePic,
              'phno': usrdata.phoneNumber,
            });
        if (edtdval != null && edtdval is Map) {
          setState(() {
            // edtdName =
            //     edtdval['username'] ?? ''; // Assuming 'username' is returned
            edtdBio =
                edtdval['bio'] ?? usrdata.bio; // Assuming 'bio' is returned
            edtdphno = edtdval['phonenumber'] ??
                usrdata.phoneNumber; // Assuming 'phonenumber' is returned
            edtdprofimg = edtdval['profimg'] ??
                usrdata.profilePic; // Assuming 'profimg' is returned
          });
        }

        break;
      case 'Logout':
        {
          ref.read(authRepositoryProvider).exitapp();
        }
        break;
      case 'Terms & conditions':
        Navigator.of(context).push(MaterialPageRoute(
            builder: (context) => const TermsAndConditionsScreen()));
        break;
    }
  }

  @override
  void initState() {
    super.initState();
 curusrid = ref.read(authRepositoryProvider).currentUserData;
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
    // return FutureBuilder<Contxtuser?>(
    //   future: widget.srchUser != null
    //       ? Future.value(widget.srchUser)
    //       : Future.value(curusrid),
    //   builder: (context, usersnap) {
    //     if (usersnap.connectionState == ConnectionState.waiting) {
    //       return const Center(child: CircularProgressIndicator());
    //     } else if (usersnap.hasError) {
    //       return Center(child: Text('Error: ${usersnap.error}'));
    //     } else if (!usersnap.hasData || usersnap.data == null) {
    //       return const Center(child: Text('User  not found'));
    //     }

    final user = widget.srchUser ?? curusrid;
    if (user != null) {
      flagconnects = user.connects.contains(curusrid!.userId) ? true : false;
      flagcollabs = user.collabs.contains(curusrid!.userId) ? true : false;
    }
    // print('user: $user');
    return Scaffold(
      appBar: GradientAppBar(
        colors: const [
          AppColors.back1,
          AppColors.back2,
        ],
        title: Text(
          user != null ? user.usrName : "",
          style: const TextStyle(
            fontSize: 22,
            fontWeight: FontWeight.bold,
            color: Color.fromARGB(239, 234, 76, 9),
          ),
        ),
        actions: [
          if (widget.srchUser == null)
            PopupMenuButton<String>(
              icon: const Icon(
                Icons.menu,
                size: 30,
                color: Color.fromARGB(239, 234, 76, 9),
              ), // Menu icon
              onSelected: (String value) {
                // Handle menu item selection
                _handleMenuItemSelected(context, value, user!);
              },
              itemBuilder: (BuildContext context) {
                return <PopupMenuEntry<String>>[
                  const PopupMenuItem<String>(
                    value: 'Edit profile',
                    child: Text('Edit profile'),
                  ),
                  const PopupMenuItem<String>(
                    value: 'Logout',
                    child: Text('Logout'),
                  ),
                  const PopupMenuItem<String>(
                    value: 'Terms & conditions',
                    child: Text('Terms & conditions'),
                  ),
                ];
              },
            ),
        ],
      ),
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              AppColors.back1,
              AppColors.back2,
            ],
          ),
        ),
        child: LayoutBuilder(
          builder: (BuildContext context, BoxConstraints constraints) {
            return SingleChildScrollView(
              child: ConstrainedBox(
                constraints: BoxConstraints(minHeight: constraints.maxHeight),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Padding(
                            padding: const EdgeInsets.all(10.0),
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                              children: [
                                if (user!.userId != curusrid!.userId)
                                  _buildBox(
                                    text: "Chat",
                                    onTap: () {
                                      ref
                                          .read(chatRepositoryProvider)
                                          .fetchchatdetails(
                                              context, ref, user.userId);
                                    },
                                    tfcolor: true,
                                  ),
                                const SizedBox(
                                  height: 50,
                                ),
                                if (user.userId != curusrid!.userId)
                                  _buildBox(
                                    text:
                                        flagconnects ? 'Connected' : 'Connect',
                                    onTap: () async {
                                      await ref
                                          .read(authRepositoryProvider)
                                          .updateConcts(user.userId,
                                              curusrid!.userId, !flagconnects);
                                      await ref
                                          .read(authRepositoryProvider)
                                          .ftchcolcon(
                                            'connects',
                                            curusrid!.userId,
                                            user.userId,
                                          );
                                      setState(() {
                                        user.connects.contains(curusrid!.userId)
                                            ? user.connects
                                                .remove(curusrid!.userId)
                                            : user.connects
                                                .add(curusrid!.userId);
                                      });
                                    },
                                    tfcolor: flagconnects,
                                  ),
                                const SizedBox(
                                  height: 50,
                                ),
                                if (user.userId != curusrid!.userId)
                                  _buildBox(
                                    text: flagcollabs ? 'Collabed' : 'Collab',
                                    onTap: () async {
                                      await ref
                                          .read(authRepositoryProvider)
                                          .updateCollabs(user.userId,
                                              curusrid!.userId, !flagcollabs);
                                      await ref
                                          .read(authRepositoryProvider)
                                          .ftchcolcon(
                                            'collabs',
                                            curusrid!.userId,
                                            user.userId,
                                          );
                                      setState(() {
                                        user.collabs.contains(curusrid!.userId)
                                            ? user.collabs
                                                .remove(curusrid!.userId)
                                            : user.collabs
                                                .add(curusrid!.userId);
                                      });
                                    },
                                    tfcolor: flagcollabs,
                                  ),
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
                                    user.usrName,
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
                            color: AppColors.deepPurple,
                            fontSize: 16,
                            fontStyle: FontStyle.italic),
                        textAlign: TextAlign.justify,
                      ),
                    ),
                    Padding(
                      padding: const EdgeInsets.all(8.0),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                        children: [
                          _rankStreak('Rank', user.rank.toString()),
                          const SizedBox(height: 40),
                          _rankStreak('Streak', user.streak.toString()),
                          const SizedBox(height: 40),
                          _rankStreak('Posts', user.posts.length.toString()),
                        ],
                      ),
                    ),
                    if (_content.isNotEmpty)
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                        children: [
                          if (_content[0].isNotEmpty) _buildButton('Images', 0),
                          if (_content[1].isNotEmpty) _buildButton('Videos', 1),
                          if (_content[2].isNotEmpty) _buildButton('Music', 2),
                          // _buildButton(' Polls', 3),
                        ],
                      ),
                    Padding(
                      padding: const EdgeInsets.all(8.0),
                      child: SizedBox(
                        height: 400,
                        child: _isLoading
                            ? const Center(child: CircularProgressIndicator())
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
  }

  Widget _buildBox(
      {required String text,
      required VoidCallback onTap,
      required bool tfcolor}) {
    return GestureDetector(
      // Use GestureDetector for tap events
      onTap: onTap,
      child: Container(
        height: 50,
        width: 100,
        padding: const EdgeInsets.all(5.0), // Add padding
        decoration: BoxDecoration(
          color: tfcolor ? Colors.blue : const Color.fromARGB(0, 255, 255, 255),
          border: Border.all(
            color: tfcolor ? Colors.blue : Colors.black,
            width: 3.0, // Set border width here
          ),
          borderRadius: BorderRadius.circular(25), // Add border (optional)
        ),
        child: Center(
          // Center the text
          child: Text(
            text,
            style: TextStyle(
                color: tfcolor ? Colors.white : Colors.black,
                fontWeight: FontWeight.bold,
                fontSize: 16), // Example text color
          ),
        ),
      ),
    );
  }

  Widget _buildButton(String title, int index) {
    return ElevatedButton(
      style: ElevatedButton.styleFrom(
        foregroundColor: _selectedIndex == index
            ? Colors.blue
            : const Color.fromARGB(255, 255, 255, 255), // Text color
        backgroundColor: _selectedIndex == index
            ? Colors.white
            : const Color.fromARGB(0, 255, 255, 255), // Background color
        // You can add more styling here, like padding, shape, etc.
      ),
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
          child: Stack(children: [
            SizedBox(
              width: MediaQuery.of(context).size.width,
              height: MediaQuery.of(context).size.height,
              child: Image.network(
                _content[selectedIndex][index],
                fit: BoxFit.cover,
              ),
            ),
            Positioned(
              bottom: 0,
              left: 0,
              child: IconButton(
                icon: const Icon(
                  Icons.info_outline_rounded,
                  size: 20,
                  color: Color.fromARGB(255, 255, 255, 255),
                ),
                onPressed: () {
                  setState(() async {
                    dynamic postdet = await ref
                        .read(imageRepositoryProvider)
                        .getPostdetails(
                            _content[selectedIndex][index]
                                .split('%2F')
                                .last
                                .split('?')
                                .first,
                            'Post_Picture');
                    if (!mounted) return;
                    if (postdet != '') {
                      Navigator.pushNamed(context, FullScreenImage.routeName,
                          arguments: {'post': postdet});
                    } else {
                      showSnackBar(
                          context: context, content: "Details not available.");
                    }
                  });
                  // _controller.value.isPlaying ? _controller.play() : _controller.pause();
                },
              ),
            ),
          ]),
        );
      case 1: // Videos
        return Card(
          color: const Color.fromARGB(0, 255, 255, 255),
          child: VideoPlayerWidget(videoUrl: _content[selectedIndex][index]),
        );
      case 2: // Music
        return Container(
          width: MediaQuery.of(context).size.width,
          height: MediaQuery.of(context).size.height,
          color: const Color.fromARGB(0, 255, 255, 255),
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

class VideoPlayerWidget extends ConsumerStatefulWidget {
  final String videoUrl;

  const VideoPlayerWidget({super.key, required this.videoUrl});

  @override
  ConsumerState<VideoPlayerWidget> createState() => _VideoPlayerWidgetState();
}

class _VideoPlayerWidgetState extends ConsumerState<VideoPlayerWidget> {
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
  Widget build(
    BuildContext context,
  ) {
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
              color: const Color.fromARGB(0, 255, 255, 255),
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
        Positioned(
          bottom: 0,
          left: 0,
          child: IconButton(
            icon: const Icon(
              Icons.info_outline_rounded,
              size: 20,
              color: Color.fromARGB(255, 255, 255, 255),
            ),
            onPressed: () {
              Navigator.of(context).push(
                MaterialPageRoute(
                    builder: (context) => VideoPlayerScreen(
                          videoUrl: widget.videoUrl,
                        )),
              );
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
        Stack(children: [
          Image.asset(
            'assets/images/music_back_disc.png',
          ),
          Positioned(
              bottom: 0,
              left: 0,
              right: 0,
              top: 0,
              child: IconButton(
                icon: Icon(
                  _isPlaying ? Icons.pause : Icons.play_arrow,
                  size: 40,
                  color: Colors.red,
                ),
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
              )),
        ])
      ],
    );
  }

  @override
  void dispose() {
    _audioPlayer.dispose();
    super.dispose();
  }
}
