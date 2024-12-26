// chat_screen.dart
import 'dart:io';

import 'package:contxt/commonutilities.dart';
import 'package:contxt/controllers/trendtalks/trendtalk_provider.dart';
import 'package:contxt/models/trendtalk_chat_model.dart';
import 'package:contxt/models/trendtalk_model.dart';
import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class ChatScreen extends ConsumerStatefulWidget {
  final TrendTalksModel ttdet;
  final String currentUserId;

  const ChatScreen(
      {super.key, required this.ttdet, required this.currentUserId});

  @override
  ConsumerState<ChatScreen> createState() => _ChatScreenState();
}

class _ChatScreenState extends ConsumerState<ChatScreen> {
  final TextEditingController _controller = TextEditingController();
  File? msgfile;

  void _sendMessage() async {
    if (_controller.text.isNotEmpty) {
      final String msgres = await ref
          .read(trendtalksRepositoryProvider)
          .sendTTMsg(widget.ttdet.ttId, _controller.text, widget.currentUserId,
              'Text', true, [], msgfile, widget.ttdet.ttName);
      if (msgres == 'failure' && mounted) {
        showSnackBar(context: context, content: 'failed to send message');
        return;
      }
      _controller.clear();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.ttdet.ttName),
      ),
      body: Column(
        children: [
          Expanded(
            child: StreamBuilder<QuerySnapshot>(
              stream: FirebaseFirestore.instance
                  .collection('TrendTalks')
                  .doc(widget.ttdet.ttId)
                  .collection('TrendTalkChats')
                  .orderBy('ttChatSntAt', descending: true)
                  .snapshots(),
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const Center(child: CircularProgressIndicator());
                }

                if (snapshot.hasError) {
                  return Center(child: Text('Error: ${snapshot.error}'));
                }

                if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
                  return const Center(child: Text('No messages available.'));
                }

                final messages = snapshot.data!.docs.map((doc) {
                  return TrendTalkChatModel.fromMap(
                      doc.data() as Map<String, dynamic>);
                }).toList();

                return ListView.builder(
                  reverse: true,
                  itemCount: messages.length,
                  itemBuilder: (context, index) {
                    final message = messages[index];
                    final isMe = message.ttChatSndrId ==
                        widget
                            .currentUserId; // Check if the message is sent by the current user

                    return Card(
                      margin: const EdgeInsets.symmetric(
                          vertical: 5, horizontal: 10),
                      color: isMe
                          ? Colors.blue[100]
                          : Colors.grey[300], // Different background color
                      child: Padding(
                        padding: const EdgeInsets.all(10.0),
                        child: Column(
                          crossAxisAlignment: isMe
                              ? CrossAxisAlignment.end
                              : CrossAxisAlignment.start,
                          children: [
                            Text(
                              message.ttChatMsg,
                              style: const TextStyle(fontSize: 16),
                            ),
                            const SizedBox(height: 5),
                            Text(
                              '${message.ttChatSntAt}'
                                , // Displaying the timestamp
                              style: const TextStyle(
                                  fontSize: 10, color: Colors.black54),
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                );
              },
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(8.0),
            child: Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _controller,
                    decoration:
                        const InputDecoration(labelText: 'Send a message...'),
                  ),
                ),
                IconButton(
                  icon: const Icon(Icons.send),
                  onPressed: _sendMessage,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
