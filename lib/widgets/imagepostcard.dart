import 'package:contxt/commonutilities.dart';
import 'package:contxt/controllers/chatprovider.dart';
import 'package:contxt/controllers/posts/imagepost_provider.dart';
import 'package:contxt/models/img_post_model.dart';
import 'package:contxt/models/user_model.dart';
import 'package:contxt/screens/homescreens/comments_screen.dart';
import 'package:contxt/screens/homescreens/post_images_screens/image_desc_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:timeago/timeago.dart' as timeago;

import '../constant_items.dart';

class PostCard extends ConsumerWidget {
  static const routeName = '/post-card';
  final ImgPostModel post;
  final Contxtuser user;

  const PostCard({super.key, required this.post, required this.user});

  void onReactionClick(
      BuildContext context, String event, WidgetRef ref) async {
    if (event == "Best" ||
        event == "Good" ||
        event == "Angry" ||
        event == "Reports") {
      final String rctnRes = await ref
          .read(imageRepositoryProvider)
          .likeRdislikePost(post, event, 'Post_Picture', post.imgPostId);
      if (!context.mounted) return;
      if (event == 'Reports' && rctnRes == 'Success') {
        post.reports.contains(user.userId)
            ? showSnackBar(
                context: context, content: 'You\'ve taken back the report.')
            : showSnackBar(
                context: context,
                content:
                    'Thankyou for reporting, our team will take necessory actions.');
      } else if (rctnRes.contains('Failure')) {
        showSnackBar(
            context: context, content: 'Some eror occurred, try again later.');
      }
    } else if (event == 'Suggestion') {
      Navigator.of(context).push(
        MaterialPageRoute(
          builder: (context) => CommentsScreen(
            userData: user,
            postId: post.imgPostId,
            collection: 'Post_Picture',
          ),
        ),
      );
    } else if (event == 'Message') {
      ref
          .read(chatRepositoryProvider)
          .fetchchatdetails(context, ref, post.uplodrId);
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 10),
      child: Container(
        decoration: BoxDecoration(
          // Keep the decoration
          borderRadius: BorderRadius.circular(10.0), // Your border radius
          // ... other decoration properties
        ),
        clipBehavior: Clip.antiAlias,
        child: Card(
          color: const Color(0xfff8f9fa),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(10.0),
          ),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 10),
            child: Column(
              // crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Column(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Row(
                      // mainAxisAlignment: MainAxisAlignment.start,
                      children: [
                        const SizedBox(
                          width: 10,
                        ),
                        Text(
                          post.uplodrName,
                          style: const TextStyle(
                              fontSize: 18, fontWeight: FontWeight.bold),
                        ),
                        const SizedBox(
                          width: 20,
                        ),
                        Text(
                          timeago.format(DateTime.parse(post.uplodedTime)),
                          style: const TextStyle(
                              fontSize: 13, fontWeight: FontWeight.bold),
                        ),
                      ],
                    ),
                    const SizedBox(
                      height: 10,
                    ),
                    if (post.imgPostUrl.isNotEmpty)
                      GestureDetector(
                        onTap: () {
                          Navigator.pushNamed(
                              context, FullScreenImage.routeName,
                              arguments: {'post': post});
                        },
                        child: ClipRRect(
                          // Add ClipRRect
                          borderRadius: BorderRadius.circular(
                              10), // Same radius as the Container
                          child: Image.network(
                            post.imgPostUrl,
                            fit: BoxFit
                                .cover, // Important: Use BoxFit.cover or BoxFit.fill
                          ),
                        ),
                      ),
                    const SizedBox(height: 20),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceAround,
                      children: reactions.entries.map((entry) {
                        if (post.uplodrId == user.userId &&
                            entry.key == 'Message') {
                          return const SizedBox();
                        } else {
                          return GestureDetector(
                            onTap: () {
                              onReactionClick(context, entry.key, ref);
                            },
                            child: Column(
                              children: [
                                Image.asset(
                                  entry.value,
                                  width: 40,
                                  height: 40,
                                ),
                                const SizedBox(
                                  height: 10,
                                ),
                                if ((post.best.contains(user.userId) &&
                                        entry.key == 'Best') ||
                                    (post.good.contains(user.userId) &&
                                        entry.key == 'Good') ||
                                    (post.angry.contains(user.userId) &&
                                        entry.key == 'Angry') ||
                                    (post.reports.contains(user.userId) &&
                                        entry.key == 'Reports'))
                                  Container(
                                    decoration: BoxDecoration(
                                      color: Colors.red,
                                      borderRadius: BorderRadius.circular(
                                          10.0), // Your border radius
                                      // ... other decoration properties
                                    ),
                                    width: 30,
                                    height: 8,
                                  )
                              ],
                            ),
                          );
                        }
                      }).toList(),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
