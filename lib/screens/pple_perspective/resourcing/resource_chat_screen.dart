import 'package:audioplayers/audioplayers.dart';
import 'package:contxt/commonutilities.dart';
import 'package:contxt/models/user_model.dart';
import 'package:contxt/controllers/pplprespective_controllers.dart';
import 'package:contxt/widgets/audio_widget.dart';
import 'package:contxt/widgets/messagebuble.dart';
import 'package:contxt/widgets/video_widget.dart';
import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'dart:io';
import 'package:file_picker/file_picker.dart'; // For file selection
import 'package:mime/mime.dart';
import '../../../widgets/appbar.dart';
import 'res_pplemang.dart';

class ChatScreen extends ConsumerStatefulWidget {
  final dynamic grpdata;
  final String groupId;
  final String groupName;
  final String groupDescription;
  final Contxtuser userData;

  const ChatScreen(
      {super.key,
      required this.groupId,
      required this.groupName,
      required this.groupDescription,
      required this.userData,
      required this.grpdata});

  @override
  ConsumerState<ChatScreen> createState() => _ChatScreenState();
}

class _ChatScreenState extends ConsumerState<ChatScreen> {
  final _firestore = FirebaseFirestore.instance;
  // final _auth = FirebaseAuth.instance;
  final _messageController = TextEditingController();
  final ScrollController _scrollController = ScrollController();
  // final _formKey = GlobalKey<FormState>();

  final String _selectedRecipient = 'All';
  // List<String> _recipients = ['All'];
  // String? _selectedKeyboardType = 'normal';
  File? _selectedFile;
  bool _showDescription = false;
  // bool _showKeyboardOptions = false;
  AudioPlayer? _audioPlayer;
  bool isloading = false;

  @override
  void dispose() {
    _messageController.dispose();
    _scrollController.dispose();
    _audioPlayer?.dispose();
    super.dispose();
  }

  Future<void> _sendMessage() async {
    if (_messageController.text.isNotEmpty || _selectedFile != null) {
      setState(() {
        isloading = true;
      });
      final String result = await ref
          .read(pplprespectiveRepositoryProvider)
          .sendResourcingMessages(_selectedFile, widget.groupId,
              _messageController.text, _selectedRecipient);
      // Send text or file message
      if (result == 'Success') {
        _messageController.clear();
        setState(() {
          _selectedFile = null;
          isloading = false; // Clear selected file after sending
        });

        _scrollController.animateTo(
          _scrollController.position.maxScrollExtent,
          duration: const Duration(milliseconds: 300),
          curve: Curves.easeOut,
        );
      } else {
        setState(() {
          isloading = false;
        });
        if (mounted) {
          showSnackBar(context: context, content: 'Something went wrong');
        }
      }
    }
  }

  Future<void> _pickFile() async {
    FilePickerResult? result = await FilePicker.platform
        .pickFiles(type: FileType.custom, allowedExtensions: [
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
      'csv',
    ]);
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
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: GradientAppBar(
        colors: const [AppColors.back1, AppColors.back2],
        title: Text(widget.groupName),
        actions: [
          if (widget.grpdata['createdBy'] == widget.userData.usrName)
            IconButton(
                onPressed: () {
                  Navigator.of(context).push(MaterialPageRoute(
                    builder: (context) => GroupManagementScreen(
                      grpdet: widget.grpdata,
                      curusr: widget.userData,
                    ),
                  ));
                },
                icon: const Icon(Icons.people_alt))
        ],
      ),
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              Color(0xfff9f7f3),
              Color(0xfff9f7f3),
            ],
          ),
        ),
        child: Column(
          children: [
            Expanded(
              child: Stack(
                children: [
                  // Chat Message Area (scrollable)
                  SingleChildScrollView(
                    child: StreamBuilder<QuerySnapshot>(
                      stream: _firestore
                          .collection('Resourcing_chats')
                          .doc(widget.groupId)
                          .collection('messages')
                          .orderBy('timestamp', descending: true)
                          .snapshots(),
                      builder: (context, snapshot) {
                        if (!snapshot.hasData) {
                          return const Center(
                              child: CircularProgressIndicator());
                        }
                        final messages = snapshot.data!.docs;
                        List<MessageBubble> messageBubbles = [];
                        for (var message in messages) {
                          final messageText = message['messageText'];
                          final messageSender = message['sender'];
                          final messageFileUrl = message['fileUrl'];

                          final messageBubble = MessageBubble(
                            sender: messageSender,
                            text: messageText,
                            fileUrl: messageFileUrl,
                            isMe: widget.userData.usrName == messageSender,
                          );
                          messageBubbles.add(messageBubble);
                        }
                        return Column(
                          children: [
                            const SizedBox(
                              height: 50,
                            ),
                            ListBody(
                              children: messageBubbles,
                            ),
                          ],
                        );
                      },
                    ),
                  ),

                  AnimatedPositioned(
                    duration: const Duration(milliseconds: 300),
                    top: 0,
                    right: 0,
                    left: 0,
                    child: GestureDetector(
                      onTap: () {
                        setState(() {
                          _showDescription = !_showDescription;
                        });
                      },
                      child: Container(
                        padding: const EdgeInsets.all(16.0),
                        decoration: const BoxDecoration(
                          // color: Color.fromARGB(255, 237, 233, 233),
                          gradient: LinearGradient(
                            begin: Alignment.topCenter,
                            end: Alignment.bottomCenter,
                            colors: [
                              Color(0xfff9f7f3),
                              Color.fromARGB(186, 225, 157, 157),
                            ],
                          ),
                          borderRadius: BorderRadius.only(
                              bottomLeft: Radius.circular(20),
                              bottomRight: Radius.circular(20)),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.center,
                          children: [
                            Text(
                              'Description',
                              style: TextStyle(
                                color: Colors.grey[800],
                                fontSize: 16.0,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            if (_showDescription)
                              SingleChildScrollView(
                                child: Padding(
                                  padding: const EdgeInsets.only(top: 8.0),
                                  child: Text(
                                    widget.groupDescription,
                                    style: TextStyle(
                                      color: Colors.grey[800],
                                      fontSize: 14.0,
                                    ),
                                  ),
                                ),
                              ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ],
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

            Padding(
              padding: const EdgeInsets.all(8.0),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: [
                  Expanded(
                    child: TextField(
                      controller: _messageController,
                      minLines: 1,
                      maxLines: 4, // Allow multiple lines
                      decoration: const InputDecoration(
                        labelText: 'Enter message',
                        border: OutlineInputBorder(), // Add border
                      ),
                    ),
                  ),
                  if (!isloading)
                    IconButton(
                      icon: const Icon(
                        Icons.send,
                        size: 40,
                      ),
                      onPressed: _sendMessage,
                    ),
                  if (isloading)
                    const SizedBox(
                      width: 1,
                    ),
                  if (isloading)
                    const CircularProgressIndicator(
                      color: Color.fromARGB(255, 249, 90, 46),
                    ),
                  IconButton(
                    icon: const Icon(
                      Icons.file_copy_outlined,
                      size: 40,
                    ),
                    onPressed: _pickFile,
                  ),
                  // IconButton(
                  //   icon: _showKeyboardOptions
                  //       ? const Icon(Icons.keyboard_arrow_down)
                  //       : const Icon(Icons.keyboard_arrow_up),
                  //   onPressed: _toggleKeyboardOptions,
                  // ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
