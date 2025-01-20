import 'package:contxt/models/img_post_model.dart';
import 'package:flutter/material.dart';

class FullScreenImage extends StatelessWidget {
  static const routeName = '/full-screen-image';
  final ImgPostModel post;

  const FullScreenImage({super.key, required this.post});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Image'),
      ),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Image.network(post.imgPostUrl),
            Padding(
              padding: const EdgeInsets.all(16.0),
              child: Text(post.imgPostDesc),
            ),
          ],
        ),
      ),
    );
  }
}
