import 'package:contxt/models/samvadchats.dart';
import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class MessageInput extends StatelessWidget {
  final String userId;
  final String chatId;
  final String prtnrId;
  final TextEditingController _controller = TextEditingController();

  MessageInput(
      {super.key,
      required this.userId,
      required this.prtnrId,
      required this.chatId});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: TextField(
            controller: _controller,
            decoration: const InputDecoration(
              hintText: 'Type a message...',
              border: OutlineInputBorder(),
            ),
          ),
        ),
        IconButton(
          icon: const Icon(Icons.send),
          onPressed: () {
            sendMessage(userId, _controller.text);
            _controller.clear();
          },
        ),
      ],
    );
  }

  void sendMessage(String userId, String message) {
    if (message.isNotEmpty) {
      SamvadChats chat = SamvadChats(
          chatId: chatId,
          chatSentOn: DateTime.now(),
          chatMsg: message,
          chatType: "Text",
          chatSentBy: userId,
          chatSentTo: prtnrId,
          chatMsgUrl: '');
      FirebaseFirestore.instance
          .collection('AnamChats')
          .doc(chatId)
          .collection('chats')
          .add(chat.toMap());
    }
  }
}
