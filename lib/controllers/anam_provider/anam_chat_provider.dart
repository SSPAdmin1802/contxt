import 'dart:math';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:uuid/uuid.dart';

final anamRepositoryProvider = Provider((ref) => AnamRepository(
    auth: FirebaseAuth.instance,
    firestore: FirebaseFirestore.instance,
    firebaseStorage: FirebaseStorage.instance,
    ref: ref));

class AnamRepository {
  final FirebaseAuth auth;
  final FirebaseFirestore firestore;
  final FirebaseStorage firebaseStorage;
  final Ref ref;
  AnamRepository(
      {required this.auth,
      required this.firestore,
      required this.firebaseStorage,
      required this.ref});

  gettoday() {
    DateTime now = DateTime.now();
    int weekday = now.weekday;

    List<String> days = [
      'Monday',
      'Tuesday',
      'Wednesday',
      'Thursday',
      'Friday',
      'Saturday',
      'Sunday'
    ];
    String currentDay = days[weekday - 1];
    return currentDay;
  }

  String creatchatid() {
    String chatid = const Uuid().v4();
    return chatid;
  }

  getRandomUsers(String userid) async {
    String collectionName = 'AnamQuedUsers';
    final countSnapshot =
        await FirebaseFirestore.instance.collection(collectionName).get();

    fetcrandm() {
      final randomIndex = Random().nextInt(countSnapshot.docs.length);
      final data = countSnapshot.docs[randomIndex];
      return data.id != userid ? data : fetcrandm();
    }

    if (countSnapshot.docs.isEmpty || countSnapshot.docs.length < 2) {
      return null; // No documents found
    } else {
      dynamic randomUsers = await fetcrandm();
      return randomUsers;
    }
  }

  presentIn(userid) async {
    final connecteddata =
        await FirebaseFirestore.instance.collection('AnamconectedUsers').get();

    try {
      final conectedusrs = connecteddata.docs.where((doc) {
        return doc['users'].contains(userid);
      }).toList();
      final queddata = await FirebaseFirestore.instance
          .collection('AnamQuedUsers')
          .doc(userid)
          .get();
      if (conectedusrs.isNotEmpty) {
        String chat = '';
        for (final userString in conectedusrs) {
          final users = userString['chatid'].split('###');
          if (users.contains(userid)) {
            String user = users[0] == userid ? users[1] : users[0];
            chat = '$user###${users[2]}'; // gives partner id and chatid
            break; // Exit the loop once the user is found
          }
        }

        if (chat.isNotEmpty) {
          return chat;
        }
      }
      {
        if (queddata.exists) {
          dynamic ranuser = await getRandomUsers(userid);
          if (ranuser == null) {
            return 'failure : please try after some time';
          }
          String ctid = creatchatid();
          final conectionstate = {
            'chatid': '$userid###${ranuser.id}###$ctid',
            'users': [userid, ranuser.id]
          };
          await firestore.collection('AnamconectedUsers').add(conectionstate);
          await firestore.collection('AnamQuedUsers').doc(userid).delete();
          await firestore.collection('AnamQuedUsers').doc(ranuser.id).delete();
          return '${ranuser.id}###$ctid';
        }
      }
    } catch (err) {
      return 'failure : ${err.toString()}';
    }
  }

  enterAnamque(userid) async {
    try {
      await firestore.collection('AnamQuedUsers').doc(userid).set({});
      return 'success';
    } catch (err) {
      return 'failure : ${err.toString()}';
    }
  }

  removeconned(String userid, String chatid, bool recon) async {
    final connecteddata =
        await FirebaseFirestore.instance.collection('AnamconectedUsers').get();
    try {
      List<dynamic> connectedUsers = connecteddata.docs
          .where((doc) {
            return doc['chatid'] != null && doc['chatid'].contains(chatid);
          })
          .map((doc) => doc.data())
          .toList();
      final conedusrs = connecteddata.docs.where((doc) {
        return doc['chatid'].contains(chatid);
      }).toList();
      // Assuming users are stored in the same document, you can extract them
      List<dynamic> users = [];
      for (var userDoc in connectedUsers) {
        if (userDoc['users'] != null) {
          users.addAll(userDoc['users']);
        }
      }
      dynamic curusr = users[0] == userid ? users[0] : users[1];
      dynamic parusr = users[0] == userid ? users[1] : users[0];
      if (conedusrs[0].exists) {
        await firestore.collection('AnamQuedUsers').doc(parusr).set({});
        if (recon) {
          await firestore.collection('AnamQuedUsers').doc(curusr).set({});
        }
        await firestore
            .collection('AnamconectedUsers')
            .doc(conedusrs[0].id)
            .delete();
        final documentRef = firestore.collection('AnamChats').doc(chatid);
        final documentSnapshot = await documentRef.get();
        if (documentSnapshot.exists) {
          await documentRef.delete();
        }

        return 'success';
      }
    } catch (err) {
      return 'failure : ${err.toString()}';
    }
  }
}
