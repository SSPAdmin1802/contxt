import 'dart:io';

import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';

void showSnackBar({required BuildContext context, required String content}) {
  ScaffoldMessenger.of(context).clearSnackBars();
  ScaffoldMessenger.of(context).showSnackBar(
    SnackBar(
      content: Text(content),
    ),
  );
}

void showloader({required BuildContext context}) {
  const Center(
    child: CircularProgressIndicator(),
  );
}

Future<File?> getFile(BuildContext context, FileType flTyp) async {
  File? file;
  try {
    final pikdfile = await FilePicker.platform.pickFiles(type: flTyp);
    if (pikdfile != null) {
      file = File(pikdfile.files.single.path!);
    }
  } catch (e) {
    if (context.mounted) {
      showSnackBar(context: context, content: e.toString());
    }
  }
  return file;
}

Future<File?> getImage(BuildContext context, ImageSource form) async {
  File? image;
  try {
    final pickedImage = await ImagePicker().pickImage(source: form);
    if (pickedImage != null) {
      image = File(pickedImage.path);
    }
  } catch (e) {
    if (context.mounted) {
      showSnackBar(context: context, content: e.toString());
    }
  }
  return image;
}

Future<File?> getVideo(BuildContext context, ImageSource form) async {
  File? image;
  try {
    final pickedImage = await ImagePicker().pickVideo(source: form);
    if (pickedImage != null) {
      image = File(pickedImage.path);
    }
  } catch (e) {
    if (context.mounted) {
      showSnackBar(context: context, content: e.toString());
    }
  }
  return image;
}

Future<File?> selectImage(BuildContext context) async {
  File? selectedMedia;

  // Show the dialog and wait for the user's selection
  await showDialog(
    context: context,
    builder: (BuildContext context) {
      return AlertDialog(
        title: const Text('Select Image Source'),
        content: SingleChildScrollView(
          child: ListBody(
            children: <Widget>[
              ListTile(
                leading: const Icon(Icons.camera),
                title: const Text('Camera'),
                onTap: () async {
                  selectedMedia = await getImage(context, ImageSource.camera);
                  if (!context.mounted) {
                    return;
                  }
                  Navigator.of(context).pop(); // Close the dialog
                },
              ),
              ListTile(
                leading: const Icon(Icons.image),
                title: const Text('Gallery'),
                onTap: () async {
                  selectedMedia = await getImage(context, ImageSource.gallery);
                  if (!context.mounted) {
                    return;
                  }
                  Navigator.of(context).pop(); // Close the dialog
                },
              ),
            ],
          ),
        ),
      );
    },
  );

  return selectedMedia; // Return the selected media after the dialog is closed
}
