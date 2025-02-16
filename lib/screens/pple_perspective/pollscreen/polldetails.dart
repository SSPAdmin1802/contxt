import 'package:contxt/screens/pple_perspective/pollscreen/pollcard.dart';
import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class PollDetailScreen extends StatelessWidget {
  final String pollId; // Document ID
  final Map<String, dynamic> pollData;

  const PollDetailScreen(
      {super.key, required this.pollId, required this.pollData});
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Polls')),
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              Color.fromARGB(255, 184, 197, 200),
              Color(0xffFFFFFF),
            ],
          ),
        ),
        child: StreamBuilder<QuerySnapshot>(
          stream: FirebaseFirestore.instance
              .collection('Poll')
              .doc(pollId)
              .collection('PollData')
              .snapshots(),
          builder: (context, snapshot) {
            if (!snapshot.hasData) {
              return const Center(child: CircularProgressIndicator());
            }

            return ListView(
              children: snapshot.data!.docs.map((doc) {
                return PollCard(doc: doc, pollId: pollId);
              }).toList(),
            );
          },
        ),
      ),
    );
  }
}
