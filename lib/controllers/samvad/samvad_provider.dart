import 'package:contxt/models/samvadchats.dart';
import 'dart:math';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:uuid/uuid.dart';

// final chatServiceProvider = Provider<ChatService>((ref) {
//   return ChatService();
// });

final chatServiceProvider = StreamProvider<List<ChatModel>>((ref) {
  final firestore = ref.watch(samvadRepositoryProvider).firestore;
  return firestore
      .collection('Chat_Messages')
      .where('users',
          arrayContains: FirebaseAuth.instance.currentUser!
              .uid) // Filter documents where 'someField' array contains 'abcdddd'
      .orderBy('updatedTime',
          descending: true) // Order by 'uploadedTime' in descending order
      .snapshots()
      .map((snapshot) {
    return snapshot.docs.map((doc) {
      return ChatModel.fromDocument(
          doc); // Convert each document to a ChatModel
    }).toList();
  });
});

// class ChatService {
//   // final FirebaseFirestore _firestore = FirebaseFirestore.instance;
//   getChats() async {
//     QuerySnapshot querySnapshot =
//         await FirebaseFirestore.instance.collection('Chat_Messages').get();
//     List<DocumentSnapshot> allDocuments = querySnapshot.docs;

//     List<DocumentSnapshot> filteredDocuments = allDocuments
//         .where((doc) => doc.id.contains(FirebaseAuth.instance.currentUser!.uid))
//         .toList();

//     return filteredDocuments;
//   }
// }



final samvadRepositoryProvider = Provider((ref) => SamvadRepository(
    auth: FirebaseAuth.instance,
    firestore: FirebaseFirestore.instance,
    firebaseStorage: FirebaseStorage.instance,
    ref: ref));

class SamvadRepository {
  final FirebaseAuth auth;
  final FirebaseFirestore firestore;
  final FirebaseStorage firebaseStorage;
  final Ref ref;
  SamvadRepository(
      {required this.auth,
      required this.firestore,
      required this.firebaseStorage,
      required this.ref});

  // List<DocumentSnapshot> getRandomUsers(
  //     List<DocumentSnapshot> users, int count) {
  //   final random = Random();
  //   return List<DocumentSnapshot>.generate(
  //       count, (index) => users[random.nextInt(users.length)]);
  // }
  // querySnapshot.docs.length

  // addUserToAnam(String userId, bool isconcted) async {
  //   var data = {};
  //   final CollectionReference anamCol = firestore.collection('AnamRoom');
  //   final QuerySnapshot anamUsers =
  //       await anamCol.where('connected', isEqualTo: false).get();
  //   final curruserdata = await anamCol.where('userId', isEqualTo: userId).get();
  //   if (curruserdata.docs.isNotEmpty) {
  //     final anonOppUser = getRandomUsers(anamUsers.docs, anamUsers.docs.length);
  //     final userdet = anamCol.doc(anonOppUser[0].id).get();
  //     print(userdet);

  //     // if (userdet.userId != userId) {
  //     {
  //       final res = await anamCol.add({'userId': userId, 'connected': true});
  //       await anamCol.doc(anonOppUser[0].id).update({'connected': true});
  //       data = {
  //         'docid': res.id,
  //         'curuser': userId,
  //         // 'oppuser': anonOppUser.userId,
  //         'error': '',
  //       };
  //     }
  //   } else {
  //     data = {'error': 'no users'};
  //   }
  //   return data;
  // }

  Future<void> sendMessage(
      String chatId, String userId, String text, String partnerid) async {
    ChatModel chats = ChatModel(
      chatId: chatId,
      // chatSentOn:  FieldValue.serverTimestamp(),
      chatSentOn: DateTime.now(),
      chatMsg: text,
      chatType: 'Text',
      chatSentBy: userId,
      chatMsgUrl: '',
      chatSentTo: partnerid,
    );
    await firestore
        .collection('Anam')
        .doc(chatId)
        .collection('Chats')
        .add(chats.toMap());
  }

  Stream<List<ChatModel>> getMessages(String chatId) {
    return firestore
        .collection('Anam')
        .doc(chatId)
        .collection('Chats')
        .orderBy('chatSentOn')
        .snapshots()
        .map((snapshot) =>
            snapshot.docs.map((doc) => ChatModel.fromDocument(doc)).toList());
  }

  Future<List<List<String>>> getRandomConnections() async {
    Map<String, List<String>> userConnections =
        await fetchUsersAndConnections();
    List<String> availableUsers = getAvailableUsers(userConnections);
    return connectUsers(availableUsers);
  }

  Future<String> enterchatroom(String userId) async {
    String res = 'failure';
    try {
      await firestore.collection('AnamRoom').doc(userId).set({'active': true});
      res = 'success';
    } catch (err) {
      res = err.toString();
    }
    return res;
  }

  List<String> getAvailableUsers(Map<String, List<String>> userConnections) {
    List<String> availableUsers = [];

    for (var userId in userConnections.keys) {
      if (userConnections[userId]!.isEmpty) {
        availableUsers.add(userId); // Add user if they have no connections
      }
    }

    return availableUsers;
  }

  Future<Map<String, List<String>>> fetchUsersAndConnections() async {
    Map<String, List<String>> userConnections = {};

    // Fetch users
    QuerySnapshot userSnapshot = await firestore.collection('AnamRoom').get();

    for (var userDoc in userSnapshot.docs) {
      String userId = userDoc.id;
      userConnections[userId] = []; // Initialize with empty connections
    }

    // Fetch connections
    QuerySnapshot connectionSnapshot =
        await firestore.collection('Anamconnections').get();

    for (var connectionDoc in connectionSnapshot.docs) {
      String userId = connectionDoc.id;
      // Assuming userId is stored in the connection document
      final connectedData =
          connectionDoc.data() as Map<String, dynamic>; // Cast to Map
      List<String> connectedUsers = List<String>.from(
          connectedData['AnamconnectedUsers'] ?? []); // Use connectedData

      // Check if the userId exists in userConnections before updating
      if (userConnections.containsKey(userId)) {
        userConnections[userId]!
            .addAll(connectedUsers); // Update with existing connections
      } else {
        // If userId does not exist, you might want to handle it (optional)
        userConnections[userId] =
            connectedUsers; // Add new user with connections
      }
    }

    return userConnections;
  }

  void disconnectUsers(Map<String, List<String>> userConnections,
      List<String> usersToDisconnect) {
    for (var userId in usersToDisconnect) {
      if (userConnections[userId] != null) {
        userConnections[userId]!.clear(); // Clear current connections
      }
    }
  }

  List<List<String>> connectUsers(List<String> availableUsers) {
    List<List<String>> connections = [];
    Random random = Random();

    // Shuffle the list of available users
    availableUsers.shuffle(random);

    // Pair users
    for (int i = 0; i < availableUsers.length; i += 2) {
      if (i + 1 < availableUsers.length) {
        connections.add([availableUsers[i], availableUsers[i + 1]]);
      } else {
        connections.add([availableUsers[i], 'Unpaired']); // Handle odd user out
      }
    }

    return connections;
  }

  Future<String> updateConnections(
      List<List<String>> newConnections, String curuser) async {
    String anampartner = '';
    for (var connection in newConnections) {
      String user1 = connection[0];
      String user2 = connection[1];

      if (user1 == 'Unpaired' || user2 == 'Unpaired') {
        anampartner = user1 == curuser ? user2 : user1;
        // Update user1's connections
        await firestore.collection('Anamconnections').doc(user1).set({
          'AnamconnectedUsers': FieldValue.arrayUnion([user2])
        }, SetOptions(merge: true));

        // Update user2's connections
        await firestore.collection('Anamconnections').doc(user2).set({
          'AnamconnectedUsers': FieldValue.arrayUnion([user1])
        }, SetOptions(merge: true));
      }
    }
    return anampartner;
  }

  String creatchatid() {
    String chatid = const Uuid().v1();
    return chatid;
  }

  Future reconnectUsers(List<String> usersToDisconnect, String curuser) async {
    // Step 1: Fetch users and their connections
    Map<String, List<String>> userConnections =
        await fetchUsersAndConnections();

    // Step 2: Disconnect specified users
    disconnectUsers(userConnections, usersToDisconnect);

    // Step 3: Get available users (those who are not currently connected)
    List<String> availableUsers = userConnections.keys
        .where((userId) => userConnections[userId]!.isEmpty)
        .toList();

    // Step 4: Connect users randomly
    List<List<String>> newConnections = connectUsers(availableUsers);

    // Step 5: Update Firebase with new connections
    await updateConnections(newConnections, curuser);
  }

  enterroom(String day, String userid) async {
    try {
      await firestore.collection('AnamUsers').doc(day).update({
        'quedUsers': FieldValue.arrayUnion([userid])
      });
      return 'success';
    } catch (err) {
      return 'failure';
    }
  }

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

  serchconnectd(String day, String userid) async {
    try {
      final DocumentSnapshot conuser =
          await firestore.collection('AnamUsers').doc(day).get();
      Map<String, dynamic> data = conuser.data() as Map<String, dynamic>;
      List contdusrs = data['contdusrs'] ?? [];
      List quedUsers = data['quedUsers'] ?? [];
      if (contdusrs.isNotEmpty) {
        String chat = '';
        for (String userString in contdusrs) {
          final users = userString.split('###');
          if (users.contains(userid)) {
            String user = users[0] == userid ? users[1] : users[0];
            chat = '$user###${users[2]}'; // Get the third user ID
            break; // Exit the loop once the user is found
          }
        }

        if (chat.isNotEmpty) {
          return chat;
        }
      }
      {
        if (quedUsers.isNotEmpty) {
          await enterroom(day, userid);
          List<dynamic> ranusr = getRandomUsers(quedUsers, 1, userid);
          String ctid = creatchatid();
          String conectionstate = '$userid###${ranusr[0]}###$ctid';
          await firestore.collection('AnamUsers').doc(day).update({
            'contdusrs': FieldValue.arrayUnion([conectionstate])
          });
          await firestore.collection('AnamUsers').doc(day).update({
            'quedUsers': FieldValue.arrayRemove([userid, ranusr[0]])
          });
          return '$ranusr###$ctid';
        }
      }
    } catch (err) {
      return 'failure: ${err.toString()}';
    }
  }

  removeConnection(String userid, String prnteruserid, String chatid,
      String day, bool reconnect) async {
    try {
      final DocumentSnapshot concollection =
          await firestore.collection('AnamUsers').doc(day).get();
      Map<String, dynamic> data = concollection.data() as Map<String, dynamic>;
      List<dynamic> contdusrs = data['contdusrs'] ?? [];
      await firestore.collection('AnamChats').doc(chatid).delete();
      if (contdusrs.isNotEmpty) {
        for (String userString in contdusrs) {
          final users = userString.split('###');
          if (users.contains(userid)) {
            await firestore.collection('AnamUsers').doc(day).update({
              'contdusrs': FieldValue.arrayRemove([userString])
            });
            if (reconnect == true) {
              await firestore.collection('AnamUsers').doc(day).update({
                'quedUsers': FieldValue.arrayUnion([users[0], users[1]])
              });
              break;
            } else {
              await firestore.collection('AnamUsers').doc(day).update({
                'quedUsers': FieldValue.arrayUnion([users[1]])
              });
              break;
            }
            // Exit the loop once the user is found
          }
        }
      }
      return 'Success';
    } catch (err) {
      return 'failure${err.toString()}';
    }
  }

  List<dynamic> getRandomUsers(
      List<dynamic> allUsers, int count, String userid) {
    Random random = Random();
    List<dynamic> randomUsers = [];

    while (randomUsers.length < count) {
      String user = allUsers[random.nextInt(allUsers.length)];
      if (!randomUsers.contains(user) && user != userid) {
        randomUsers.add(user);
      }
    }

    return randomUsers;
  }

  Stream<List> getChats(String day) {
    return firestore
        .collection('AnamUsers')
        .doc(day)
        .snapshots()
        .map((snapshot) {
      if (snapshot.exists && snapshot.data() != null) {
        final data = snapshot.data()!['quedUsers']
            as List<dynamic>; // Assuming 'chats' is a field in your document
        return data.toList();
      } else {
        return []; // Return an empty list if the document does not exist
      }
    });
  }

  presentIn(data, userid) async {
    String day = gettoday();
    List<String> conectedusrs = data[0];
    List<String> quedusers = data[1];
    if (conectedusrs.isNotEmpty) {
      String chat = '';
      for (String userString in conectedusrs) {
        final users = userString.split('###');
        if (users.contains(userid)) {
          String user = users[0] == userid ? users[1] : users[0];
          chat = '$user###${users[2]}'; // Get the third user ID
          break; // Exit the loop once the user is found
        }
      }

      if (chat.isNotEmpty) {
        return chat;
      }
    } else {
      if (quedusers.isNotEmpty) {
        List<dynamic> ranusr = getRandomUsers(quedusers, 1, userid);
        String ctid = creatchatid();
        String conectionstate = '$userid###${ranusr[0]}###$ctid';
        await firestore.collection('AnamUsers').doc(day).update({
          'contdusrs': FieldValue.arrayUnion([conectionstate])
        });
        await firestore.collection('AnamUsers').doc(day).update({
          'quedUsers': FieldValue.arrayRemove([userid, ranusr[0]])
        });
        return '$ranusr###$ctid';
      }
    }
  }

  removechats(String chatid) async {
    var documentReference = firestore.collection('AnamChats').doc(chatid);
    try {
      await documentReference.delete();
    } catch (eer) {
      return (eer);
    }
  }
}
