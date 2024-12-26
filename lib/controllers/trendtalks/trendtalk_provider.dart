import 'dart:io';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:contxt/controllers/auth/auth_provider.dart';
import 'package:contxt/models/trendtalk_chat_model.dart';
import 'package:contxt/models/trendtalk_model.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:uuid/uuid.dart';

final trendtalksRepositoryProvider = Provider((ref) => TTRepository(
    auth: FirebaseAuth.instance,
    firestore: FirebaseFirestore.instance,
    firebaseStorage: FirebaseStorage.instance,
    ref: ref));

class TTRepository {
  final FirebaseAuth auth;
  final FirebaseFirestore firestore;
  final FirebaseStorage firebaseStorage;
  final Ref ref;
  TTRepository(
      {required this.auth,
      required this.firestore,
      required this.firebaseStorage,
      required this.ref});

  Future<String> createTT(String description, File? file, String ttName,
      bool isprivate, String uid) async {
    String res = "Some error occurred";
    try {
      CollectionReference collectionRef = firestore.collection('TrendTalks');
      QuerySnapshot querySnapshot = await collectionRef.get();
      int collectionLength = querySnapshot.docs.length;
      String id = 'TT${(collectionLength + 1).toString()}';
      String ttprofpicUrl = '';
      if (file != null) {
        ttprofpicUrl = await ref
            .read(authRepositoryProvider)
            .storeFileToFirebase('Trendtalks/$ttName/ProfileImage', file);
      }

      TrendTalksModel post = TrendTalksModel(
        ttProfImg: ttprofpicUrl,
        ttId: id,
        ttDesc: description,
        ttName: ttName,
        ttCreaterId: uid,
        isPrivateTT: isprivate,
        ttCreatedOn: DateTime.now(),
        isTTSuspended: false,
        ttMembrs: [],
        ttEvnts: [],
        ttAdmins: [],
        ttBlockedUsersId: [],
        ttChatCount: 0,
        ttAnnonUserslist: [],
      );
      firestore.collection('TrendTalks').doc(id).set(post.toMap());
      res = "success";
    } catch (err) {
      res = err.toString();
    }
    return res;
  }

  Future<String> sendTTMsg(
      String ttId,
      String msgtxt,
      String sender,
      String type,
      bool toall,
      List onlyto,
      File? msgfile,
      String ttname) async {
    String res = 'failed to send message';
    CollectionReference collection = FirebaseFirestore.instance
        .collection('TrendTalks')
        .doc(ttId)
        .collection('TrendTalkChats');

    try {
      String msgflurl = '';
      if (msgfile != null) {
        msgflurl = await ref
            .read(authRepositoryProvider)
            .storeFileToFirebase('Trendtalks/$ttname/chatmsgs', msgfile);
      }
      TrendTalkChatModel chaatsmsg = TrendTalkChatModel(
          ttChatId: const Uuid().v4(),
          ttChatMsg: msgtxt,
          ttChatSntAt: DateTime.now(),
          ttChatSndrId: sender,
          ttChatType: type,
          sendToAll: toall,
          ttChatSendTo: onlyto,
          ttChatUrl: msgflurl);
      await collection.add(chaatsmsg.toMap());
      res = 'success';
    } catch (e) {
      res = 'failure';
    }
    return res;
  }
}
