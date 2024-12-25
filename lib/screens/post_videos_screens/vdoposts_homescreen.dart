import 'package:contxt/controllers/posts/videopost_provider.dart';
import 'package:contxt/screens/post_videos_screens/videocardscreen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class VideoListScreen extends ConsumerWidget {
  const VideoListScreen({super.key});
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final videoAsyncValue = ref.watch(videoPostsProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('Videos')),
      body: videoAsyncValue.when(
        data: (videos) {
          return ListView.builder(
            itemCount: videos.length,
            itemBuilder: (context, index) {
              final video = videos[index];
              return VideoCard(video: video);
            },
          );
        },
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (error, stack) => Center(child: Text('Error: $error')),
      ),
    );
  }
}
