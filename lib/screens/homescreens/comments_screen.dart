import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:contxt/commonutilities.dart';
import 'package:contxt/controllers/posts/imagepost_provider.dart';
import 'package:contxt/widgets/comment_card.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class CommentsScreen extends ConsumerStatefulWidget {
  final String postId;
  final String collection;
  final dynamic userData;
  const CommentsScreen(
      {super.key,
      required this.postId,
      required this.userData,
      required this.collection});

  @override
  ConsumerState<CommentsScreen> createState() => _CommentsScreenState();
}

class _CommentsScreenState extends ConsumerState<CommentsScreen> {
  final TextEditingController commentEditingController =
      TextEditingController();

  void postComment(String uid, String name, String profilePic) async {
    try {
      String res = await ref.read(imageRepositoryProvider).postComment(
            widget.collection,
            widget.postId,
            commentEditingController.text,
            uid,
            name,
            profilePic,
          );

      if (res != 'success') {
        if (mounted) {
          showSnackBar(context: context, content: res.toString());
        }
      }
      setState(() {
        commentEditingController.text = "";
      });
    } catch (err) {
      if (mounted) {
        showSnackBar(
          context: context,
          content: err.toString(),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final dynamic user = widget.userData;

    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Suggestions',
        ),
        centerTitle: false,
      ),
      body: StreamBuilder(
        stream: FirebaseFirestore.instance
            .collection(widget.collection)
            .doc(widget.postId)
            .collection('comments')
            .orderBy('commentedOn', descending: true) // or true for descending
            .snapshots(),
        builder: (context,
            AsyncSnapshot<QuerySnapshot<Map<String, dynamic>>> snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(
              child: CircularProgressIndicator(),
            );
          }

          return ListView.builder(
            itemCount: snapshot.data!.docs.length,
            itemBuilder: (ctx, index) => CommentCard(
              snap: snapshot.data!.docs[index],
            ),
          );
        },
      ),
      // text input
      bottomNavigationBar: SafeArea(
        child: Container(
          height: kToolbarHeight,
          margin:
              EdgeInsets.only(bottom: MediaQuery.of(context).viewInsets.bottom),
          padding: const EdgeInsets.only(left: 16, right: 8),
          child: Row(
            children: [
              CircleAvatar(
                backgroundImage:
                    user.profilePic == null || user.profilePic == ''
                        ? const AssetImage('assets/images/sampleprof.jpeg')
                        : NetworkImage(user.profilePic),
                radius: 18,
              ),
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.only(left: 16, right: 8),
                  child: TextField(
                    controller: commentEditingController,
                    decoration: const InputDecoration(
                      hintText: 'Write Comment',
                      border: InputBorder.none,
                    ),
                  ),
                ),
              ),
              InkWell(
                onTap: () => postComment(
                  user.userId,
                  user.usrName,
                  user.profilePic ?? '',
                ),
                child: Container(
                  padding:
                      const EdgeInsets.symmetric(vertical: 8, horizontal: 8),
                  child: const Icon(Icons.send_sharp),
                ),
              )
            ],
          ),
        ),
      ),
    );
  }
}
