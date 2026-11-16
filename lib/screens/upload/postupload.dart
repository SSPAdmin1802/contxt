import 'package:contxt/commonutilities.dart';
import 'package:contxt/controllers/auth/auth_provider.dart';
import 'package:contxt/controllers/posts/audiopost_provider.dart';
import 'package:contxt/controllers/posts/imagepost_provider.dart';
import 'package:contxt/controllers/posts/videopost_provider.dart';
import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'dart:io';
import 'package:video_player/video_player.dart'; // Importing video_player package
import 'package:audioplayers/audioplayers.dart';

class PostScreen extends ConsumerStatefulWidget {
  static const routeName = '/pic-post-upload-screen';
  const PostScreen({super.key});
  @override
  ConsumerState<PostScreen> createState() => _PostScreenState();
}

class _PostScreenState extends ConsumerState<PostScreen>
    with SingleTickerProviderStateMixin {
  bool isLoading = false;
  double opacity = 0.0; // Ensure opacity is a double
  String? selectedType;
  bool isInfo = false;
  bool isadd = false;
  String? selectedFile;
  final List<TextEditingController> _captionControllers = [
    TextEditingController()
  ]; // Define at class level
  VideoPlayerController? _videoController; // Controller for video playback
  bool _isPlaying = false; // Track video playback state
  AnimationController? _animationController; // Define the animation controller
  late AudioPlayer? _audioPlayer = AudioPlayer();
  final TextEditingController _textController = TextEditingController();

  @override
  void dispose() {
    super.dispose(); // Call the superclass dispose method
    _textController.dispose();
    if (_animationController != null) {
      _animationController!.dispose(); // Dispose of the animation controller
    } // Dispose of the animation controller
    _videoController
        ?.dispose(); // Dispose of the video controller if initialized
    _audioPlayer?.dispose();
    for (final controller in _captionControllers) {
      controller.dispose();
    }
  }

  @override
  void deactivate() {
    super.deactivate();
    // Pause the video when the widget is deactivated
    if (_videoController != null && _videoController!.value.isPlaying) {
      _videoController!.pause();
    }
    if (_audioPlayer != null && _isPlaying) {
      _audioPlayer!.pause();
    }
  }

  Future<void> _uploadPost(BuildContext context) async {
    if ((selectedFile == null &&
            selectedType == null &&
            _textController.text.isEmpty) ||
        (selectedType != null &&
            selectedType != 'Text' &&
            selectedFile == null) ||
        (selectedType == 'Text' && _textController.text.isEmpty)) {
      showSnackBar(context: context, content: "Select the post to upload");
      return;
    }
    setState(() {
      isLoading = true;
    });
    final curuser = ref.watch(authRepositoryProvider).currentUser;
    if (curuser == null) return;
    String upldres = '';
    try {
      if (selectedType == 'Image') {
        upldres = await ref.read(imageRepositoryProvider).uploadPicPost(
            _captionControllers,
            File(selectedFile!),
            selectedType!,
            curuser.uid);
      } else if (selectedType == 'Video') {
        final compressedPath = await compressVideoplus(selectedFile!);
        if (compressedPath != null &&
            compressedPath.contains('Failure') &&
            context.mounted) {
          showSnackBar(context: context, content: compressedPath);
          setState(() {
            isLoading = false;
          });
          return;
        }
        upldres = await ref.read(videoRepositoryProvider).uploadVdoPost(
            _captionControllers,
            File(compressedPath!),
            selectedType!,
            curuser.uid);
      } else if (selectedType == 'Audio') {
        upldres = await ref.read(audioRepositoryProvider).uploadAdoPost(
            _captionControllers,
            File(selectedFile!),
            selectedType!,
            curuser.uid);
      } else if (selectedType == 'Text') {}
    } catch (e) {
      if (context.mounted) {
        showSnackBar(context: context, content: e.toString());
      }
      setState(() {
        isLoading = false;
      });
    }
    // Clear the form
    _textController.clear();
    _captionControllers.clear();
    setState(() {
      isLoading = false;
      selectedFile = null;
      selectedType = null;
    });

    if (upldres == 'success') {
      if (context.mounted) {
        showSnackBar(context: context, content: "Successfully uploaded post");
        Navigator.pop(context);
      }
    } else {
      if (context.mounted) {
        showSnackBar(context: context, content: upldres);
        Navigator.pop(context);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        // title: const Text('Upload Post'),
        actions: [
          if (!isLoading)
            TextButton(
                onPressed: () {
                  _uploadPost(context);
                },
                child: const Row(
                  children: [
                    Text(
                      'Upload',
                      style: TextStyle(
                          color: Color.fromARGB(255, 253, 122, 62),
                          fontWeight: FontWeight.bold,
                          fontSize: 20),
                    ),
                    Icon(
                      Icons.upload,
                      color: Color.fromARGB(255, 253, 122, 62),
                      size: 26,
                    )
                  ],
                ))
        ],
      ),
      body: Center(
          child: Stack(children: [
        (selectedFile == null && selectedType == null) ||
                (selectedFile == null && selectedType != null)
            ? const Center(
                child: Padding(
                padding: EdgeInsets.all(16.0),
                child: Text(
                    'You are currently using the basic version of this app. To ensure your safety and privacy, we recommend that you do not upload personal posts or any content that could potentially cause issues.'),
              ))
            : selectedFile == null && selectedType == 'Text'
                ? _buildTextAreaDiaplay()
                : _buildMediaDisplay(),
        _buildInfoCard(),
        if (selectedFile != null && isInfo && !isadd) _capDetails(),
        if (selectedFile != null && !isInfo)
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
        if (selectedFile != null && isInfo)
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
        if (selectedFile != null && isInfo)
          Positioned(
            bottom: 16,
            left: 100,
            child: TextButton(
              child: const Text(
                'Add',
                style: TextStyle(
                    fontSize: 20,
                    color: Colors.white,
                    fontWeight: FontWeight.bold),
              ),
              onPressed: () {
                isadd = true;
                _showDetailsDialog();
              },
            ),
          ),
      ])),
    );
  }

  Widget _capDetails() {
    return Center(
      child: SizedBox(
        height: MediaQuery.of(context).size.height * 0.75,
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 10),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: _captionControllers.map((captn) {
              return Column(
                mainAxisAlignment: MainAxisAlignment.start,
                children: [
                  Text(
                    captn.text,
                    style: const TextStyle(color: Colors.white, fontSize: 20),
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
    );
  }

  Widget _buildInfoCard() {
    return Positioned(
      top: 0,
      left: 0,
      right: 0,
      child: Card(
        color: const Color.fromARGB(182, 96, 90, 90),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(50),
        ),
        child: Center(
          child: Padding(
            padding: const EdgeInsets.all(2.0),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                TextButton(
                  onPressed: () {
                    selectedType = 'Video';
                    _pickFile();
                  },
                  child: const Text('Video',
                      style: TextStyle(
                          color: Colors.white, fontWeight: FontWeight.bold)),
                ),
                const VerticalDivider(
                  thickness: 2.0,
                ),
                TextButton(
                  onPressed: () {
                    selectedType = 'Image';
                    _pickFile();
                  },
                  child: const Text('Image',
                      style: TextStyle(
                          color: Colors.white, fontWeight: FontWeight.bold)),
                ),
                const VerticalDivider(
                  thickness: 2.0,
                ),
                TextButton(
                  onPressed: () {
                    selectedType = 'Audio';
                    _pickFile();
                  },
                  child: const Text('Audio',
                      style: TextStyle(
                          color: Colors.white, fontWeight: FontWeight.bold)),
                ),
                // const VerticalDivider(
                //   thickness: 2.0,
                // ),
                // TextButton(
                //   onPressed: () {
                //     selectedType = 'Text';
                //   },
                //   child: const Text('Text',
                //       style: TextStyle(
                //           color: Colors.white, fontWeight: FontWeight.bold)),
                // ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildTextAreaDiaplay() {
    return Center(
      child: ColorFiltered(
        colorFilter: ColorFilter.mode(
            Colors.black.withOpacity(opacity), BlendMode.darken),
        child: Container(
          height: MediaQuery.of(context).size.height,
          width: MediaQuery.of(context).size.width,
          color: const Color.fromARGB(228, 249, 249, 249),
          child: SingleChildScrollView(
            padding: const EdgeInsets.only(top: 60, left: 10, right: 10),
            child: TextField(
              controller: _textController,
              maxLines: null,
              decoration: const InputDecoration(
                hintText: 'Enter your text here...',
                // border: ,
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildMediaDisplay() {
    if (isLoading) {
      return ColorFiltered(
          colorFilter: ColorFilter.mode(
              Colors.black.withOpacity(opacity), BlendMode.darken),
          child: const Center(
            child: CircularProgressIndicator(
              color: Colors.blue,
            ),
          ));
    } else if (selectedType == 'Image') {
      return ColorFiltered(
        colorFilter: ColorFilter.mode(
            Colors.black.withOpacity(opacity), BlendMode.darken),
        child: _buildImageDisplay(),
      );
    } else if (selectedType == 'Audio') {
      return ColorFiltered(
        colorFilter: ColorFilter.mode(
            Colors.black.withOpacity(opacity), BlendMode.darken),
        child: _buildAudioDisplay(),
      );
    } else if (selectedType == 'Video') {
      return ColorFiltered(
        colorFilter: ColorFilter.mode(
            Colors.black.withOpacity(opacity), BlendMode.darken),
        child: _buildVideoDisplay(),
      );
    }

    return Container();
  }

  Widget _buildImageDisplay() {
    return Center(
      child: SizedBox(
        height: MediaQuery.of(context).size.height,
        width: MediaQuery.of(context).size.width,
        child: Image.file(File(selectedFile!), fit: BoxFit.fill),
      ),
    );
  }

  Widget _buildAudioDisplay() {
    return Container(
      color: const Color.fromARGB(255, 56, 56, 56),
      child: Center(
        child: Stack(
          alignment: Alignment.center,
          children: [
            // Rotating disc animation
            AnimatedBuilder(
              animation: _animationController!,
              builder: (context, child) {
                return Transform.rotate(
                  angle: !_isPlaying
                      ? 0
                      : _animationController!.value *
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
                    child: const Center(
                      child: Text(
                        'Disc Label',
                        style: TextStyle(color: Colors.black, fontSize: 16),
                      ),
                    ),
                  ),
                );
              },
            ),
            // Network image in the center
            Positioned(
              child: CircleAvatar(
                radius: MediaQuery.of(context).size.width / 5,
                backgroundImage: const NetworkImage(
                  'https://image-processor-storage.s3.us-west-2.amazonaws.com/images/3cf61c1011912a2173ea4dfa260f1108/halo-of-neon-ring-illuminated-in-the-stunning-landscape-of-yosemite.jpg',
                ), // Replace with actual image URL
              ),
            ),
            // Play and Pause buttons
            Positioned(
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  IconButton(
                    icon: Icon(
                      _isPlaying ? Icons.pause : Icons.play_arrow,
                      size: 50,
                      color: Colors.white,
                    ),
                    onPressed: () {
                      setState(() {
                        _isPlaying
                            ? _audioPlayer!.pause()
                            : _audioPlayer!.play(DeviceFileSource(
                                selectedFile!)); // Updated to use DeviceFileSource
                        _isPlaying = !_isPlaying;
                      });
                    },
                  ),
                ],
              ),
            ),
          ],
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
                      scaleY: 0.525,
                      child: VideoPlayer(_videoController!)),
                )
              : _videoController != null
                  ? VideoPlayer(_videoController!)
                  : Container(),
          if (!isInfo && selectedFile != null)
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

  void _pickFile() async {
    if (selectedType != null) {
      FilePickerResult? result = await FilePicker.platform.pickFiles(
        allowMultiple: false,
        type: selectedType == 'Image'
            ? FileType.image
            : selectedType == 'Audio'
                ? FileType.audio
                : FileType.video,
      );
      setState(() {
        isLoading = true;
      });
      if (result != null) {
        final validatefile = await validateMedia(result.files.single.path!);
        if (validatefile != null && mounted) {
          showSnackBar(context: context, content: validatefile);
          setState(() {
            isLoading = false;
          });
          return;
        }
        setState(() {
          isLoading = false;
        });
        // final filesingle = result.files.single;

        // Check file size
        // if (filesingle.size >
        //     (selectedType == 'Audio' ? 5 * 1024 * 1024 : 20 * 1024 * 1024)) {
        //   // Handle file size validation
        //   if (!mounted) return;
        //   // if (selectedType == 'Video') {
        //   //   showSnackBar(
        //   //       context: context, content: 'File size exceeds 10 MB limit ');
        //   // } else
        //    {
        //     showSnackBar(
        //         context: context, content: 'File size exceeds 5 MB limit ');
        //   }
        //   setState(() {
        //     isLoading = false;
        //   });
        //   return;
        // }

        setState(
          () {
            selectedFile = result.files.single.path;
            if (selectedType == 'Audio') {
              _animationController = AnimationController(
                duration: const Duration(minutes: 3), // Faster rotation

                vsync: this,
              )..repeat(); // Start the animation
              _audioPlayer = AudioPlayer(); // Initialize the audio player
            }
            if (selectedType == 'Video') {
              _videoController = VideoPlayerController.file(File(selectedFile!))
                ..initialize().then(
                  (_) {
                    final duration = _videoController!.value.duration;
                    if (duration.inMinutes > 5) {
                      setState(() {
                        selectedType = null;
                        selectedFile = null;
                      });
                      if (!mounted) return;
                      showSnackBar(
                          context: context,
                          content: 'Video length exceeds 5 minutes');
                      return;
                      // Handle video length validation
                    }
                  },
                );
            }
            isLoading = false;
          },
        );
      }
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please select a file type first.')),
      );
    }
  }

  void _showDetailsDialog() {
    showDialog(
      context: context,
      builder: (context) {
        return StatefulBuilder(
          builder: (BuildContext context, StateSetter setState) {
            return AlertDialog(
              title: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text('Provide Details'),
                  IconButton(
                    icon: const Icon(Icons.add),
                    onPressed: () {
                      setState(() {
                        _captionControllers.add(TextEditingController());
                      });
                    },
                  ),
                ],
              ),
              content: SizedBox(
                width: MediaQuery.of(context).size.width * 3,
                height: MediaQuery.of(context).size.height * 0.5,
                child: SingleChildScrollView(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      ..._captionControllers.map((controller) {
                        return Row(
                          children: [
                            Expanded(
                              child: TextField(
                                controller: controller,
                                maxLines: 2,
                                decoration: const InputDecoration(
                                    labelText: 'Enter Details'),
                              ),
                            ),
                            IconButton(
                              icon: const Icon(Icons.delete),
                              onPressed: () {
                                setState(() {
                                  _captionControllers.remove(controller);
                                });
                              },
                            ),
                          ],
                        );
                      }),
                    ],
                  ),
                ),
              ),
              actions: [
                TextButton(
                  onPressed: () {
                    setState(() {
                      isadd = false;
                    });

                    Navigator.of(context).pop();
                  },
                  child: const Text('Save'),
                ),
              ],
            );
          },
        );
      },
    );
  }
}
