// message_model.dart
import 'package:cloud_firestore/cloud_firestore.dart';

// message_model.dart
class TrendTalkChatModel {
  final String ttChatId;
  final String ttChatMsg;
  final DateTime ttChatSntAt;
  final String ttChatSndrId;
  final String ttChatType;
  final bool sendToAll;
  final List ttChatSendTo;
  final String ttChatUrl;

  TrendTalkChatModel({
    required this.ttChatId,
    required this.ttChatMsg,
    required this.ttChatSntAt,
    required this.ttChatSndrId,
    required this.ttChatType,
    required this.sendToAll,
    required this.ttChatSendTo,
    required this.ttChatUrl,
  });

  factory TrendTalkChatModel.fromMap(Map<String, dynamic> data) {
    return TrendTalkChatModel(
      ttChatId: data['ttChatId'] ?? '',
      ttChatMsg: data['ttChatMsg'] ?? '',
      ttChatSntAt: DateTime.parse(data['ttChatSntAt'] ?? ''),
      ttChatSndrId: data['ttChatSndrId'] ?? '',
      ttChatType: data['ttChatType'] ?? '',
      sendToAll: data['sendToAll'] ?? false,
      ttChatSendTo: data['ttChatSendTo'] ?? [],
      ttChatUrl: data['ttChatUrl'] ?? '',
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'ttChatId': ttChatId,
      'ttChatMsg': ttChatMsg,
      'ttChatSntAt': ttChatSntAt.toIso8601String(),
      'ttChatSndrId': ttChatSndrId,
      'ttChatType': ttChatType,
      'sendToAll': sendToAll,
      'ttChatSendTo': ttChatSendTo,
      'ttChatUrl': ttChatUrl,
    };
  }

  factory TrendTalkChatModel.fromDocument(DocumentSnapshot doc) {
    return TrendTalkChatModel(
      ttChatId: doc['ttChatId'],
      ttChatMsg: doc['ttChatMsg'],
      ttChatSntAt: DateTime.parse(doc['ttChatSntAt']),
      ttChatSndrId: doc['ttChatSndrId'],
      ttChatType: doc['ttChatType'],
      sendToAll: doc['sendToAll'],
      ttChatSendTo: doc['ttChatSendTo'],
      ttChatUrl: doc['ttChatUrl'],
    );
  }
}
