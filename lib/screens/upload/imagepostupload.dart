import 'package:contxt/commonutilities.dart';
import 'package:contxt/controllers/auth/auth_controller.dart';
import 'package:contxt/controllers/posts/imagepost_provider.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'dart:io';
import 'package:image_picker/image_picker.dart';

class PicPostUploadScreen extends ConsumerStatefulWidget {
  static const routeName = '/pic-post-upload-screen';
  const PicPostUploadScreen({super.key});
  @override
  ConsumerState<PicPostUploadScreen> createState() =>
      _PicPostUploadScreenState();
}

class _PicPostUploadScreenState extends ConsumerState<PicPostUploadScreen> {
  final TextEditingController _captionController = TextEditingController();
  File? _image;
  // final ImagePicker _picker = ImagePicker();

  Future<void> _pickImage(BuildContext context) async {
    final pickedFile = await getMedia(context, ImageSource.gallery);
    if (pickedFile != null) {
      setState(() {
        _image = File(pickedFile.path);
      });
    }
  }

  Future<void> _uploadPost(BuildContext context) async {
    if (_image == null || _captionController.text.isEmpty) return;
    // Reference storageRef =
    //     FirebaseStorage.instance.ref().child('posts/$fileName');
    // await storageRef.putFile(_image!);
    // String imageUrl = await storageRef.getDownloadURL();

    // // Save post data to Firestore
    // await FirebaseFirestore.instance.collection('posts').add({
    //   'caption': _captionController.text,
    //   'imageUrl': imageUrl,
    //   'timestamp': FieldValue.serverTimestamp(),
    // });
    final userid = await ref.watch(authControllerProvider).getUserData();
    if (userid == null) return;
    final upldres = await ref
        .read(imageRepositoryProvider)
        .uploadPicPost(_captionController.text, _image!, userid.userId);

    // Clear the form
    _captionController.clear();
    setState(() {
      _image = null;
    });

    if (upldres == 'success') {
      if (context.mounted) {
        showSnackBar(context: context, content: "Successfully uploaded post");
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
              TextField(
                controller: _captionController,
                decoration: const InputDecoration(labelText: 'Caption'),
              ),
              const SizedBox(height: 16),
              _image == null
                  ? const Text('No image selected.')
                  : Image.file(_image!),
              const SizedBox(height: 16),
              ElevatedButton(
                onPressed: () => {_pickImage(context)},
                child: const Text('Pick Image'),
              ),
              const SizedBox(height: 16),
              ElevatedButton(
                onPressed: () => {_uploadPost(context)},
                child: const Text('Upload Post'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
