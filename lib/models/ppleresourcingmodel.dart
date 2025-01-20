import 'package:cloud_firestore/cloud_firestore.dart';

class PeopleResourcingModel {
  final String resoucingId;
  final String resoucingName;
  final String resoucingDescription;
  final String createdBy;
  final DateTime createdAt;
  final String? imageUrl;
  final String lastMessageSentBy;
  final String lastMessageText;
  final List members;
  final List messages;
  final List reports;
  final List likes;
  final List dislikes;

  PeopleResourcingModel({
    required this.resoucingId,
    required this.resoucingName,
    required this.resoucingDescription,
    required this.createdBy,
    required this.createdAt,
    this.imageUrl,
    required this.lastMessageSentBy,
    required this.lastMessageText,
    required this.members,
    required this.messages,
    required this.reports,
    required this.likes,
    required this.dislikes,
  });

  factory PeopleResourcingModel.fromMap(Map<String, dynamic> data) {
    return PeopleResourcingModel(
      resoucingId: data['resoucingId'] ?? '',
      resoucingName: data['resoucingName'] ?? '',
      resoucingDescription: data['resoucingDescription'] ?? '',
      createdBy: data['createdBy'] ?? '',
      createdAt: data['createdAt'] ?? '',
      imageUrl: data['imageUrl'] ?? '',
      lastMessageSentBy: data['lastMessageSentBy'] ?? '',
      lastMessageText: data['lastMessageText'] ?? '',
      members: List.from(data['members'] ?? []),
      messages: List.from(data['messages'] ?? []),
      reports: List.from(data['reports'] ?? []),
      likes: List.from(data['likes'] ?? []),
      dislikes: List.from(data['dislikes'] ?? []),
    );
  }

  factory PeopleResourcingModel.fromDocument(DocumentSnapshot doc) {
    return PeopleResourcingModel(
      resoucingId: doc['resoucingId'],
      resoucingName: doc['resoucingName'],
      resoucingDescription: doc['resoucingDescription'],
      createdBy: doc['createdBy'],
      createdAt: doc['createdAt'],
      imageUrl: doc['imageUrl'],
      lastMessageSentBy: doc['lastMessageSentBy'],
      lastMessageText: doc['lastMessageText'],
      members: List.from(doc['members']),
      messages: List.from(doc['messages']),
      reports: List.from(doc['reports']),
      likes: List.from(doc['likes']),
      dislikes: List.from(doc['dislikes']),
    );
  }
  Map<String, dynamic> toMap() {
    return {
      'resoucingId': resoucingId,
      'resoucingName': resoucingName,
      'resoucingDescription': resoucingDescription,
      'createdBy': createdBy,
      'createdAt': createdAt,
      'imageUrl': imageUrl,
      'lastMessageSentBy': lastMessageSentBy,
      'lastMessageText': lastMessageText,
      'members': members,
      'messages': messages,
      'reports': reports,
      'likes': likes,
      'dislikes': dislikes
    };
  }
}
