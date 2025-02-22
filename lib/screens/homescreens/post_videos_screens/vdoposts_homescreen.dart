import 'package:contxt/controllers/posts/videopost_provider.dart';
import 'package:contxt/models/user_model.dart';
import 'package:contxt/screens/homescreens/post_videos_screens/videocardscreen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../commonutilities.dart';

class VideoListScreen extends ConsumerStatefulWidget {
  final Contxtuser user;
  const VideoListScreen({super.key, required this.user});
  @override
  ConsumerState<VideoListScreen> createState() => _VideoListScreenState();
}

class _VideoListScreenState extends ConsumerState<VideoListScreen> {
  PageController vdoPageController = PageController(initialPage: 0);

  @override
  Widget build(BuildContext context) {
    final videoAsyncValue = ref.watch(videoPostsProvider);

    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              // Color(0xff71c3f7),
              // Color(0xff58a2e0),
              AppColors.back1, AppColors.back2
            ],
          ),
        ),
        child: videoAsyncValue.when(
          data: (videos) {
            return PageView(
              scrollDirection: Axis.vertical,
              controller: vdoPageController,
              children: videos
                  .map((video) => VideoCard(
                        video: video,
                        user: widget.user,
                      ))
                  .toList(),
            );
          },
          loading: () => const Center(child: CircularProgressIndicator()),
          error: (error, stack) => Center(child: Text('Error: $error')),
        ),
      ),
    );
  }
}
