import 'package:cloud_firestore/cloud_firestore.dart';

class TrendTalksModel {
  final String ttId;
  final String ttName;
  final DateTime ttCreatedOn;
  final String ttDesc;
  final String ttProfImg;
  final List ttMembrs;
  final List ttEvnts;
  final bool isPrivateTT;
  final String ttCreaterId;
  final List ttAdmins;
  final int ttChatCount;
  final bool isTTSuspended;
  final List ttBlockedUsersId;
  final List ttAnnonUserslist;

  TrendTalksModel({
    required this.ttId,
    required this.ttName,
    required this.ttCreatedOn,
    required this.ttDesc,
    required this.ttProfImg,
    required this.ttMembrs,
    required this.ttEvnts,
    required this.isPrivateTT,
    required this.ttCreaterId,
    required this.ttAdmins,
    required this.ttChatCount,
    required this.isTTSuspended,
    required this.ttBlockedUsersId,
    required this.ttAnnonUserslist,
  });

  Map<String, dynamic> toMap() {
    return {
      'ttId': ttId,
      'ttName': ttName,
      'ttCreatedOn': ttCreatedOn.toIso8601String(),
      'ttDesc': ttDesc,
      'ttProfImg': ttProfImg,
      'ttMembrs': ttMembrs,
      'ttEvnts': ttEvnts,
      'isPrivateTT': isPrivateTT,
      'ttCreaterId': ttCreaterId,
      'ttAdmins': ttAdmins,
      'ttChatCount': ttChatCount,
      'isTTSuspended': isTTSuspended,
      'ttBlockedUsersId': ttBlockedUsersId,
      'ttAnnonUserslist': ttAnnonUserslist,
    };
  }

  factory TrendTalksModel.fromMap(Map<String, dynamic> map) {
    return TrendTalksModel(
      ttId: map['ttId'] ?? '',
      ttName: map['ttName'] ?? '',
      ttCreatedOn: DateTime.parse(map['ttCreatedOn'] ?? ''),
      ttDesc: map['ttDesc'] ?? '',
      ttProfImg: map['ttProfImg'] ?? '',
      ttMembrs: List.from(map['ttMembrs'] ?? []),
      ttEvnts: List.from(map['ttEvnts'] ?? []),
      isPrivateTT: map['isPrivateTT'] ?? false,
      ttCreaterId: map['ttCreaterId'] ?? '',
      ttAdmins: List.from(map['ttAdmins'] ?? []),
      ttChatCount: map['ttChatCount'] ?? 0,
      isTTSuspended: map['isTTSuspended'] ?? false,
      ttBlockedUsersId: List.from(map['ttBlockedUsersId'] ?? []),
      ttAnnonUserslist: List.from(map['ttAnnonUserslist'] ?? []),
    );
  }

  factory TrendTalksModel.fromDocument(DocumentSnapshot doc) {
    return TrendTalksModel(
      ttId: doc['ttId'],
      ttName: doc['ttName'],
      ttCreatedOn: DateTime.parse(doc['ttCreatedOn']),
      ttDesc: doc['ttDesc'],
      ttProfImg: doc['ttProfImg'],
      ttMembrs: List.from(doc['ttMembrs']),
      ttEvnts: List.from(doc['ttEvnts']),
      isPrivateTT: doc['isPrivateTT'],
      ttCreaterId: doc['ttCreaterId'],
      ttAdmins: List.from(doc['ttAdmins']),
      ttChatCount: doc['ttChatCount'],
      isTTSuspended: doc['isTTSuspended'],
      ttBlockedUsersId: List.from(doc['ttBlockedUsersId']),
      ttAnnonUserslist: List.from(doc['ttAnnonUserslist']),
    );
  }
}
