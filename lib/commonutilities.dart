import 'dart:io';
import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:mime/mime.dart';
// import 'package:path_provider/path_provider.dart';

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

Future<String?> validateMedia(String filePath) async {
  const int maxImageSizeMB = 30;
  const int maxVideoSizeMB = 100;
  // const int maxAudioDurationSeconds = 300;
  final file = File(filePath);
  if (!file.existsSync()) {
    return 'File does not exist.';
  }

  final fileSizeMB = file.lengthSync() / (1024 * 1024);
  final mimeType = lookupMimeType(filePath);

  if (mimeType == null) {
    return 'Could not determine file type.';
  }

  if (mimeType.startsWith('image/')) {
    if (fileSizeMB > maxImageSizeMB) {
      return 'Image size exceeds the maximum limit of $maxImageSizeMB MB.';
    }
  } else if (mimeType.startsWith('video/')) {
    if (fileSizeMB > maxVideoSizeMB) {
      return 'Video size exceeds the maximum limit of $maxVideoSizeMB MB.';
    }
  } else if (mimeType.startsWith('audio/')) {
    // For audio, we need to check the duration, not the size
    // final duration = await VideoCompress.getMediaInfo(filePath);
    // if (duration.duration! > maxAudioDurationSeconds * 1000) {
    //   return 'Audio duration exceeds the maximum limit of 5 minutes.';
    // }
  } else {
    return 'Unsupported file type.';
  }

  return null; // Validation successful
}

Future<String?> compressVideoplus(String videoPath) async {
  return null;

  // final FlutterFFmpeg _flutterFFmpeg = FlutterFFmpeg();
  // try {
  //   final tempDir = await getTemporaryDirectory();
  //   final targetPath = '${tempDir.path}/compressed_video.mp4';

  //   // Use VideoCompress directly (no need to instantiate)
  //   final mediaInfo = await VideoCompress.getMediaInfo(videoPath);
  //   final size = mediaInfo.filesize;
  //   print('Original file size: ${size! / 1024 / 1024} MB');

  //    String command = '-i $videoPath -vcodec libx264 -crf 28 $targetPath';
  // await _flutterFFmpeg.execute(command).then((rc) {
  //   if (rc == 0) {
  //    return targetPath ;
  //   } else {
  //     return('Failure: $rc');
  //   }
  // });

  //   // final compressionInfo = await VideoCompress.compressVideo(
  //   //   videoPath,
  //   //   quality: VideoQuality.MediumQuality, // You can adjust the quality
  //   //   deleteOrigin: false, // Set to true if you want to delete the original file
  //   //   includeAudio: true,
  //   //   // startTime: 0,
  //   //   // duration: 0,
  //   // );

  //   // if(compressionInfo!=null){
  //   //   debugPrint(compressionInfo.path);
  //   // }


  //   // if (compressionInfo.status == CompressionStatus.Completed) {
  //   //   print('Compressed file path: ${compressionInfo.file!.path}');
  //   //   return compressionInfo.file!.path;
  //   // } else if (compressionInfo.status == CompressionStatus.Failed) {
  //   //   print('Video compression failed: ${compressionInfo.failureMessage}');
  //   //   return 'Failure: ${compressionInfo.failureMessage}';
  //   // } else {
  //   //   print('Video compression canceled or unknown status');
  //   //   return 'Failure: Video compression canceled or unknown status';
  //   // }


  // } catch (e) {
  //   print('Error during video compression: $e');
  //   return 'Failure: $e';
  // }
  // return null;
// }
 

// Future<String?> compressVideo(String filePath) async {
  // String compRes = '';
  // try {
  //   // Check if the file exists
  //   final file = File(filePath);
  //   if (!file.existsSync()) {
  //     compRes = 'Failure: File does not exist at path: $filePath';
  //     return compRes;
  //   }

  //   // Get file size before compression
  //   final originalFileSize = file.lengthSync();
  //   debugPrint('Original file size: ${originalFileSize / (1024 * 1024)} MB');

  //   //  final info = await VideoCompress.compressVideo(
  //   //     filePath,
  //   //     quality: VideoQuality.MediumQuality, // Adjust quality as needed
  //   //     deleteOrigin: false, // Set to true to delete the original file
  //   //     includeAudio: true, // Set to false to remove audio
  //   //    // Force stereo output
  //   //   );

  //   if (info != null) {
  //     debugPrint('Video compressed successfully: ${info.path}');

  //     // Get file size after compression
  //     final compressedFile = File(info.path!);
  //     final compressedFileSize = compressedFile.lengthSync();
  //     debugPrint(
  //         'Compressed file size: ${compressedFileSize / (1024 * 1024)} MB');

  //     return info.path;
  //   } else {
  //     compRes = ('Failure: Video compression failed.');
  //     return compRes;
  //   }
  // } catch (e) {
  //   debugPrint('Failure: Video compression failed: $e');
  //   compRes = ('Failure: Video compression failed.');
  //   return compRes;
  // }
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
