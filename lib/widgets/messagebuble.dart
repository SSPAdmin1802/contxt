import 'dart:io';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:contxt/widgets/audio_widget.dart';
import 'package:contxt/widgets/video_widget.dart';
import 'package:flutter/material.dart';
import 'package:path_provider/path_provider.dart';

class MessageBubble extends StatelessWidget {
  final String sender;
  final String text;
  final String? fileUrl;
  final bool isMe;

  const MessageBubble(
      {super.key,
      required this.sender,
      required this.text,
      this.fileUrl,
      required this.isMe});

  get http => null;

  @override
  Widget build(BuildContext context) {
    Future<void> downloadFile(String fileUrl) async {
      final directory = await getApplicationDocumentsDirectory();
      final filePath = '${directory.path}/${fileUrl.split('/').last}';
      final file = File(filePath);

      if (await file.exists()) {
        if (!context.mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('File already exists')),
        );
        return;
      }

      await file.create();
      final response = await http.get(Uri.parse(fileUrl));
      await file.writeAsBytes(response.bodyBytes);
      if (!context.mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('File downloaded successfully')),
      );
    }

    return Padding(
      padding: const EdgeInsets.all(5.0),
      child: Column(
        crossAxisAlignment:
            isMe ? CrossAxisAlignment.end : CrossAxisAlignment.start,
        children: [
          Text(
            sender,
            style: const TextStyle(
              fontSize: 14.0,
              color: Colors.black54,
            ),
          ),
          Material(
            borderRadius: isMe
                ? const BorderRadius.only(
                    topLeft: Radius.circular(20.0),
                    bottomLeft: Radius.circular(20.0),
                    bottomRight: Radius.circular(20.0))
                : const BorderRadius.only(
                    topRight: Radius.circular(20.0),
                    bottomLeft: Radius.circular(20.0),
                    bottomRight: Radius.circular(20.0),
                  ),
            elevation: 5.0,
            color: isMe ? const Color.fromARGB(255, 232, 212, 192) : Colors.grey[300],
            child: Padding(
              padding:
                  const EdgeInsets.symmetric(vertical: 10.0, horizontal: 20.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    text,
                    style:const TextStyle(
                      fontSize: 18.0,
                      color:  Colors.black,
                    ),
                  ),
                  if (fileUrl != null)
                    Padding(
                      padding: const EdgeInsets.only(top: 5.0),
                      child: fileUrl!.contains('image')
                          ? CachedNetworkImage(
                              imageUrl: fileUrl!,
                              placeholder: (context, url) =>
                                  const CircularProgressIndicator(),
                              errorWidget: (context, url, error) =>
                                  const Icon(Icons.error),
                            )
                          : fileUrl!.contains('video')
                              ? VideoPlayerWidget(
                                  videoUrl: fileUrl,
                                )
                              : fileUrl!.contains('audio')
                                  ? AudioPlayerWidget(
                                      audioUrl: fileUrl,
                                    )
                                  : TextButton(
                                      onPressed: () async {
                                        await downloadFile(fileUrl!);
                                      },
                                      child: const Text('Download File'),
                                    ),
                    ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
