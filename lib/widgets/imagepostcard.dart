import 'package:contxt/models/img_post_model.dart';
import 'package:contxt/screens/homescreens/post_images_screens/image_desc_screen.dart';
import 'package:flutter/material.dart';

class PostCard extends StatelessWidget {
  static const routeName = '/post-card';
  final ImgPostModel post;

  const PostCard({super.key, required this.post});

  @override
  Widget build(BuildContext context) {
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
                IconButton(icon: const Icon(Icons.star), onPressed: () {}),
                IconButton(
                    icon: const Icon(Icons.share_sharp), onPressed: () {}),
                IconButton(
                    icon: const Icon(Icons.question_answer), onPressed: () {}),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
