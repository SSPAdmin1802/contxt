import 'package:contxt/controllers/posts/imagepost_provider.dart';
import 'package:contxt/widgets/imagepostcard.dart';
import 'package:contxt/screens/upload/imagepostupload.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class HomeScreen extends ConsumerWidget {
  static const routeName = '/home-screen';
  const HomeScreen({super.key});

  //  final List<ImgPostModel> posts = [
  //   ImgPostModel(
  //     imgPostUrl: 'https://images.pexels.com/photos/1324803/pexels-photo-1324803.jpeg?auto=compress&cs=tinysrgb&w=1260&h=750&dpr=1',
  //     imgPostId:'1',
  //     likes: [],
  //     shares: [],
  //     comments: [],
  //     uplodrId: 'shiva',
  //     uplodedTime: '2 hours ago',
  //     imgPostDesc: 'This is a description of the first image.',
  //   ),
  //   ImgPostModel(
  //     imgPostUrl: 'https://images.pexels.com/photos/1519088/pexels-photo-1519088.jpeg?auto=compress&cs=tinysrgb&w=1260&h=750&dpr=1',
  //     imgPostId:'2',
  //     likes: [],
  //     shares: [],
  //     comments: [],
  //     uplodrId: 'shiva',
  //     uplodedTime: '2 hours ago',
  //     imgPostDesc: 'This is a description of the second image.',
  //   ),
  //   ImgPostModel(
  //     imgPostUrl: 'https://images.pexels.com/photos/884788/pexels-photo-884788.jpeg?auto=compress&cs=tinysrgb&w=1260&h=750&dpr=1',
  //     imgPostId:'1',
  //     likes: [],
  //     shares: [],
  //     comments: [],
  //     uplodrId: 'shiva',
  //     uplodedTime: '2 hours ago',
  //     imgPostDesc: 'This is a description of the first image.',
  //   ),
  //   // Add more posts as needed
  // ];

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final postsAsyncValue = ref.watch(imagePostsProvider);
    return Scaffold(
      appBar: AppBar(
        title: const Text('Home'),
        leading: const Padding(
            padding: EdgeInsets.all(5.0), child: Center(child: Text('Contxt'))
            // Image.network('https://via.placeholder.com/50'), // Logo
            ),
        actions: [
          IconButton(
            icon: const Icon(Icons.notifications),
            onPressed: () {
              // Handle notification button press
            },
          ),
          IconButton(
            icon: const Icon(Icons.add_a_photo),
            onPressed: () {
              // Handle add image button press
              Navigator.pushNamed(
                context,
                PicPostUploadScreen.routeName,
              );
            },
          ),
        ],
      ),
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
