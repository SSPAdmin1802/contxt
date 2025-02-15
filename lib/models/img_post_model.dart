import 'package:cloud_firestore/cloud_firestore.dart';

class ImgPostModel {
  final String imgPostUrl;
  final String imgPostId;
  final List imgPostDesc;
  final List best;
  final List reports;
  final List good;
  final List angry;
  final List shares;
  final List comments;
  final String uplodrId;
  final String uplodrName;
  final String uplodedTime;
  final String postType;

  ImgPostModel({
    required this.imgPostUrl,
    required this.uplodrId,
    required this.uplodedTime,
    required this.imgPostDesc,
    required this.best,
    required this.reports,
    required this.good,
    required this.angry,
    required this.shares,
    required this.comments,
    required this.imgPostId,
    required this.uplodrName,
    required this.postType,
  });

  factory ImgPostModel.fromDocument(DocumentSnapshot doc) {
    return ImgPostModel(
      imgPostUrl: doc['imgPostUrl'],
      uplodrName: doc['uplodrName'],
      uplodrId: doc['uplodrId'],
      uplodedTime: doc['uplodedTime'],
      imgPostDesc: List.from(doc['imgPostDesc']),
      best: List.from(doc['best']),
      reports: List.from(doc['reports']),
      good: List.from(doc['good']),
      angry: List.from(doc['angry']),
      shares: List.from(doc['shares']),
      comments: List.from(doc['comments']),
      imgPostId: doc['imgPostId'],
      postType: doc['postType'],
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'imgPostUrl': imgPostUrl,
      'uplodrName': uplodrName,
      'uplodrId': uplodrId,
      'uplodedTime': uplodedTime,
      'imgPostDesc': imgPostDesc,
      'best': best,
      'reports': reports,
      'good': good,
      'angry': angry,
      'shares': shares,
      'comments': comments,
      'imgPostId': imgPostId,
      'postType': postType,
    };
  }

  factory ImgPostModel.fromMap(Map<String, dynamic> map) {
    return ImgPostModel(
      uplodrName: map['uplodrName'] ?? '',
      imgPostUrl: map['imgPostUrl'] ?? '',
      uplodrId: map['uplodrId'] ?? '',
      uplodedTime: map['uplodedTime'] ?? '',
      imgPostDesc: List.from(map['imgPostDesc'] ?? ''),
      best: List.from(map['best'] ?? []),
      reports: List.from(map['reports'] ?? []),
      good: List.from(map['good'] ?? []),
      angry: List.from(map['angry'] ?? []),
      shares: List.from(map['shares'] ?? []),
      comments: List.from(map['comments'] ?? []),
      imgPostId: map['imgPostId'] ?? '',
      postType: map['postType'] ?? '',
    );
  }
}
