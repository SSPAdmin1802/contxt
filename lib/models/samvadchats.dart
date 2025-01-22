import 'package:cloud_firestore/cloud_firestore.dart';

class ChatModel {
  final String chatId;
  final DateTime chatSentOn;
  final String chatMsg;
  final String chatType;
  final String chatSentBy;
  final String chatSentTo;
  final String chatMsgUrl;
  final bool sentAsAnnonymus;

  ChatModel({
    required this.chatId,
    required this.chatSentOn,
    required this.chatMsg,
    required this.chatType,
    required this.chatSentBy,
    required this.chatSentTo,
    required this.chatMsgUrl,
    this.sentAsAnnonymus = false
  });

  Map<String, dynamic> toMap() {
    return {
      'chatId': chatId,
      'chatSentOn': chatSentOn,
      'chatMsg': chatMsg,
      'chatType': chatType,
      'chatSentBy': chatSentBy,
      'chatSentTo': chatSentTo,
      'chatMsgUrl': chatMsgUrl,
      'sentAsAnnonymus': sentAsAnnonymus
    };
  }

  factory ChatModel.fromMap(Map<String, dynamic> map) {
    return ChatModel(
      chatId: map['chatId'] ?? '',
      chatSentOn: DateTime.parse(map['ttCreatedOn'] ?? ''),
      chatMsg: map['chatMsg'] ?? '',
      chatType: map['chatType'] ?? '',
      chatSentBy: map['chatSentBy'] ?? '',
      chatSentTo: map['chatSentTo'] ?? '',
      chatMsgUrl: map['chatMsgUrl'] ?? '',
      sentAsAnnonymus: map['sentAsAnnonymus'] ?? false
    );
  }

  factory ChatModel.fromDocument(DocumentSnapshot doc) {
    return ChatModel(
      chatId: doc['chatId'],
      chatSentOn: DateTime.parse(doc['chatSentOn']),
      chatMsg: doc['chatMsg'],
      chatType: doc['chatType'],
      chatSentBy: doc['chatSentBy'],
      chatSentTo: doc['chatSentTo'],
      chatMsgUrl: doc['chatMsgUrl'],
      sentAsAnnonymus: doc['sentAsAnnonymus'],
    );
  }
}
