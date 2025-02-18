import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:contxt/commonutilities.dart';
import 'package:contxt/models/samvad.dart';
import 'package:contxt/models/samvadchats.dart';
import 'package:contxt/models/user_model.dart';
import 'package:contxt/screens/chatscreens/chatscreen.dart';
import 'package:contxt/widgets/anon_req.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

final chatRepositoryProvider = Provider(
  (ref) => ChatRepository(
      auth: FirebaseAuth.instance,
      firestore: FirebaseFirestore.instance,
      firebaseStorage: FirebaseStorage.instance,
      ref: ref),
);

class ChatRepository {
  final FirebaseAuth auth;
  final FirebaseFirestore firestore;
  final FirebaseStorage firebaseStorage;
  final Ref ref;
  ChatRepository(
      {required this.auth,
      required this.firestore,
      required this.firebaseStorage,
      required this.ref});

  fetchUsrChats(String? userId, bool all, bool anonymus) async {
    try {
      List filteredDocuments = [];
      String curUsrId = auth.currentUser!.uid;

      if (all) {
        QuerySnapshot querySnapshot =
            await firestore.collection('Chat_Messages').get();
        List<DocumentSnapshot> allDocuments = querySnapshot.docs;
        filteredDocuments =
            allDocuments.where((doc) => doc.id.contains(curUsrId)).toList();
      }
      if (!all) {
        if (anonymus) {
          filteredDocuments = await firestore
              .collection('Chat_Messages')
              .where('chatId',
                  isEqualTo: 'Anon_${curUsrId + userId!}') // Filter by chatId
              .get()
              .then((querySnapshot) {
            return querySnapshot.docs.map((doc) {
              return ChatsListModel.fromMap(doc.data());
            }).toList();
          });
        } else {
          // final user1Query = await firestore
          //     .collection('Chat_Messages')
          //     .where('user1', arrayContains: curUsrId)
          //     .get()
          //     .then((querySnapshot) {
          //   final filteredDocs = querySnapshot.docs.where((doc) {
          //     final data = doc.data();
          //     return !doc.id.contains('Anon_') && data['user2'] == userId;
          //   });

          //   return filteredDocs.map((doc) {
          //     return ChatsListModel.fromMap(doc.data());
          //   }).toList();
          // });

          // final chats1 = user1Query.docs.where((doc) {
          //   return doc.data()['user2'] == userId &&
          //       !doc.data()['chatId'].contains('Anon_');
          //   // return (doc.data())['user2'].contains(userId)&& !['chatId'].contains('Anon_');
          // }).map((doc) {
          //   return ChatsListModel.fromMap(doc.data());
          // }).toList();

          final user2Query = await firestore
              .collection('Chat_Messages')
              .where('users', arrayContains: curUsrId)
              .get()
              .then((querySnapshot) {
            final filteredDocs = querySnapshot.docs.where((doc) {
              final docId = doc.id;
              return !doc.id.contains('Anon_') &&
                  docId.contains(userId!) &&
                  docId.contains(curUsrId);
              // final containsUsername1 = docId.contains(userId) &&
              // final data = doc.data();
              // return !doc.id.contains('Anon_') && data['user1'] == userId;
            });

            return filteredDocs.map((doc) {
              return ChatsListModel.fromMap(doc.data());
            }).toList();
          });

          filteredDocuments = [
            //...user1Query,
            ...user2Query
          ];
        }
      }
      return filteredDocuments;
    } catch (err) {
      return ['Failure${err.toString()}'];
    }
  }

  reportuser(String chatId, String reporter, bool report) async {
    try {
      if (report) {
        await firestore
            .collection('Chat_Messages')
            .doc(chatId)
            .update({'reportedBy': reporter});
      } else {
        await firestore
            .collection('Chat_Messages')
            .doc(chatId)
            .update({'reportedBy': ''});
      }
    } catch (err) {
      return 'Failure: ${err.toString()}';
    }
  }

  void fetchchatdetails(context, ref, user1) async {
    final curusr = auth.currentUser!.uid;
    try {
      bool? chatanonymus = await showDialog(
        context: context,
        builder: (BuildContext context) {
          return const AnonChatDialog(); // Replace with your alert dialog widget
        },
      );
      if (chatanonymus == null) return;
      List chats = [];
      if (chatanonymus) {
        chats = await ref
            .read(chatRepositoryProvider)
            .fetchUsrChats(user1, false, true);
      } else {
        chats = await ref
            .read(chatRepositoryProvider)
            .fetchUsrChats(user1, false, false);
      }
      if (!context.mounted) return;
      if (chats.contains('Failure') ||
          (chats[0].reportedBy != '' && chats[0].reportedBy != curusr)) {
        showSnackBar(
            context: context, content: 'Failed to fetch data, try again later');
        return;
      }
      if (chats.isNotEmpty) {
        final String reportedby = chats[0].reportedBy;
        Navigator.of(context).push(
          MaterialPageRoute(
              builder: (context) => ChatScreen(
                    chatId: chats[0].chatId,
                    rcvrUsrName: chats[0].user1.contains(curusr)
                        ? chats[0].user2[1]
                        : chats[0].user1[1],
                    sndrUsrName: chats[0].user1.contains(curusr)
                        ? chats[0].user1[1]
                        : chats[0].user2[1],
                    // userName: post.uplodrId,///need to send the uploader name, uploader profurl
                    receiverId: user1,
                    senderId: curusr,
                    reporteBy: reportedby,
                  )),
        );
      } else {
        ChatsListModel chtdat = await ref
            .read(chatRepositoryProvider)
            .addChatModel(user1, '', chatanonymus, user1);
        if (!context.mounted) return;

        Navigator.of(context).push(
          MaterialPageRoute(
              builder: (context) => ChatScreen(
                    chatId: chtdat.chatId,
                    rcvrUsrName: chtdat.user2[1],
                    sndrUsrName: chtdat.user1[1],
                    receiverId: user1,
                    senderId: curusr,
                    reporteBy: chtdat.reportedBy,
                  )),
        );
      }
    } catch (err) {
      debugPrint(err.toString());
    }
  }

  fetchuserdata(String user1, String user2) async {
    List userData = [];
    DocumentReference docRef1 = firestore.collection('contxtusers').doc(user1);
    DocumentReference docRef2 = firestore.collection('contxtusers').doc(user2);

    // Fetch documents in a batch
    List<DocumentReference> docRefs = [docRef1, docRef2];
    List<DocumentSnapshot> snapshots =
        await Future.wait(docRefs.map((docRef) => docRef.get()));

    // Process the fetched documents
    for (var snapshot in snapshots) {
      if (snapshot.exists) {
        Map<String, dynamic> docData = snapshot.data() as Map<String, dynamic>;
        userData.add({
          'userid': docData['userId'],
          'userName': docData['usrName'],
          'profilePic': docData['profilePic']
        });
      } else {
        debugPrint('Document ${snapshot.id} does not exist.');
      }
    }
    debugPrint('Documents: $userData');
  }

  Future addChatModel(
    String userId,
    String? lastmsg,
    bool isanonymus,
    String anonymusFor,
  ) async {
    String curUsrId = auth.currentUser!.uid;
    try {
      final Contxtuser otrUsr = await firestore
          .collection('contxtusers')
          .doc(userId)
          .get()
          .then((doc) => Contxtuser.fromMap(doc.data() ?? {}));
      final Contxtuser curUsr = await firestore
          .collection('contxtusers')
          .doc(curUsrId)
          .get()
          .then((doc) => Contxtuser.fromMap(doc.data() ?? {}));

      String chatid =
          isanonymus ? 'Anon_${curUsrId + userId}' : curUsrId + userId;

      ChatsListModel chatdata = ChatsListModel(
        chatId: chatid,
        users: [curUsr.userId, otrUsr.userId],
        user1: [curUsr.userId, curUsr.usrName, curUsr.profilePic],
        user2: [otrUsr.userId, otrUsr.usrName, otrUsr.profilePic],
        lastmsg: lastmsg ?? '',
        lastMsgSentBy: curUsrId,
        lastMsgSentOn: Timestamp.now(),
        anonymusFor: isanonymus ? anonymusFor : '',
        isAnonymus: isanonymus,
        reportedBy: '',
      );

      firestore.collection('Chat_Messages').doc(chatid).set(chatdata.toJson());
      return chatdata;
    } catch (err) {
      return 'Failure$err.toString()';
    }
  }

  sendChatsMsgs(
      String receiverId,
      String chatType,
      String msgTxt,
      String? emoji,
      String msgUrl,
      bool isAnonymus,
      String sndrName,
      String msgId) async {
    try {
      String senderId = auth.currentUser!.uid;
      final time = DateTime.now();
      ChatModel chat = ChatModel(
          chatId: msgId,
          chatSentOn: time,
          chatMsg: msgTxt,
          chatType: chatType,
          chatSentBy: senderId,
          chatSentTo: receiverId,
          sentAsAnnonymus: isAnonymus,
          chatMsgUrl: msgUrl);

      final Map<String, dynamic> chatlistupdate = {
        'lastMsgSentBy': sndrName,
        'lastmsg': msgTxt.isNotEmpty ? msgTxt : emoji,
        'lastMsgSentOn': time,
      };
      await firestore
          .collection('Chat_Messages')
          .doc(msgId)
          .update(chatlistupdate);
      await firestore
          .collection('Chat_Messages')
          .doc(msgId)
          .collection('messages')
          .add(chat.toMap());
      return 'Success';
    } catch (err) {
      return ('Failure${err.toString()}');
    }
  }
}
