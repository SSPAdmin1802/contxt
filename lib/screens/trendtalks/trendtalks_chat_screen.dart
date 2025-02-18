import 'dart:io';
import 'package:contxt/commonutilities.dart';
import 'package:contxt/controllers/trendtalks/trendtalk_provider.dart';
import 'package:contxt/models/trendtalk_chat_model.dart';
import 'package:contxt/widgets/appbar.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:timeago/timeago.dart' as timeago;

class TTChatScreen extends ConsumerStatefulWidget {
  const TTChatScreen({
    super.key,
  });

  @override
  ConsumerState<TTChatScreen> createState() => _TTChatScreenState();
}

class _TTChatScreenState extends ConsumerState<TTChatScreen> {
  final TextEditingController _controller = TextEditingController();
  File? msgfile;
  late String currentUserId;
  final DateTime today = DateTime.now();
  late String ttId = 'TT${today.day}-${today.month}-${today.year}';
  late String ttName = 'TT${today.day}/${today.month}';

  @override
  void initState() {
    super.initState();
    currentUserId = FirebaseAuth.instance.currentUser!.uid;
  }

  void _sendMessage() async {
    if (_controller.text.isNotEmpty) {
      final String msgres = await ref
          .read(trendtalksRepositoryProvider)
          .sendTTMsg(ttId, _controller.text, currentUserId, 'Text', true, [],
              msgfile, ttName);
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
      appBar: GradientAppBar(
        colors: const [
          Color(0xffFFFFFF),
          Color(0xff71c3f7),
        ],
        title: Text(
          'Trend Talks: $ttName',
          style: const TextStyle(
            fontSize: 22,
            fontWeight: FontWeight.bold,
            color: Color.fromARGB(239, 234, 76, 9),
          ),
        ),
      ),
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              Color(0xff71c3f7),
              Color(0xff58a2e0),
              Color(0xfff6f6f6),
            ],
          ),
        ),
        child: Column(
          children: [
            Expanded(
              child: StreamBuilder<QuerySnapshot>(
                stream: FirebaseFirestore.instance
                    .collection('TrendTalks')
                    .doc(ttId)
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
                          currentUserId; // Check if the message is sent by the current user

                      return Card(
                        margin: const EdgeInsets.symmetric(
                            vertical: 5, horizontal: 10),
                        color: isMe
                            ? const Color.fromARGB(228, 148, 190, 223)
                            : const Color.fromARGB(131, 255, 222, 169),
                        child: Padding(
                          padding: const EdgeInsets.all(10.0),
                          child: Column(
                            crossAxisAlignment: isMe
                                ? CrossAxisAlignment.end
                                : CrossAxisAlignment.start,
                            children: [
                              Text(
                                message.ttChatMsg,
                                style: const TextStyle(
                                    fontSize: 20,
                                    color: Color.fromARGB(255, 0, 0, 0)),
                              ),
                              const SizedBox(height: 5),
                              Text(
                                timeago.format(DateTime.parse(message
                                    .ttChatSntAt
                                    .toString())), // Displaying the timestamp
                                style: const TextStyle(
                                    fontSize: 12,
                                    color: Color.fromARGB(255, 0, 0, 0)),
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
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: [
                  Expanded(
                    child: TextField(
                      controller: _controller,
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
                  IconButton(
                    icon: const Icon(
                      Icons.send,
                      size: 40,
                    ),
                    onPressed: _sendMessage,
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
