import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:contxt/commonutilities.dart';
import 'package:contxt/controllers/anam_provider/anam_chat_provider.dart';
import 'package:contxt/controllers/samvad/samvad_controller.dart';
import 'package:contxt/controllers/samvad/samvad_provider.dart';
import 'package:contxt/screens/samvad/callscreen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:stream_video_flutter/stream_video_flutter.dart' as calstream;

class Anamuser extends ConsumerStatefulWidget {
  const Anamuser({
    super.key,
    required this.userId,
    required this.chatPartnerId,
    required this.chatId,
  });

  final String userId;
  final String chatPartnerId;
  final String chatId;

  @override
  ConsumerState<Anamuser> createState() => _AnamuserState();
}

class _AnamuserState extends ConsumerState<Anamuser> {
  String usrId = '';
  String patnrId = '';
  String chtid = '';
  bool isloading = false;
  late CollectionReference chatref =
      firestore.collection('AnamChats').doc(widget.chatId).collection('chats');
  final TextEditingController _controller = TextEditingController();
  final FirebaseFirestore firestore = FirebaseFirestore.instance;

  @override
  void initState() {
    super.initState();
    setcalstream();
    listenQueduserChange();
  }

  setcalstream() async {
    final user = calstream.User(
      info: calstream.UserInfo(id: widget.userId), // User name
      // Add other required fields as per the SDK's User class
    );
    final curusertoken = await fetchUserToken(widget.userId);
    calstream.StreamVideo(
      'tst7fbyqpb3s', // Stream ID or video ID
      user: user, // Use the SDK's User object
      userToken: curusertoken,
    );
  }

  sendMessage(String userId, String message) {
    if (message.isNotEmpty) {
      Map<String, dynamic> chat = {
        'chatSentOn': DateTime.now(),
        'chatMsg': message,
        'chatType': "Text",
        'chatSentBy': userId,
      };
      chatref.add(chat);
    }
  }

  void listenQueduserChange() async {
    DocumentReference docRef =
        firestore.collection('AnamQuedUsers').doc(widget.userId);
    docRef.snapshots().listen((DocumentSnapshot snapshot) {
      if (snapshot.exists) {
        if (!mounted) return;
        showSnackBar(context: context, content: 'User exited the chat');
        refreshchat(
            usrId == '' ? widget.userId : usrId,
            patnrId == '' ? widget.chatPartnerId : patnrId,
            chtid == '' ? widget.chatId : chtid);
      } else {
        if (!mounted) return;
        showSnackBar(context: context, content: 'User paired');
      }
    }, onError: (error) {
      if (!mounted) return;
      showSnackBar(context: context, content: 'some error occurred');
    });
  }

  refreshchat(usrid, parid, chaid) async {
    setState(() {
      isloading = true;
    });
    await Future.delayed(const Duration(seconds: 3));
    String res = await ref.read(anamRepositoryProvider).presentIn(usrid);
    if (!res.contains('failure')) {
      List connarr = res.split('###');
      setState(() {
        chtid = connarr[1];
        patnrId = res[0];
        chatref =
            firestore.collection('AnamChats').doc(chtid).collection('chats');
        isloading = false;
      });
    } else {
      if (!mounted) return;
      showSnackBar(context: context, content: res);
    }
  }

  exitAnam(usrid, parid, chaid) async {
    await await ref
        .read(anamRepositoryProvider)
        .removeconned(usrid, chaid, false);
    await ref.read(samvadRepositoryProvider).removechats(chaid);
    if (!mounted) return;
    Navigator.of(context).pop();
  }

  refreshanam(usrid, parid, chaid) async {
    setState(() {
      isloading = true;
    });
    String rmres =
        await ref.read(anamRepositoryProvider).removeconned(usrid, chaid, true);
    if (rmres.contains('failure') && mounted) {
      showSnackBar(context: context, content: rmres);
      return;
    }
    await Future.delayed(const Duration(seconds: 3));
    String res = await ref.read(anamRepositoryProvider).presentIn(usrid);
    if (!res.contains('failure')) {
      List connarr = res.split('###');
      setState(() {
        chtid = connarr[1];
        patnrId = res[0];
        chatref =
            firestore.collection('AnamChats').doc(chtid).collection('chats');
        isloading = false;
      });
    } else {
      if (!mounted) return;
      showSnackBar(context: context, content: res);
    }
  }

  Future<void> _createAudioRoom() async {
    // Set up our call object
    final call = calstream.StreamVideo.instance.makeCall(
      callType: calstream.StreamCallType.audioRoom(),
      id: chtid == '' ? widget.chatId : chtid,
    );

    final result = await call.getOrCreate(); // Call object is created

    if (result.isSuccess) {
      await sendMessage(widget.userId,
          'I have entered the audio room. Click call buton to join me.');
      await call.join(); // Our local app user can join and receive events
      await call
          .goLive(); // Allow others to see and join the call (exit backstage mode)
      if (mounted) {
        Navigator.of(context).push(
          MaterialPageRoute(
            builder: (context) => AudioRoomCallScreen(
              audioRoomCall: call,
            ),
          ),
        );
      }
    } else {
      debugPrint('Not able to create a call.');
    }
  }

  @override
  Widget build(BuildContext context) {
    // StreamBuilder<QuerySnapshot>(
    //     stream:
    //         firestore.collection('AnamQuedUsers').snapshots(),
    //     builder: (context, snapssshot) {
    //       if (snapssshot.hasData) {
    //         if (snapssshot.data!.docs.any((doc) => doc.id == widget.userId)) {
    //           refreshanam(
    //               usrId == '' ? widget.userId : usrId,
    //               patnrId == '' ? widget.chatPartnerId : patnrId,
    //               chtid == '' ? widget.chatId : chtid);
    //         }
    //       }
    //       return const CircularProgressIndicator();
    //     });

    return Scaffold(
      appBar: AppBar(
        leading: const SizedBox(),
        title: const Text(
          'Anam',
          style: TextStyle(fontSize: 25, fontWeight: FontWeight.bold),
        ),
        actions: [
          // IconButton(
          //   icon: const Icon(Icons.video_call),
          //   onPressed: () {},
          // ),
          IconButton(
            icon: const Icon(
              Icons.call,
              size: 30,
            ),
            onPressed: () => _createAudioRoom(),
          ),
          IconButton(
            icon: const Icon(
              Icons.replay_outlined,
              size: 30,
            ),
            onPressed: () async {
              refreshanam(
                  usrId == '' ? widget.userId : usrId,
                  patnrId == '' ? widget.chatPartnerId : patnrId,
                  chtid == '' ? widget.chatId : chtid);
            },
          ),
          TextButton(
            child: const Text(
              'Exit',
              style: TextStyle(fontSize: 25),
            ),
            onPressed: () async {
              exitAnam(
                  usrId == '' ? widget.userId : usrId,
                  patnrId == '' ? widget.chatPartnerId : patnrId,
                  chtid == '' ? widget.chatId : chtid);
            },
          ),
        ],
      ),
      body: Column(
        children: [
          if (isloading) const Center(child: CircularProgressIndicator()),
          if (!isloading)
            Expanded(
              child: StreamBuilder<QuerySnapshot>(
                stream:
                    chatref.orderBy('chatSentOn', descending: true).snapshots(),
                builder: (context, snapshot) {
                  if (snapshot.connectionState == ConnectionState.waiting) {
                    return const Center(child: CircularProgressIndicator());
                  }

                  if (snapshot.hasError) {
                    return Center(child: Text('Error: ${snapshot.error}'));
                  }

                  final messages = snapshot.data!.docs;

                  return ListView.builder(
                    reverse: true, // To show the latest messages at the bottom
                    itemCount: messages.length,
                    itemBuilder: (context, index) {
                      final messageData =
                          messages[index].data() as Map<String, dynamic>;
                      final message = messageData['chatMsg'];
                      final senderId = messageData['chatSentBy'];
                      return ListTile(
                        title: Text(senderId == widget.userId ? 'You' : 'Anam'),
                        subtitle: Text(message),
                      );
                    },
                  );
                },
              ),
            ),
          const SizedBox(height: 10),
          Padding(
            padding: const EdgeInsets.all(8.0),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Expanded(
                  child: TextField(
                    controller: _controller,
                    decoration: const InputDecoration(
                      hintText: 'Type a message...',
                      border: OutlineInputBorder(),
                    ),
                  ),
                ),
                IconButton(
                  icon: const Icon(
                    Icons.send,
                    size: 40,
                  ),
                  onPressed: () {
                    sendMessage(widget.userId, _controller.text);
                    _controller.clear();
                  },
                ),
              ],
            ),
          )
        ],
      ),
    );
  }
}
