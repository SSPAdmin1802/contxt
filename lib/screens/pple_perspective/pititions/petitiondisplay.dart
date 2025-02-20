import 'dart:io';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:contxt/commonutilities.dart';
import 'package:contxt/controllers/pplprespective_controllers.dart';
import 'package:contxt/widgets/audio_widget.dart';
import 'package:contxt/widgets/video_widget.dart';
import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:open_file/open_file.dart';
import 'package:path_provider/path_provider.dart';

class PetitionDetails extends ConsumerWidget {
  final Map<String, dynamic> petition;
  final String petid;

  const PetitionDetails(
      {super.key, required this.petition, required this.petid});

  Future<void> _downloadAndOpenDocument(String url) async {
    // Get a temporary directory for storing the downloaded file
    final tempDir = await getTemporaryDirectory();

    // Create a file in the temporary directory
    final file =
        File('${tempDir.path}/'); // Replace with your desired file extension

    // Download the file
    await Dio().download(url, file.path); // Use Dio for downloads

    // Open the downloaded document
    await OpenFile.open(file.path);
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // Extract the media URLs from the petition data
    final List<dynamic> mediaUrls = petition['mediaUrls'] ?? [];
    final currusr =
        ref.read(pplprespectiveRepositoryProvider).auth.currentUser!.uid;

    return Scaffold(
      appBar: AppBar(
        title: Text(petition['title']),
        actions: [
          if (petition['createdBy'] == currusr)
            IconButton(
              icon: const Icon(Icons.delete, size: 30.0),
              onPressed: () async {
                final String result = await ref
                    .read(pplprespectiveRepositoryProvider)
                    .delPetition(petid);
                if (result == 'Success') {
                  if (context.mounted) {
                    showSnackBar(
                        context: context,
                        content: 'Petition deleted Successfuly');
                    Navigator.pop(context);
                  }
                } else if (result.contains('Failure') && context.mounted) {
                  showSnackBar(
                      context: context,
                      content: 'Failed to delete, please try later');
                }
              },
            )
        ],
      ),
      body: Container(
        width: MediaQuery.of(context).size.width,
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [AppColors.back1, AppColors.back2],
          ),
        ),
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: SingleChildScrollView(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Petition Type
                Row(
                  children: [
                    const Text(
                      'Petition Type: ',
                      style: TextStyle(
                          fontSize: 18.0, fontWeight: FontWeight.bold),
                    ),
                    Text(
                      ' ${petition['petitionType']}',
                      style: const TextStyle(fontSize: 18.0),
                    ),
                  ],
                ),
                const SizedBox(height: 16.0),

                // Description
                const Text(
                  'Description: ',
                  style: TextStyle(fontSize: 18.0, fontWeight: FontWeight.bold),
                ),
                Text(
                  '${petition['description']}',
                  style: const TextStyle(fontSize: 18.0),
                ),
                const SizedBox(height: 16.0),

                // Signatures
                Text(
                  'Signatures: ${petition['signatures'].length}',
                  style: const TextStyle(
                      fontSize: 18.0, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 16.0),

                // Signatures
                Text(
                  'Opposition: ${petition['disagrees'].length}',
                  style: const TextStyle(
                      fontSize: 18.0, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 16.0),

                // Media Section
                if (mediaUrls.isNotEmpty) ...[
                  const Text(
                    'Media:',
                    style:
                        TextStyle(fontSize: 18.0, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 8.0),
                  ...mediaUrls.map((url) {
                    if (url.contains('jpg') ||
                        url.contains('png') ||
                        url.contains('jpeg')) {
                      // Display Image
                      return Padding(
                          padding: const EdgeInsets.only(bottom: 8.0),
                          child: CachedNetworkImage(
                            imageUrl: url,
                            placeholder: (context, url) =>
                                const CircularProgressIndicator(),
                            errorWidget: (context, url, error) =>
                                const Icon(Icons.error),
                          ));
                    } else if (url.contains('mp4') || url.contains('mov')) {
                      // Display Video
                      return Padding(
                        padding: const EdgeInsets.only(bottom: 8.0),
                        child: AspectRatio(
                          aspectRatio: 16 / 9,
                          child: VideoPlayerWidget(videoUrl: url),
                        ),
                      );
                    } else if (url.contains('mp3') || url.contains('wav')) {
                      // Display Audio
                      return Padding(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 150, vertical: 5),
                        child: AudioPlayerWidget(audioUrl: url),
                      );
                    } else {
                      const SizedBox(height: 8.0); // Unsupported media type
                      return TextButton(
                        onPressed: () async {
                          // Download and open the document
                          await _downloadAndOpenDocument(url);
                        },
                        child: const Text(
                            'Preview not available, click here to download media'),
                      );
                    }
                  }),
                ],
                const SizedBox(height: 16.0),
                if (!petition['signatures'].contains(currusr))
                  TextButton(
                      onPressed: () async {
                        final String res = await ref
                            .read(pplprespectiveRepositoryProvider)
                            .petSignorunsign(
                                petid,
                                'Sign',
                                petition['disagrees'].contains(currusr),
                                currusr);
                        if (res == 'Success') {
                          if (context.mounted) {
                            showSnackBar(
                                context: context,
                                content: "You have signed this petition");
                            Navigator.pop(context);
                          }
                        } else {
                          if (context.mounted) {
                            showSnackBar(
                                context: context,
                                content:
                                    "Something went wrong Please try later $res");
                            // Navigator.pop(context);
                          }
                        }
                      },
                      child: const Text(
                        'Sign Petition',
                        style: TextStyle(
                            fontSize: 18.0, fontWeight: FontWeight.bold),
                      )),
                if (!petition['disagrees'].contains(currusr))
                  TextButton(
                      onPressed: () async {
                        final String res = await ref
                            .read(pplprespectiveRepositoryProvider)
                            .petSignorunsign(
                                petid,
                                'unsign',
                                petition['signatures'].contains(currusr),
                                currusr);
                        if (res == 'Success') {
                          if (context.mounted) {
                            showSnackBar(
                                context: context,
                                content: "You have disagreed this petition");
                            Navigator.pop(context);
                          }
                        } else {
                          if (context.mounted) {
                            showSnackBar(
                                context: context,
                                content:
                                    "Something went wrong Please try later");
                          }
                        }
                      },
                      child: const Text(
                        'Disagree',
                        style: TextStyle(
                            fontSize: 18.0, fontWeight: FontWeight.bold),
                      ))
              ],
            ),
          ),
        ),
      ),
    );
  }
}
