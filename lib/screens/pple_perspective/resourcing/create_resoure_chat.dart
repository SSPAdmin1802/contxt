import 'package:contxt/commonutilities.dart';
import 'package:contxt/controllers/pplprespective_controllers.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:image_picker/image_picker.dart';
import 'dart:io';

class CreateResouceChatScreen extends ConsumerStatefulWidget {
  const CreateResouceChatScreen({super.key});

  @override
  ConsumerState<CreateResouceChatScreen> createState() =>
      _CreateResouceChatScreenState();
}

class _CreateResouceChatScreenState
    extends ConsumerState<CreateResouceChatScreen> {
  final _formKey = GlobalKey<FormState>();
  final _groupNameController = TextEditingController();
  final _groupDescriptionController = TextEditingController();
  XFile? _selectedImage;
  bool _isLoading = false; // To store the selected group image

  @override
  void dispose() {
    _groupNameController.dispose();
    _groupDescriptionController.dispose();
    super.dispose();
  }

  Future<void> _createGroupChat() async {
    if (_formKey.currentState!.validate()) {
      setState(() {
        _isLoading = true; // Show progress indicator
      });

      final String result = await ref
          .read(pplprespectiveRepositoryProvider)
          .createResourcingGroup(_selectedImage, _groupNameController.text,
              _groupDescriptionController.text);

      setState(() {
        _isLoading = false; // Hide progress indicator
      });

      // Show success message
      if (result == 'Succes' && mounted) {
        showSnackBar(
            context: context,
            content: 'Resourcing group created successfully!');
        // Optionally, navigate to the group chat screen
        Navigator.pop(context);
      } else if (result.contains('Failure') && mounted) {
        showSnackBar(
            context: context, content: 'Failed to create resourcing group');
      }
    }
  }

  // Method to pick an image from the gallery
  Future<void> _selectImage() async {
    final picker = ImagePicker();
    final pickedImage = await picker.pickImage(source: ImageSource.gallery);

    if (pickedImage != null) {
      setState(() {
        _selectedImage = pickedImage;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Create Group Chat'),
      ),
      body: Container(
         decoration:const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
               Color.fromARGB(255, 184, 197, 200),
              Color(0xffFFFFFF),
            ],
          ),
        ),
        child: Form(
          key: _formKey,
          child: Padding(
            padding: const EdgeInsets.all(16.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                // Group Image
                Stack(
                  alignment: Alignment.center,
                  children: [
                    Container(
                      height: 150,
                      width: 150,
                      decoration: BoxDecoration(
                        color: const Color.fromARGB(210, 255, 255, 255),
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: _selectedImage != null
                          ? Image.file(
                              File(_selectedImage!.path),
                              fit: BoxFit.cover,
                            )
                          : const Icon(Icons.image, size: 50),
                    ),
                    Positioned(
                      bottom: 0,
                      child: ElevatedButton(
                        onPressed: _selectImage,
                        child: const Text('Select Image'),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16.0),
                TextFormField(
                  controller: _groupNameController,
                  decoration: const InputDecoration(
                    labelText: 'Name',
                    // labelStyle: TextStyle(color: Colors.white)
                  ),
                  validator: (value) {
                    if (value == null || value.isEmpty) {
                      return 'Please enter chat name';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 16.0),
                TextFormField(
                  controller: _groupDescriptionController,
                  maxLines: 4, // Allow multiple lines
                  decoration: const InputDecoration(
                    labelText: 'Resourcing Description (Optional)',
                    border: OutlineInputBorder(), // Add border
                  ),
                ),
                const SizedBox(height: 32.0),
                _isLoading
                    ? const CircularProgressIndicator()
                    : ElevatedButton(
                        onPressed: _createGroupChat,
                        child: const Text('Create Chat'),
                      )
              ],
            ),
          ),
        ),
      ),
    );
  }
}
