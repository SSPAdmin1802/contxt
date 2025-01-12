import 'package:contxt/controllers/samvad/samvad_controller.dart';
import 'package:contxt/controllers/auth/auth_provider.dart';
import 'package:contxt/models/trendtalk_model.dart';
import 'package:contxt/screens/trendtalks/trendtalks_chat_screen.dart';
import 'package:flutter/foundation.dart';
// import 'package:contxt/screens/trendtalks/trendtalks_create_screen.dart';
import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class TTListScreen extends ConsumerWidget {
  const TTListScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final curuser = ref.watch(authRepositoryProvider).currentUser;
    if (curuser == null) return const CircularProgressIndicator();

    void connectUser(String userId) async {
      String token = await fetchUserToken(userId);

      // await client.connectUser (
      //   User(id: userId), // Replace with your user ID
      //   token, // Use the generated user token
      // );
      if (kDebugMode) {
        print('tookeen:$token');
      }
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text('TrendTalks'),
        actions: [
          IconButton(
            icon: const Icon(Icons.add),
            onPressed: () {
              // Navigator.push(
              //   context,
              //   MaterialPageRoute(builder: (context) => const CreateTTScreen()),
              // );
              connectUser(curuser.uid);
            },
          ),
        ],
      ),
      body: StreamBuilder<QuerySnapshot>(
        stream: FirebaseFirestore.instance.collection('TrendTalks').snapshots(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
            return const Center(child: Text('No groups available.'));
          }

          final talks = snapshot.data!.docs;

          return ListView.builder(
            itemCount: talks.length,
            itemBuilder: (context, index) {
              final talkMap = talks[index];
              final talk = TrendTalksModel.fromDocument(talkMap);
              return Card(
                margin:
                    const EdgeInsets.symmetric(vertical: 8.0, horizontal: 16.0),
                child: InkWell(
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => ChatScreen(
                          ttdet: talk,
                          currentUserId: curuser.uid,
                        ),
                      ),
                    );
                  },
                  child: Padding(
                    padding: const EdgeInsets.all(16.0),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          talk.ttName,
                          style: const TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 8.0),
                        Text(
                          'Created by: ${talk.ttCreaterId}',
                          style: TextStyle(
                            fontSize: 14,
                            color: Colors.grey[600],
                          ),
                        ),
                        Text(
                          'Created on: ${talk.ttCreatedOn.toString()}',
                          style: TextStyle(
                            fontSize: 14,
                            color: Colors.grey[600],
                          ),
                        ),
                        const SizedBox(height: 8.0),
                        Text(
                          talk.ttDesc,
                          style: const TextStyle(
                            fontSize: 14,
                            color: Colors.black,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }
}
