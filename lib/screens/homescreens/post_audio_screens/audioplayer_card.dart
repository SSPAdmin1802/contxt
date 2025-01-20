import 'package:contxt/models/audio_post_model.dart';
import 'package:flutter/material.dart';
import 'package:just_audio/just_audio.dart';

class AudioCard extends StatelessWidget {
  final AdoPostModel audioFile;
  final AudioPlayer _audioPlayer = AudioPlayer();

 AudioCard({super.key, required this.audioFile});

  @override
  Widget build(BuildContext context) {
    return Card(
      child: ListTile(
        title: Text(audioFile.uplodrId),
        subtitle: Text(audioFile.uploadedTime),
        trailing: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            IconButton(
              icon: const Icon(Icons.play_arrow),
              onPressed: () async {
                await _audioPlayer.setUrl(audioFile.adoPostUrl);
                _audioPlayer.play();
              },
            ),
            IconButton(
              icon: const Icon(Icons.pause),
              onPressed: () {
                _audioPlayer.pause();
              },
            ),
            IconButton(
              icon: const Icon(Icons.share),
              onPressed: () {
                // Implement share functionality
              },
            ),
            IconButton(
              icon: const Icon(Icons.thumb_up),
              onPressed: () {
                // Implement like functionality
              },
            ),
            IconButton(
              icon: const Icon(Icons.question_answer),
              onPressed: () {
                // Implement ask functionality
              },
            ),
          ],
        ),
      ),
    );
  }
}
