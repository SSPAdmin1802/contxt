import 'package:cloud_firestore/cloud_firestore.dart';

class VdoPostModel {
  final String vdoPostId;
  final List vdoPostDesc;
  final String vdoPostUrl;
  final String uploadedTime;
  final String uplodrId;
  final String postType;
  final List likes;
  final List shares;
  final List comments;

  VdoPostModel({
    required this.uplodrId,
    required this.vdoPostUrl,
    required this.uploadedTime,
    required this.likes,
    required this.shares,
    required this.vdoPostId,
    required this.vdoPostDesc,
    required this.comments,
    required this.postType,
  });

  factory VdoPostModel.fromMap(Map<String, dynamic> data) {
    return VdoPostModel(
      uplodrId: data['uplodrId'] ?? '',
      vdoPostUrl: data['vdoPostUrl'] ?? '',
      uploadedTime: data['uploadedTime'] ?? '',
      likes: List.from(data['likes'] ?? []),
      shares: List.from(data['shares'] ?? []),
      comments: List.from(data['comments'] ?? []),
      vdoPostId: data['vdoPostId'] ?? '',
      vdoPostDesc: List.from(data['vdoPostDesc'] ?? []),
      postType: data['postType'] ?? '',
    );
  }

  factory VdoPostModel.fromDocument(DocumentSnapshot doc) {
    return VdoPostModel(
      uplodrId: doc['uplodrId'],
      likes: List.from(doc['likes']),
      shares: List.from(doc['shares']),
      comments: List.from(doc['comments']),
      postType: doc['postType'],
      vdoPostUrl: doc['vdoPostUrl'],
      vdoPostId: doc['vdoPostId'],
      vdoPostDesc: List.from(doc['vdoPostDesc']),
      uploadedTime: doc['uploadedTime'],
    );
  }
  Map<String, dynamic> toMap() {
    return {
      'uplodrId': uplodrId,
      'likes': likes,
      'shares': shares,
      'comments': comments,
      'postType': postType,
      'vdoPostUrl': vdoPostUrl,
      'vdoPostId': vdoPostId,
      'vdoPostDesc': vdoPostDesc,
      'uploadedTime': uploadedTime,
    };
  }
}
