import 'dart:io';
import 'package:contxt/controllers/auth/auth_provider.dart';
import 'package:http/http.dart' as http;
import 'package:timeago/timeago.dart' as timeago;
import 'package:cached_network_image/cached_network_image.dart';
import 'package:contxt/commonutilities.dart';
import 'package:contxt/controllers/chatprovider.dart';
import 'package:contxt/widgets/audio_widget.dart';
import 'package:contxt/widgets/video_widget.dart';
import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
// import 'package:image_picker/image_picker.dart';
import 'package:mime/mime.dart';
import 'package:path_provider/path_provider.dart';

class ChatScreen extends ConsumerStatefulWidget {
  final String chatId;
  final String sndrUsrName;
  final String rcvrUsrName;
  final String senderId;
  final String receiverId;
  final String reporteBy;

  const ChatScreen({
    super.key,
    required this.receiverId,
    required this.senderId,
    required this.rcvrUsrName,
    required this.sndrUsrName,
    required this.chatId,
    required this.reporteBy,
  });

  @override
  ConsumerState<ChatScreen> createState() => _ChatScreenState();
}

class _ChatScreenState extends ConsumerState<ChatScreen> {
  final TextEditingController _messageController = TextEditingController();
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final ScrollController _scrollController = ScrollController();
  File? _selectedFile;
  bool isloading = false;
  // bool _showKeyboardOptions = false;

  void _sendMessage() async {
    final String message = _messageController.text.trim();

    if (message.isNotEmpty || _selectedFile != null) {
      // Get the current user's ID
      // final String senderId = widget.senderId;
      String fileUrl = '';
      String emoji = '';

      if (_selectedFile != null) {
        String filetype =
            lookupMimeType(_selectedFile!.path) == ('image/png') ||
                    lookupMimeType(_selectedFile!.path) == ('image/jpeg') ||
                    lookupMimeType(_selectedFile!.path) == ('image/gif')
                ? 'Images'
                : lookupMimeType(_selectedFile!.path) == ('video/mp4')
                    ? 'Video'
                    : lookupMimeType(_selectedFile!.path) == ('audio/mpeg')
                        ? 'Audio'
                        : 'Document';
        fileUrl = await ref.read(authRepositoryProvider).storeFileToFirebase(
            'Chats/${widget.chatId}/$filetype', _selectedFile!);

        if (message.isEmpty) {
          if (filetype != '') {
            emoji = filetype == 'Images'
                ? '📷'
                : filetype == 'Video'
                    ? '🎥'
                    : filetype == 'Audio'
                        ? '🎵'
                        : '📃';
          }
        }
      }

      final String receiverId = widget.receiverId;
      final msgres = await ref.read(chatRepositoryProvider).sendChatsMsgs(
          receiverId,
          'Text',
          message,
          emoji,
          fileUrl,
          true,
          widget.sndrUsrName,
          widget.chatId);
      if (msgres.contains("Failure") && mounted) {
        showSnackBar(context: context, content: msgres);
      }

      // Clear the text field
      _messageController.clear();
      setState(() {
        _selectedFile = null; // Clear selected file after sending
      });

      if (_scrollController.hasClients &&
          _scrollController.position.maxScrollExtent > 0) {
        _scrollController.animateTo(
          _scrollController.position.minScrollExtent,
          duration: const Duration(milliseconds: 500),
          curve: Curves.easeOut,
        );
      }
    }
  }

  Future<void> downloadFile(String fileUrl) async {
    final directory = await getApplicationDocumentsDirectory();
    final filePath = '${directory.path}/${fileUrl.split('/').last}';
    final file = File(filePath);

    // if (await file.exists()) {
    //   if (!context.mounted) return;
    //   ScaffoldMessenger.of(context).showSnackBar(
    //     const SnackBar(content: Text('File already exists')),
    //   );
    //   return;
    // }

    await file.create();
    final response = await http.get(Uri.parse(fileUrl));
    await file.writeAsBytes(response.bodyBytes);
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('File downloaded successfully')),
    );
  }

  Future<void> _pickFile() async {
    FilePickerResult? result = await FilePicker.platform.pickFiles(
      type: FileType.custom,
      allowedExtensions: [
        'jpg',
        'jpeg',
        'png', // Images
        'mp3',
        'wav',
        'ogg', // Audio
        'mp4',
        'webm', // Video
        'pdf',
        'doc',
        'docx',
        'txt',
        'csv', // Documents
      ],
      allowMultiple: false,
    );
    if (result != null) {
      PlatformFile file = result.files[0];
      if (file.size <= 100 * 1024 * 1024) {
        // 100 MB in bytes
        setState(() {
          _selectedFile = File(file.path!);
        });
      } else {
        if (!mounted) return;
        showSnackBar(
            context: context, content: 'File size exceeds 100MB limit');
      }
    }
  }

  void reportusr(bool report) async {
    await ref
        .read(chatRepositoryProvider)
        .reportuser(widget.chatId, widget.senderId, report);
  }

  // Future<void> _pickImage() async {
  //   final pickedFile =
  //       await ImagePicker().pickImage(source: ImageSource.gallery);
  //   if (pickedFile != null) {
  //     setState(() {
  //       _selectedFile = File(pickedFile.path);
  //     });
  //   }
  // }

  // void _toggleKeyboardOptions() {
  //   setState(() {
  //     _showKeyboardOptions = !_showKeyboardOptions;
  //   });
  // }

  @override
  void dispose() {
    _scrollController.dispose(); // Dispose of the controller
    _messageController.dispose(); // Dispose of the message controller
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
          titleSpacing: 0,
          title: Text(widget.rcvrUsrName,
              style:
                  const TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
          actions: [
            TextButton(
              onPressed: () {
                final bool rprtbyme = widget.reporteBy == widget.senderId;
                showDialog(
                  context: context,
                  builder: (BuildContext context) {
                    return AlertDialog(
                      title: Text(rprtbyme ? 'Report user' : 'Withdraw report'),
                      content: SizedBox(
                        height: MediaQuery.of(context).size.height *
                            0.1, // Half the screen height
                        width: MediaQuery.of(context).size.width,
                        child: Center(
                            child: Text(
                          rprtbyme
                              ? 'Do you want to withdraw the report.'
                              : 'After reporting, user won\'t be able to send you message, do you whish to continue',
                          style: const TextStyle(fontSize: 20),
                        )),
                      ),
                      actions: <Widget>[
                        TextButton(
                          onPressed: () {
                            Navigator.of(context).pop(); // Close the dialog
                          },
                          child: const Text('Cancel'),
                        ),
                        TextButton(
                          onPressed: () {
                            reportusr(!rprtbyme);
                            Navigator.of(context).pop();
                            showSnackBar(
                                context: context,
                                content: rprtbyme
                                    ? 'Report rejected'
                                    : "The user is reported, Our team will take necessory action");

                            Navigator.of(context).pop();
                          },
                          child: Text(!rprtbyme ? 'Report' : 'Withdraw'),
                        ),
                      ],
                    );
                  },
                );
              },
              child: Row(
                children: [
                  const Text(
                    "Report",
                    style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                  ),
                  Icon(
                    widget.reporteBy == widget.senderId
                        ? Icons.report_off_outlined
                        : Icons.report_gmailerrorred_outlined,
                    size: 30,
                  ),
                ],
              ),
            )
          ]),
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
        child: Column(
          children: [
            Expanded(
              child: StreamBuilder<QuerySnapshot>(
                stream: _firestore
                    .collection('Chat_Messages')
                    .doc(widget.chatId)
                    .collection('messages')
                    .orderBy('chatSentOn', descending: true)
                    .snapshots(),
                builder: (context, snapshot) {
                  if (snapshot.connectionState == ConnectionState.waiting) {
                    return const Center(child: CircularProgressIndicator());
                  }

                  if (snapshot.hasError) {
                    return Center(child: Text('Error: ${snapshot.error}'));
                  }

                  if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
                    return const Center(child: Text('No messages yet.'));
                  }

                  final messages = snapshot.data!.docs;

                  // Scroll to the bottom when the data changes
                  if (snapshot.data!.docs.isNotEmpty &&
                      _scrollController.hasClients &&
                      _scrollController.position.maxScrollExtent > 0) {
                    _scrollController.animateTo(
                      _scrollController.position.minScrollExtent,
                      duration: const Duration(milliseconds: 500),
                      curve: Curves.easeInOut,
                    );
                  }

                  return ListView.builder(
                    itemCount: messages.length,
                    controller: _scrollController,
                    reverse: true, // Display messages in reverse order
                    itemBuilder: (context, index) {
                      final message =
                          messages[index].data() as Map<String, dynamic>;
                      final isMe =
                          message['chatSentBy'] == _auth.currentUser!.uid;

                      return Align(
                        alignment:
                            isMe ? Alignment.centerRight : Alignment.centerLeft,
                        child: Column(
                          mainAxisAlignment: isMe
                              ? MainAxisAlignment.end
                              : MainAxisAlignment.start,
                          children: [
                            Container(
                              margin: const EdgeInsets.symmetric(
                                  vertical: 4, horizontal: 8),
                              padding: const EdgeInsets.symmetric(
                                  vertical: 8.0, horizontal: 15.0),
                              decoration: BoxDecoration(
                                color: isMe
                                    ? Colors.grey[300]
                                    : const Color.fromARGB(255, 192, 216, 235),
                                borderRadius: isMe
                                    ? const BorderRadius.only(
                                        topLeft: Radius.circular(30.0),
                                        bottomLeft: Radius.circular(30.0),
                                        bottomRight: Radius.circular(30.0))
                                    : const BorderRadius.only(
                                        topRight: Radius.circular(30.0),
                                        bottomLeft: Radius.circular(30.0),
                                        bottomRight: Radius.circular(30.0),
                                      ),
                              ),
                              child: Column(
                                children: [
                                  const SizedBox(
                                    height: 3,
                                  ),
                                  if (message['chatMsgUrl'] != '')
                                    Padding(
                                      padding: const EdgeInsets.only(top: 5.0),
                                      child: message['chatMsgUrl']!
                                              .contains('Image')
                                          ? CachedNetworkImage(
                                              imageUrl: message['chatMsgUrl']!,
                                              placeholder: (context, url) =>
                                                  const CircularProgressIndicator(),
                                              errorWidget:
                                                  (context, url, error) =>
                                                      const Icon(Icons.error),
                                            )
                                          : message['chatMsgUrl']!
                                                  .contains('Video')
                                              ? VideoPlayerWidget(
                                                  videoUrl:
                                                      message['chatMsgUrl'],
                                                )
                                              : message['chatMsgUrl']!
                                                      .contains('Audio')
                                                  ? AudioPlayerWidget(
                                                      audioUrl:
                                                          message['chatMsgUrl'],
                                                    )
                                                  : TextButton(
                                                      onPressed: () async {
                                                        await downloadFile(
                                                            message[
                                                                'chatMsgUrl']);
                                                      },
                                                      child: const Text(
                                                          'Download File'),
                                                    ),
                                    ),
                                  Text(
                                    message['chatMsg'],
                                    style: TextStyle(
                                      fontSize: 18,
                                      color: isMe ? Colors.black : Colors.black,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            Column(
                                mainAxisAlignment: isMe
                                    ? MainAxisAlignment.end
                                    : MainAxisAlignment.start,
                                children: [
                                  Text(timeago.format(
                                      (message['chatSentOn'] as Timestamp)
                                          .toDate())),
                                ])
                            // Text(message['chatSentOn'].toString())
                          ],
                        ),
                      );
                    },
                  );
                },
              ),
            ),
            if (_selectedFile != null)
              SizedBox(
                child: lookupMimeType(_selectedFile!.path) == ('image/png') ||
                        lookupMimeType(_selectedFile!.path) == ('image/jpeg') ||
                        lookupMimeType(_selectedFile!.path) == ('image/gif')
                    ? Container(
                        height: 200,
                        padding: const EdgeInsets.all(10),
                        child: Image.file(_selectedFile!))
                    : lookupMimeType(_selectedFile!.path) == ('video/mp4')
                        ? Container(
                            height: 200,
                            padding: const EdgeInsets.all(10),
                            child: VideoPlayerWidget(videoFile: _selectedFile!))
                        : lookupMimeType(_selectedFile!.path) == ('audio/mpeg')
                            ? AudioPlayerWidget(audiofile: _selectedFile!)
                            : Text(
                                '${_selectedFile!.path.split('/').last} selected',
                                style: const TextStyle(
                                    fontSize: 14,
                                    color: Color.fromARGB(255, 156, 32, 32)),
                              ),
              ),
            // ... (Message input area) ...
            // if (_showKeyboardOptions) ...[
            //   Row(
            //     mainAxisAlignment: MainAxisAlignment.spaceAround,
            //     children: [
            //       IconButton(
            //         icon: const Icon(Icons.emoji_emotions),
            //         onPressed: () {
            //           // Open emoji keyboard
            //         },
            //       ),
            //       IconButton(
            //         icon: const Icon(Icons.attach_file),
            //         onPressed: _pickFile,
            //       ),
            //       IconButton(
            //         icon: const Icon(Icons.image),
            //         onPressed: _pickImage,
            //       ),
            //       AudioRecorderWidget(
            //         onRecordingComplete: (File? recordedFile) {
            //           if (recordedFile != null) {
            //             // Handle the recorded file (e.g., upload, play, or display)
            //             _selectedFile = recordedFile;
            //           } else {
            //             // Handle the case where recording failed
            //             ScaffoldMessenger.of(context).showSnackBar(
            //               const SnackBar(content: Text('Recording failed')),
            //             );
            //           }
            //         },
            //       ),
            //       IconButton(
            //         icon: const Icon(Icons.gif),
            //         onPressed: () {
            //           // Open GIF keyboard
            //         },
            //       ),
            //     ],
            //   ),
            // ],
            // Add your input field and send button here
            Padding(
              padding: const EdgeInsets.all(6.0),
              child: Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: _messageController,
                      maxLines: 4,
                      minLines: 1,
                      decoration: InputDecoration(
                        hintText: 'Type a message...',
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(30),
                          borderSide: const BorderSide(color: Colors.grey),
                        ),
                      ),
                    ),
                  ),
                  if (!isloading)
                    IconButton(
                      icon: const Icon(
                        Icons.send,
                        size: 35,
                      ),
                      onPressed: _sendMessage,
                    ),
                  if (isloading)
                    const SizedBox(
                      width: 2,
                    ),
                  if (isloading)
                    const CircularProgressIndicator(
                      strokeWidth: 2,
                    ),
                  // IconButton(
                  //   icon: _showKeyboardOptions
                  //       ? const Icon(Icons.keyboard_arrow_down)
                  //       : const Icon(Icons.keyboard_arrow_up),
                  //   onPressed: _toggleKeyboardOptions,
                  // ),
                  IconButton(
                      onPressed: _pickFile,
                      icon: const Icon(
                        Icons.file_copy_outlined,
                        size: 30,
                      ))
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
