import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:contxt/models/samvad.dart';
import 'package:contxt/models/samvadchats.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_storage/firebase_storage.dart';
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

  fetchUsrChats(String? userId, bool all) async {
    try {
      List filteredDocuments = [];

      QuerySnapshot querySnapshot =
          await firestore.collection('Chat_Messages').get();
      List<DocumentSnapshot> allDocuments = querySnapshot.docs;
      if (all) {
        filteredDocuments = allDocuments
            .where((doc) => doc.id.contains(auth.currentUser!.uid))
            .toList();
      }
      if (!all) {
        final user1Query = await firestore
            .collection('Chat_Messages')
            .where('user1', arrayContains: auth.currentUser!.uid)
            .get();

        final chats1 = user1Query.docs.where((doc) {
          return (doc.data())['user2'].contains(userId);
        }).map((doc) {
          return ChatsListModel.fromMap(doc.data());
        }).toList();

        final user2Query = await firestore
            .collection('Chat_Messages')
            .where('user2', arrayContains: auth.currentUser!.uid)
            .get();

        final chats2 = user2Query.docs.where((doc) {
          return (doc.data())['user1'].contains(userId);
        }).map((doc) {
          return ChatsListModel.fromMap(doc.data());
        }).toList();

        filteredDocuments = [...chats1, ...chats2];
      }
      return filteredDocuments;
    } catch (err) {
      return ['Failure${err.toString()}'];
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
