import 'package:contxt/commonutilities.dart';
import 'package:contxt/controllers/auth/auth_provider.dart';
import 'package:contxt/controllers/chatprovider.dart';
import 'package:contxt/controllers/posts/imagepost_provider.dart';
import 'package:contxt/models/img_post_model.dart';
import 'package:contxt/screens/chatscreens/chatscreen.dart';
import 'package:contxt/screens/homescreens/comments_screen.dart';
import 'package:contxt/screens/homescreens/post_images_screens/image_desc_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class PostCard extends ConsumerWidget {
  static const routeName = '/post-card';
  final ImgPostModel post;

  const PostCard({super.key, required this.post});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final user = ref.watch(authRepositoryProvider).currentUserData;
    if (user == null) {
      return const Center(child: CircularProgressIndicator());
    }
    return Card(
      margin: const EdgeInsets.all(10),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          GestureDetector(
            onTap: () {
              Navigator.pushNamed(context, FullScreenImage.routeName,
                  arguments: {'post': post});
            },
            child: Image.network(post.imgPostUrl),
          ),
          Padding(
            padding: const EdgeInsets.all(8.0),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(post.uplodrId.toString()),
                Text(post.uplodedTime),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(8.0),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.start,
              children: [
                IconButton(
                    icon: post.likes.contains(user.userId)
                        ? const Icon(Icons.star)
                        : const Icon(Icons.star_border),
                    onPressed: () {
                      ref.read(imageRepositoryProvider).likeRdislikePost(post);
                    }),
                IconButton(
                    icon: const Icon(Icons.share_sharp), onPressed: () {}),
                // if (post.uplodrId != user.userId)
                IconButton(
                    icon: const Icon(Icons.question_mark),
                    onPressed: () async {
                      final List chats = await ref
                          .read(chatRepositoryProvider)
                          .fetchUsrChats(post.uplodrId, false);
                      if (!context.mounted) return;
                      if (chats.contains('Failure')) {
                        showSnackBar(
                            context: context,
                            content: 'Failed to fetch data, try again later');
                      }
                      if (chats.isNotEmpty) {
                        Navigator.of(context).push(
                          MaterialPageRoute(
                              builder: (context) => ChatScreen(
                                    chatId: chats[0].chatId,
                                    rcvrUsrName:
                                        chats[0].user1.contains(user.userId)
                                            ? chats[0].user2[1]
                                            : chats[0].user1[1],
                                    sndrUsrName:
                                        chats[0].user1.contains(user.userId)
                                            ? chats[0].user1[1]
                                            : chats[0].user2[1],
                                    // userName: post.uplodrId,///need to send the uploader name, uploader profurl
                                    receiverId: post.uplodrId,
                                    senderId: user.userId,
                                  )),
                        );
                      } else {
                        Navigator.of(context).push(
                          MaterialPageRoute(
                              builder: (context) => ChatScreen(
                                    chatId: user.userId + post.uplodrId,
                                    rcvrUsrName: 'shiva',
                                    sndrUsrName: 'shivanew',
                                    // userName: post.uplodrId,///need to send the uploader name, uploader profurl
                                    receiverId: post.uplodrId,
                                    senderId: user.userId,
                                  )),
                        );
                      }
                    }),
                IconButton(
                    icon: const Icon(Icons.question_answer),
                    onPressed: () {
                      Navigator.of(context).push(
                        MaterialPageRoute(
                          builder: (context) => CommentsScreen(
                            userData: user,
                            postId: post.imgPostId,
                          ),
                        ),
                      );
                    }),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
