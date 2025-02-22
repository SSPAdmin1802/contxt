import 'package:contxt/controllers/posts/imagepost_provider.dart';
import 'package:contxt/models/user_model.dart';
import 'package:contxt/widgets/imagepostcard.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class HomeScreen extends ConsumerWidget {
  static const routeName = '/home-screen';
  final Contxtuser user;
  const HomeScreen({super.key, required this.user});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final postsAsyncValue = ref.watch(imagePostsProvider);
    // final user = ref.watch(authRepositoryProvider).currentUserData;
    // if (user == null) {
    //   return const Center(
    //       child: CircularProgressIndicator(
    //     color: Colors.red,
    //   ));
    // }
    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              // Color(0xff71c3f7),
              // Color(0xff58a2e0),
              Color(0xfff9f7f3),
              Color(0xfff9f7f3),
            ],
          ),
        ),
        child: postsAsyncValue.when(
          data: (posts) {
            return SingleChildScrollView(
              child: Column(
                children: posts.map((post) {
                  return PostCard(
                    post: post,
                    user: user,
                  );
                }).toList(),
              ),
            );
          },
          loading: () => const Center(
              child: CircularProgressIndicator(
            color: Colors.red,
          )),
          error: (error, stack) => Center(child: Text('Error: $error')),
        ),
      ),
    );
  }
}
