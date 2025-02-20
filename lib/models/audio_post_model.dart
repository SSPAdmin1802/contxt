import 'package:cloud_firestore/cloud_firestore.dart';

class AdoPostModel {
  final String adoPostId;
  final List adoPostDesc;
   final String adoImgUrl;
  final String adoPostUrl;
  final String uploadedTime;
  final String uplodrId;
  final String postType;
  final List best;
  final List reports;
  final List good;
  final List angry;
  final List shares;
  final List comments;
  final String adoData;

  AdoPostModel({
    required this.uplodrId,
    required this.adoPostUrl,
    required this.adoImgUrl,
    required this.uploadedTime,
    required this.best,
    required this.reports,
    required this.good,
    required this.angry,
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
      adoImgUrl: data['adoImgUrl'] ?? '',
      adoPostUrl: data['adoPostUrl'] ?? '',
      uploadedTime: data['uploadedTime'] ?? '',
      best: List.from(data['best']),
      reports: List.from(data['reports']),
      good: List.from(data['good']),
      angry: List.from(data['angry']),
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
      best: List.from(doc['best'] ?? []),
      reports: List.from(doc['reports'] ?? []),
      good: List.from(doc['good'] ?? []),
      angry: List.from(doc['angry'] ?? []),
      shares: List.from(doc['shares']),
      comments: List.from(doc['comments']),
      postType: doc['postType'],
      adoImgUrl: doc['adoImgUrl'],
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
      'best': best,
      'reports': reports,
      'good': good,
      'angry': angry,
      'shares': shares,
      'comments': comments,
      'postType': postType,
      'adoImgUrl': adoImgUrl,
      'adoPostUrl': adoPostUrl,
      'adoPostId': adoPostId,
      'adoPostDesc': adoPostDesc,
      'uploadedTime': uploadedTime,
      'adoData': adoData,
    };
  }
}
