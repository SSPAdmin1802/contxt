import 'package:contxt/controllers/posts/imagepost_provider.dart';
import 'package:contxt/widgets/imagepostcard.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class HomeScreen extends ConsumerWidget {
  static const routeName = '/home-screen';
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final postsAsyncValue = ref.watch(imagePostsProvider);
    return Scaffold(
      
      body: postsAsyncValue.when(
        data: (posts) {
          return SingleChildScrollView(
            child: Column(
              children: posts.map((post) {
                return PostCard(post: post);
              }).toList(),
            ),
          );
        },
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (error, stack) => Center(child: Text('Error: $error')),
      ),
    );
  }
}
