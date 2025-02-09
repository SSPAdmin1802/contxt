import 'package:cloud_firestore/cloud_firestore.dart';

class ChatsListModel {
  final String chatId;
  final List users;
  final List user1;
  final List user2;
  final String lastmsg;
  final String lastMsgSentBy;
  final Timestamp lastMsgSentOn;
  final bool isAnonymus;
  final String anonymusFor;

  ChatsListModel({
    required this.chatId,
    required this.users,
    required this.user1,
    required this.user2,
    required this.lastmsg,
    required this.lastMsgSentOn,
    required this.anonymusFor,
    required this.isAnonymus,
    required this.lastMsgSentBy
  });

  factory ChatsListModel.fromMap(Map<String, dynamic> map) {
    return ChatsListModel(
      chatId: map['chatId'],
      users: List.from(map['users']),
      user1: map['user1'],
      user2: map['user2'],
      lastmsg: map['lastmsg'],
      lastMsgSentOn: map['lastMsgSentOn'],
      anonymusFor: map['anonymusFor'],
      isAnonymus: map['isAnonymus'],
      lastMsgSentBy: map['lastMsgSentBy'],
    );
  }
  Map<String, dynamic> toJson() {
    return {
      'chatId': chatId,
      'users': users,
      'user1': user1,
      'user2': user2,
      'lastmsg': lastmsg,
      'lastMsgSentOn': lastMsgSentOn,
      'anonymusFor': anonymusFor,
      'isAnonymus': isAnonymus,
      'lastMsgSentBy': lastMsgSentBy,
    };
  }
}
