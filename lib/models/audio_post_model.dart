import 'package:cloud_firestore/cloud_firestore.dart';

class AdoPostModel {
  final String adoPostId;
  final List adoPostDesc;
  final String adoPostUrl;
  final String uploadedTime;
  final String uplodrId;
  final String postType;
  final List likes;
  final List shares;
  final List comments;
  final String adoData;

  AdoPostModel({
    required this.uplodrId,
    required this.adoPostUrl,
    required this.uploadedTime,
    required this.likes,
    required this.shares,
    required this.adoPostId,
    required this.adoPostDesc,
    required this.comments,
    required this.postType,
    required this.adoData,
  });

  factory AdoPostModel.fromMap(Map<String, dynamic> data) {
    return AdoPostModel(
      uplodrId: data['uplodrId'] ?? '',
      adoPostUrl: data['adoPostUrl'] ?? '',
      uploadedTime: data['uploadedTime'] ?? '',
      likes: List.from(data['likes'] ?? []),
      shares: List.from(data['shares'] ?? []),
      comments: List.from(data['comments'] ?? []),
      adoPostId: data['adoPostId'] ?? '',
      adoPostDesc: List.from(data['adoPostDesc'] ?? []),
      postType: data['postType'] ?? '',
        adoData: data['adoData'] ?? '',
    );
  }

  factory AdoPostModel.fromDocument(DocumentSnapshot doc) {
    return AdoPostModel(
      uplodrId: doc['uplodrId'],
      likes: List.from(doc['likes']),
      shares: List.from(doc['shares']),
      comments: List.from(doc['comments']),
      postType: doc['postType'],
      adoPostUrl: doc['adoPostUrl'],
      adoPostId: doc['adoPostId'],
      adoPostDesc: List.from(doc['adoPostDesc']),
      uploadedTime: doc['uploadedTime'],
      adoData: doc['adoData'],
    );
  }
  Map<String, dynamic> toMap() {
    return {
      'uplodrId': uplodrId,
      'likes': likes,
      'shares': shares,
      'comments': comments,
      'postType': postType,
      'adoPostUrl': adoPostUrl,
      'adoPostId': adoPostId,
      'adoPostDesc': adoPostDesc,
      'uploadedTime': uploadedTime,
       'adoData': adoData,
    };
  }
}
