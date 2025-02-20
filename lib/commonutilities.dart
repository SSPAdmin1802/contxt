import 'dart:io';

import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';

// lib/colors.dart

class AppColors {
  static const Color darkBlue = Color(0xFF036666);
  static const Color deepTeal = Color(0xFF14746F);
  static const Color teal = Color(0xFF248277);
  static const Color blueGreen = Color(0xFF358F80);
  static const Color greenBlue = Color(0xFF469D89);
  static const Color paleTeal = Color(0xFF56AB91);
  static const Color lightTeal = Color(0xFF67B99A);
  static const Color paleGreen = Color(0xFF78C6A3);
  static const Color lightGreen = Color(0xFF88D4AB);
  static const Color pastelGreen = Color(0xFF99E2B4);
  static const Color pastelPurple = Color(0xFFBEE9E8);
  static const Color deepPurple = Color(0xFF0C0A3E);
  static const Color paleLavender = Color(0xFFDCCCFF);
  static const Color lightLavender = Color(0xFFF6F2FF);
  static const Color paleBlue = Color(0xFFB5E2FA);
  static const Color teeal = Color(0xFF0FA3B1);
  static const Color white = Color(0xFFFFFFFF);
  static const Color darkGray = Color(0xFF252323);
  static const Color lightGray = Color(0xFFD9D9D9);
  static const Color mediumGray = Color(0xFF353535);
  static const Color back1 = Color(0xfff9f7f3);
  static const Color back2 = Color(0xfff9f7f3);
}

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
