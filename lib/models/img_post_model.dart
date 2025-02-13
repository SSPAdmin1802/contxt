import 'package:cloud_firestore/cloud_firestore.dart';

class ImgPostModel {
  final String imgPostUrl;
  final String imgPostId;
  final List imgPostDesc;
  final List likes;
  final List shares;
  final List comments;
  final String uplodrId;
  final String uplodedTime;
  final String postType;

  ImgPostModel({
    required this.imgPostUrl,
    required this.uplodrId,
    required this.uplodedTime,
    required this.imgPostDesc,
    required this.likes,
    required this.shares,
    required this.comments,
    required this.imgPostId,
    required this.postType,
  });

  factory ImgPostModel.fromDocument(DocumentSnapshot doc) {
    return ImgPostModel(
      imgPostUrl: doc['imgPostUrl'],
      uplodrId: doc['uplodrId'],
      uplodedTime: doc['uplodedTime'],
      imgPostDesc: List.from(doc['imgPostDesc']),
      likes: List.from(doc['likes']),
      shares: List.from(doc['shares']),
      comments: List.from(doc['comments']),
      imgPostId: doc['imgPostId'],
      postType: doc['postType'],
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'imgPostUrl': imgPostUrl,
      'uplodrId': uplodrId,
      'uplodedTime': uplodedTime,
      'imgPostDesc': imgPostDesc,
      'likes': likes,
      'shares': shares,
      'comments': comments,
      'imgPostId': imgPostId,
      'postType': postType,
    };
  }

  factory ImgPostModel.fromMap(Map<String, dynamic> map) {
    return ImgPostModel(
      imgPostUrl: map['imgPostUrl'] ?? '',
      uplodrId: map['uplodrId'] ?? '',
      uplodedTime: map['uplodedTime'] ?? '',
      imgPostDesc: List.from(map['imgPostDesc'] ?? ''),
      likes: List.from(map['likes'] ?? []),
      shares: List.from(map['shares'] ?? []),
      comments: List.from(map['comments'] ?? []),
      imgPostId: map['imgPostId'] ?? '',
      postType: map['postType'] ?? '',
    );
  }
}
