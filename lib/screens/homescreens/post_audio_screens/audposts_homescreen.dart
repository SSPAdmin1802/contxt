import 'package:contxt/controllers/posts/audiopost_provider.dart';
import 'package:contxt/screens/homescreens/post_audio_screens/audioplayer_card.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class AudioListScreen extends ConsumerWidget {
  const AudioListScreen({super.key});
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final audioFilesAsyncValue = ref.watch(audioFilesProvider);

    return Scaffold(      body: audioFilesAsyncValue.when(
        data: (audioFiles) {
          return ListView.builder(
              itemCount: audioFiles.length,
              itemBuilder: (context, index) {
                return AudioCard(audioFile: audioFiles[index]);
              },
            );
        },
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (error, stack) => Center(child: Text('Error: $error')),
      ),
    );
  }
}
