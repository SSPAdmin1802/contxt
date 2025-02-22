import 'package:contxt/controllers/posts/audiopost_provider.dart';
import 'package:contxt/models/user_model.dart';
import 'package:contxt/screens/homescreens/post_audio_screens/audioplayer_card.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../commonutilities.dart';

class AudioListScreen extends ConsumerWidget {
  final Contxtuser user;
  const AudioListScreen({super.key, required this.user});
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final audioFilesAsyncValue = ref.watch(audioFilesProvider);
    // final user = ref.watch(authRepositoryProvider).currentUserData;
    // if (user == null) {
    //   return const Center(child: CircularProgressIndicator());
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
              AppColors.back1, AppColors.back2
              // Color.fromARGB(255, 81, 77, 77),
            ],
          ),
        ),
        child: audioFilesAsyncValue.when(
          data: (audioFiles) {
            return GridView.builder(
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 2, // 3 items in a row
              ),
              padding: const EdgeInsets.all(5),
              itemCount: audioFiles.length,
              itemBuilder: (context, index) {
                return AudioCard(
                  audioFile: audioFiles[index],
                  user: user,
                );
              },
            );
          },
          loading: () => const Center(child: CircularProgressIndicator()),
          error: (error, stack) => Center(child: Text('Error: $error')),
        ),
      ),
    );
  }
}
