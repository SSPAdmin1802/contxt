import 'package:contxt/commonutilities.dart';
import 'package:contxt/controllers/auth/auth_provider.dart';
import 'package:contxt/controllers/pplprespective_controllers.dart';
import 'package:contxt/models/user_model.dart';
import 'package:contxt/screens/pple_perspective/pititions/createpetition.dart';
import 'package:contxt/screens/pple_perspective/pititions/petitiondisplay.dart';
import 'package:contxt/screens/pple_perspective/pollscreen/createpollscreen.dart';
import 'package:contxt/screens/pple_perspective/pollscreen/polldetails.dart';
import 'package:contxt/screens/pple_perspective/resourcing/create_resoure_chat.dart';
import 'package:contxt/screens/pple_perspective/resourcing/resource_chat_screen.dart';
import 'package:contxt/widgets/appbar.dart';
import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class PeoplePerspectiveScreen extends ConsumerStatefulWidget {
  const PeoplePerspectiveScreen({super.key});

  @override
  ConsumerState<PeoplePerspectiveScreen> createState() =>
      _PeoplePerspectiveScreen();
}

class _PeoplePerspectiveScreen extends ConsumerState<PeoplePerspectiveScreen> {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  // final _auth = FirebaseAuth.instance;
  String _collectionName = 'Resourcing_chats';
  late Contxtuser? curUsr;
  late Stream<QuerySnapshot> _collectionStream;
  DateTime today = DateTime.now();

  @override
  void initState() {
    super.initState();
    _collectionStream = _firestore.collection(_collectionName).snapshots();
    initfun();
  }

  initfun() async {
    curUsr = await ref.read(authRepositoryProvider).getCurrentUserData();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: const GradientAppBar(
        colors: [AppColors.back1, AppColors.back2],
        title: Text(
          'People\'s Perspective',
          style: TextStyle(
            fontSize: 22,
            fontWeight: FontWeight.bold,
            color: Color.fromARGB(239, 234, 76, 9),
          ),
        ),
      ),
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              Color(0xfff9f7f3),
              Color(0xfff9f7f3),
            ],
          ),
        ),
        child: Column(children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: [
              ElevatedButton(
                style: ButtonStyle(
                  backgroundColor: WidgetStateProperty.resolveWith<Color>(
                      (states) => _collectionName == 'Resourcing_chats'
                          ? Colors.grey
                          : Colors.white),
                  foregroundColor: WidgetStateProperty.resolveWith<Color>(
                      (states) => _collectionName == 'Resourcing_chats'
                          ? Colors.white
                          : Colors.grey),
                ),
                onPressed: () {
                  setState(() {
                    _collectionName = 'Resourcing_chats';
                    _collectionStream = _firestore
                        .collection(_collectionName)
                        .orderBy('createdAt', descending: true)
                        .snapshots();
                  });
                },
                child: const Text('People\'s Groups'),
              ),
              ElevatedButton(
                style: ButtonStyle(
                  backgroundColor: WidgetStateProperty.resolveWith<Color>(
                      (states) => _collectionName == 'petitions'
                          ? Colors.grey
                          : Colors.white),
                  foregroundColor: WidgetStateProperty.resolveWith<Color>(
                    (states) => _collectionName == 'petitions'
                        ? Colors.white
                        : Colors.grey,
                  ),
                ),
                onPressed: () {
                  setState(() {
                    _collectionName = 'petitions';
                    _collectionStream = _firestore
                        .collection(_collectionName)
                        .orderBy('createdon', descending: true)
                        .snapshots();
                  });
                },
                child: const Text('Petitions'),
              ),
              ElevatedButton(
                style: ButtonStyle(
                  backgroundColor: WidgetStateProperty.resolveWith<Color>(
                      (states) => _collectionName == 'Poll'
                          ? Colors.grey
                          : Colors.white),
                  foregroundColor: WidgetStateProperty.resolveWith<Color>(
                      (states) => _collectionName == 'Poll'
                          ? Colors.white
                          : Colors.grey),
                ),
                onPressed: () {
                  setState(() {
                    _collectionName = 'Poll';
                    _collectionStream = _firestore
                        .collection(_collectionName) // Filter first
                        .orderBy('createdDate', descending: true) // Then order
                        .snapshots();
                  });
                },
                child: const Text('Polls'),
              ),
            ],
          ),
          Expanded(
            child: StreamBuilder<QuerySnapshot>(
              stream: _collectionStream,
              builder: (context, snapshot) {
                if (snapshot.hasError) {
                  return Center(child: Text('Error: ${snapshot.error}'));
                }

                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const Center(child: CircularProgressIndicator());
                }

                if (snapshot.hasData) {
                  final groups = snapshot.data!.docs;
                  return _getWidgetForCollection(groups);
                } else {
                  return const Center(
                    child: Text('Something went wrong'),
                  );
                }
              },
            ),
          )
        ]),
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () {
          Navigator.push(
            context,
            MaterialPageRoute(
                builder: (context) => _collectionName == 'Poll'
                    ? const CreatePollScreen()
                    : _collectionName == 'Resourcing_chats'
                        ? const CreateResouceChatScreen()
                        : const CreatePetitionScreen()),
          );
        },
        child: const Icon(Icons.add),
      ),
    );
  }

  Widget _getWidgetForCollection(List<DocumentSnapshot> groups) {
    switch (_collectionName) {
      case 'Resourcing_chats':
        return resWidget(groups);
      case 'petitions':
        return petitionWidget(groups);
      case 'Poll':
        return pollWidget(groups);
      default:
        return const Center(
          child: Text('Unknown collection'),
        );
    }
  }

  Widget pollWidget(polls) {
    return ListView.builder(
      itemCount: polls.length,
      itemBuilder: (context, index) {
        final poll = polls[index];
        final pollData = poll.data() as Map<String, dynamic>;

        return GestureDetector(
          onTap: () {
            if (curUsr == null) {
              showSnackBar(
                  context: context,
                  content: 'Some error occurred, try again later');
              return;
            }
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (context) => PollDetailScreen(
                  curusr: curUsr!,
                  pollId: poll.id, // Pass the document ID
                  pollData: pollData,
                ),
              ),
            );
          },
          child: Card(
            margin: const EdgeInsets.all(10),
            elevation: 3,
            child: Padding(
              padding: const EdgeInsets.all(16.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Poll Title
                  Text(
                    pollData['title'] ?? 'No Title',
                    style: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 8),

                  // Poll Description
                  Text(
                    pollData['desc'] ?? 'No Description',
                    style: TextStyle(
                      fontSize: 14,
                      color: Colors.grey[600],
                    ),
                  ),
                  const SizedBox(height: 16),

                  // Poll Options
                  if (pollData['options'] != null)
                    ...(pollData['options'] as List<dynamic>).map((option) {
                      final optionData = option as Map<String, dynamic>;
                      return Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            optionData['option'] ?? 'No Option',
                            style: const TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            'Votes: ${optionData['votes']?.length ?? 0}',
                            style: TextStyle(
                              fontSize: 12,
                              color: Colors.grey[600],
                            ),
                          ),
                          const SizedBox(height: 8),
                        ],
                      );
                    }),

                  // Poll Metadata
                  const Divider(),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        'Created By: ${pollData['creatorName'] ?? 'Unknown'}',
                        style: TextStyle(
                          fontSize: 12,
                          color: Colors.grey[600],
                        ),
                      ),
                      Text(
                        'Status: ${pollData['status'] ?? 'Unknown'}',
                        style: TextStyle(
                          fontSize: 12,
                          color: Colors.grey[600],
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  Widget petitionWidget(petitions) {
    return ListView.builder(
      itemCount: petitions.length,
      itemBuilder: (context, index) {
        final petition = petitions[index].data() as Map<String, dynamic>;
        return Card(
          color: Colors.white.withOpacity(0.8), // add some opacity to the card
          child: ListTile(
            leading: const Icon(Icons.document_scanner, size: 40.0),
            title: Text(petition['title']),
            subtitle: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '${petition['petitionType']}',
                  style: const TextStyle(fontSize: 14.0, color: Colors.grey),
                ),
                const SizedBox(height: 4.0),
                Text(
                  'ID: ${petition['petitionId']}',
                  style: const TextStyle(fontSize: 14.0, color: Colors.grey),
                ),
              ],
            ),
            trailing: Column(children: [
              const Text('Signed by'),
              const SizedBox(
                height: 4,
              ),
              Text('${petition['signatures'].length}'),
            ]),
            onTap: () {
              // Navigate to Petition Details Screen
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => PetitionDetails(
                      petition: petition, petid: petitions[index].id),
                ),
              );
            },
          ),
        );
      },
    );
  }

  Widget resWidget(groups) {
    return ListView.builder(
      itemCount: groups.length,
      itemBuilder: (context, index) {
        final groupData = groups[index].data() as Map<String, dynamic>;
        final groupId = groups[index].id;
        // Check if the current user is a member of the group
        // if (groupData['members'].contains(_auth.currentUser?.uid)) {
        return Card(
          margin: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
          elevation: 2, // Add some elevation for a slight shadow
          child: ListTile(
            leading: groupData['imageUrl'] != null
                ? CircleAvatar(
                    backgroundImage: NetworkImage(groupData['imageUrl']),
                    radius: 35.0,
                  )
                : const Icon(Icons.group),
            title: Text(
              groupData['resoucingName'],
              style: const TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: Color.fromARGB(
                      230, 237, 148, 115) // Dark brown for the title
                  ),
            ),
            subtitle: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (groupData['resoucingDescription'] != null)
                  Text(groupData['resoucingDescription'].length > 30
                      ? groupData['resoucingDescription'].substring(0, 30) +
                          '...'
                      : groupData['resoucingDescription']),
                const SizedBox(height: 4),
                Text(
                  'Created by: ${groupData['createdBy']}',
                  style: const TextStyle(
                      color: Color.fromARGB(
                          255, 33, 33, 36) // Gray for the subtitle
                      ),
                ),
                // Text(
                //   'Created at: ${groupData['createdAt'].toDate()}',
                //   style: const TextStyle(
                //       color: Color.fromARGB(
                //           206, 214, 177, 177) // Gray for the subtitle
                //       ),
                // ),
              ],
            ),
            onTap: () async {
              final Contxtuser? user =
                  await ref.watch(authRepositoryProvider).getCurrentUserData();
              if (user == null) {
                if (context.mounted) {
                  showSnackBar(
                      context: context, content: 'somethin went wrong');
                }
                return;
              } else if (context.mounted) {
                // Navigate to the chat screen
                // ignore: curly_braces_in_flow_control_structures
                if (groupData['members']
                        .contains('${user.userId}__${user.usrName}') ||
                    groupData['createdBy'] == user.usrName) {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => ChatScreen(
                        grpdata: groupData,
                        groupId: groupId,
                        groupName: groupData['resoucingName'],
                        groupDescription: groupData['resoucingDescription'],
                        userData: user,
                      ),
                    ),
                  );
                } else {
                  showDialog(
                    context: context,
                    builder: (BuildContext context) {
                      return AlertDialog(
                        title: const Text('Group Request'),
                        content: SizedBox(
                          height: 50, // Half the screen height
                          width: MediaQuery.of(context).size.width,
                          child: const Center(
                            // Center the content vertically and horizontally
                            child: Text(
                                'You\'re not a member of this group, do you want to join this group?'),
                          ),
                        ),
                        actions: <Widget>[
                          TextButton(
                            onPressed: () {
                              Navigator.of(context).pop(); // Close the dialog
                            },
                            child: const Text('Cancel'),
                          ),
                          TextButton(
                            onPressed: () async {
                              await ref
                                  .read(pplprespectiveRepositoryProvider)
                                  .sndGrpJinReq(user, groupId, context);
                              if (context.mounted) {
                                Navigator.of(context).pop(); // Close the dialog
                              }
                            },
                            child: const Text('Send request'),
                          ),
                        ],
                      );
                    },
                  );
                }
              }
            },
          ),
        );
        // } else {
        //   return const Center(child:  Text('No groups found'));
        // }
      },
    );
  }
}
