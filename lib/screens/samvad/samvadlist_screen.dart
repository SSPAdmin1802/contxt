// screens/chat_list_screen.dart

import 'package:contxt/commonutilities.dart';
import 'package:contxt/controllers/anam_provider/anam_chat_provider.dart';
import 'package:contxt/controllers/auth/auth_provider.dart';
import 'package:contxt/controllers/chatprovider.dart';
import 'package:contxt/models/samvad.dart';
import 'package:contxt/models/user_model.dart';
import 'package:contxt/screens/chatscreens/chatscreen.dart';
import 'package:contxt/screens/samvad/anamuser.dart';
import 'package:contxt/widgets/usersearch_dialog.dart';
import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class SamvadListScreen extends ConsumerStatefulWidget {
  const SamvadListScreen({super.key});

  @override
  ConsumerState<SamvadListScreen> createState() => _SamvadListScreenState();
}

class _SamvadListScreenState extends ConsumerState<SamvadListScreen> {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  late Contxtuser? userData;
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    // Initialize without accessing the provider
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _getCurrentUser();
  }

  Future<void> _getCurrentUser() async {
    final user = await ref.read(authRepositoryProvider).getCurrentUserData();
    setState(() {
      userData = user;
      _isLoading = false;
    });
  }

  void _showSearchDialog() async {
    final selectedUser = await showDialog<DocumentSnapshot>(
      context: context,
      builder: (BuildContext context) {
        return const SearchUsersDialog();
      },
    );

    if (selectedUser != null) {
      if (!mounted) return;
      // Handle the selected user data
      // print('Selected User: ${selectedUser ['usrName']}');
      ref.read(chatRepositoryProvider).fetchchatdetails(context,ref, selectedUser['userId']);
    }
  }

  void enterAnam(WidgetRef ref, BuildContext context) async {
    final curruser = ref.watch(authRepositoryProvider).currentUser;
    if (curruser == null) {
      showSnackBar(context: context, content: 'curruser not found');
      return;
    }

    final String entrroom =
        await ref.read(anamRepositoryProvider).enterAnamque(curruser.uid);
    if (entrroom.contains('failure') && context.mounted) {
      showSnackBar(context: context, content: entrroom);
      return;
    }
    String connectiostate =
        await ref.read(anamRepositoryProvider).presentIn(curruser.uid);
    if (connectiostate.contains('failure') && context.mounted) {
      showSnackBar(context: context, content: connectiostate);
      // Navigator.pop(context);
      return;
    }
    List<String> connecData = connectiostate.split('###');
    if (!context.mounted) return;
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => Anamuser(
          userId: curruser.uid,
          chatPartnerId: connecData[0],
          chatId: connecData[1],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final currentUserId = FirebaseAuth.instance.currentUser!.uid;

// Query for chats where the current user is in `user1`
    final user1Query = _firestore
        .collection('Chat_Messages')
        .where('user1', arrayContains: currentUserId)
        // .orderBy('lastMsgSentOn', descending: true)
        .snapshots();

// Query for chats where the current user is in `user2`
    final user2Query = _firestore
        .collection('Chat_Messages')
        .where('user2', arrayContains: currentUserId)
        // .orderBy('lastMsgSentOn', descending: true)
        .snapshots();

    if (_isLoading || userData == null) {
      return const Center(child: CircularProgressIndicator());
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text('Convos'),
      ),
      body: StreamBuilder<QuerySnapshot>(
        stream: user1Query,
        builder: (context, user1Snapshot) {
          if (user1Snapshot.hasError) {
            return Center(child: Text('Error: ${user1Snapshot.error}'));
          }

          if (user1Snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          final user1Chats = user1Snapshot.data!.docs.map((doc) {
            return ChatsListModel.fromMap(doc.data() as Map<String, dynamic>);
          }).toList();

          return StreamBuilder<QuerySnapshot>(
            stream: user2Query,
            builder: (context, user2Snapshot) {
              if (user2Snapshot.hasError) {
                return Center(child: Text('Error: ${user2Snapshot.error}'));
              }

              if (user2Snapshot.connectionState == ConnectionState.waiting) {
                return const Center(child: CircularProgressIndicator());
              }

              final user2Chats = user2Snapshot.data!.docs.map((doc) {
                return ChatsListModel.fromMap(
                    doc.data() as Map<String, dynamic>);
              }).toList();

              // Combine the results
              final allChats = [...user1Chats, ...user2Chats];
              allChats
                  .sort((a, b) => b.lastMsgSentOn.compareTo(a.lastMsgSentOn));

              if (allChats.isEmpty) {
                return const Center(child: Text('No chats available.'));
              }

              return ListView.builder(
                itemCount: allChats.length,
                itemBuilder: (context, index) {
                  final chat = allChats[index];
                  final otheruserarray =
                      chat.user1.contains(currentUserId) ? 'user2' : 'user1';
                  final otherUser = chat.user1.contains(currentUserId)
                      ? chat.user2[1] //.firstWhere((id) => id != currentUserId)
                      : chat
                          .user1[1]; //.firstWhere((id) => id != currentUserId);
                  final otherUserId = chat.user1.contains(currentUserId)
                      ? chat.user2.firstWhere((id) => id != currentUserId)
                      : chat.user1.firstWhere((id) => id != currentUserId);
                  final bool ishiidden =
                      chat.isAnonymus && chat.anonymusFor == userData!.userId
                          ? true
                          : false;

                  return ListTile(
                    leading: CircleAvatar(
                      backgroundImage: ishiidden
                          ? const AssetImage('assets/images/sampleprof.jpeg')
                          : NetworkImage(otheruserarray == 'user1'
                              ? chat.user1[2]
                              : chat.user2[2]),
                    ),
                    title: ishiidden
                        ? const Text("Anonymous User")
                        : !ishiidden && chat.isAnonymus
                            ? Text(otherUser + ' As Anonymus')
                            : Text(otherUser),
                    subtitle: Text(chat.lastmsg),
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => ChatScreen(
                            chatId: chat.chatId,
                            sndrUsrName: userData!.usrName,
                            rcvrUsrName:
                                ishiidden ? "Anonymus User" : otherUser,
                            senderId: currentUserId,
                            receiverId: otherUserId,
                          ),
                        ),
                      );
                    },
                  );
                },
              );
            },
          );
        },
      ),
      floatingActionButton: Stack(
        children: [
          Positioned(
            bottom: 100.0, // Adjust this value to control the vertical spacing
            right: 20.0,
            child: FloatingActionButton(
                onPressed: () {
                  // Action for the first button
                  enterAnam(ref, context);
                },
                child: const Icon(Icons.web)),
          ),
          Positioned(
            bottom: 20.0, // Positioned below the first button
            right: 20.0,
            child: FloatingActionButton(
                onPressed: () {
                  // Action for the second button
                  _showSearchDialog();
                },
                child: const Icon(Icons.message_outlined)),
          ),
        ],
      ),
    );
  }
}
