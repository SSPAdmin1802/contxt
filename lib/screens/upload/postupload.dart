import 'package:contxt/commonutilities.dart';
import 'package:contxt/controllers/auth/auth_controller.dart';
import 'package:contxt/controllers/posts/audiopost_provider.dart';
import 'package:contxt/controllers/posts/imagepost_provider.dart';
import 'package:contxt/controllers/posts/videopost_provider.dart';
import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'dart:io';
import 'package:image_picker/image_picker.dart';

class PostUploadScreen extends ConsumerStatefulWidget {
  static const routeName = '/pic-post-upload-screen';
  const PostUploadScreen({super.key});
  @override
  ConsumerState<PostUploadScreen> createState() => _PicPostUploadScreenState();
}

class _PicPostUploadScreenState extends ConsumerState<PostUploadScreen> {
  final TextEditingController _captionController = TextEditingController();
  File? _mediaFile;
  String mediaType = '';
  bool isLoading = false;
  // final ImagePicker _picker = ImagePicker();

  Future<void> _pickImage(BuildContext context) async {
    final pickedFile = await getImage(context, ImageSource.gallery);
    if (pickedFile != null) {
      setState(() {
        _mediaFile = File(pickedFile.path);
      });
    }
  }

  Future<void> _pickVideo(BuildContext context) async {
    final pickedFile = await getVideo(context, ImageSource.gallery);
    if (pickedFile != null) {
      setState(() {
        _mediaFile = File(pickedFile.path);
      });
    }
  }

  Future<void> _pickAudio(BuildContext context) async {
    final pickedFile = await getFile(context, FileType.audio);
    if (pickedFile != null) {
      setState(() {
        _mediaFile = File(pickedFile.path);
      });
    }
  }

  Future<void> _uploadImgPost(BuildContext context, String mediaType) async {
    // Reference storageRef =
    //     FirebaseStorage.instance.ref().child('posts/$fileName');
    // await storageRef.putFile(_mediaFile!);
    // String imageUrl = await storageRef.getDownloadURL();

    // // Save post data to Firestore
    // await FirebaseFirestore.instance.collection('posts').add({
    //   'caption': _captionController.text,
    //   'imageUrl': imageUrl,
    //   'timestamp': FieldValue.serverTimestamp(),
    // });
    setState(() {
      isLoading = true;
    });
    final userid = await ref.watch(authControllerProvider).getUserData();
    if (userid == null) return;
    String upldres = '';
    if (mediaType == 'Image') {
      upldres = await ref.read(imageRepositoryProvider).uploadPicPost(
          _captionController.text, _mediaFile!, mediaType, userid.userId);
    } else if (mediaType == 'Video') {
      upldres = await ref.read(videoRepositoryProvider).uploadVdoPost(
          _captionController.text, _mediaFile!, mediaType, userid.userId);
    } else if (mediaType == 'Audio') {
      upldres = await ref.read(audioRepositoryProvider).uploadAdoPost(
          _captionController.text, _mediaFile!, mediaType, userid.userId);
    }

    // Clear the form
    _captionController.clear();
    setState(() {
      isLoading = false;
      _mediaFile = null;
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
        title: const Text('Upload Post'),
      ),
      body: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: [
                  _buildButton('Image'),
                  _buildButton('Video'),
                  _buildButton('Audio'),
                ],
              ),
              TextField(
                controller: _captionController,
                decoration: const InputDecoration(labelText: 'Caption'),
              ),
              const SizedBox(height: 16),
              _mediaFile == null
                  ? const Text('No Media selected.')
                  // : Image.file(_mediaFile!),
                  : const Text('Video selected'),
              const SizedBox(height: 16),
              if (!isLoading)
                ElevatedButton(
                  onPressed: () => {
                    if (mediaType == '')
                      {
                        showSnackBar(
                            context: context,
                            content: 'Please select Mediatype')
                      }
                    else if (mediaType == 'Image')
                      {_pickImage(context)}
                    else if (mediaType == 'Video')
                      {_pickVideo(context)}
                    else if (mediaType == 'Audio')
                      {_pickAudio(context)}
                  },
                  child: mediaType == ''
                      ? const Text('Select Mediatype')
                      : mediaType == 'Image'
                          ? const Text('Select Image')
                          : mediaType == 'Audio'
                              ? const Text('Select Audio')
                              : const Text('Select Video'),
                ),
              const SizedBox(height: 16),
              if (!isLoading)
                ElevatedButton(
                  onPressed: () => {
                    if (_mediaFile == null)
                      {
                        showSnackBar(
                            context: context, content: 'Media file not picked')
                      }
                    else if (_captionController.text.isEmpty)
                      {
                        showSnackBar(
                            context: context,
                            content: 'Please provide description')
                      }
                    else
                      _uploadImgPost(context, mediaType)
                  },
                  child: const Text('Upload Post'),
                ),
              if (isLoading) const CircularProgressIndicator(),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildButton(String title) {
    return ElevatedButton(
      onPressed: () {
        setState(() {
          mediaType = title;
        });
      },
      child: Text(title),
    );
  }
}
