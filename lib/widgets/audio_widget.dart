import 'dart:io';
import 'package:flutter_sound/flutter_sound.dart' as sound;
import 'package:audioplayers/audioplayers.dart';
import 'package:flutter/material.dart';
import 'package:path_provider/path_provider.dart';
import 'package:permission_handler/permission_handler.dart';

class AudioPlayerWidget extends StatefulWidget {
  final String? audioUrl;
  final File? audiofile;

  const AudioPlayerWidget({super.key, this.audioUrl, this.audiofile});

  @override
  State<AudioPlayerWidget> createState() => _AudioPlayerWidgetState();
}

class _AudioPlayerWidgetState extends State<AudioPlayerWidget> {
  late AudioPlayer _audioPlayer;
  bool _isPlaying = false;

  @override
  void initState() {
    super.initState();
    _audioPlayer = AudioPlayer();
  }

  @override
  void dispose() {
    _audioPlayer.dispose();
    super.dispose();
  }

  Future<void> _playAudio() async {
    if (_isPlaying) {
      await _audioPlayer.pause();
    } else {
      if (widget.audiofile == null) {
        // Use Source.url to play the audio
        await _audioPlayer.play(UrlSource(widget.audioUrl!));
      } else {
        _audioPlayer.play(DeviceFileSource(widget.audiofile!.path));
      }
    }
    setState(() {
      _isPlaying = !_isPlaying;
    });
  }

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 130,
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
        children: [
          _isPlaying
              ?const Text('Pause Audio')
              :const Text('Play Audio'),
          IconButton(
            icon: Icon(_isPlaying ? Icons.pause : Icons.play_arrow),
            onPressed: _playAudio,
          ),
          
        ],
      ),
    );
  }
}



class AudioRecorderWidget extends StatefulWidget {
  final Function(File? recordedFile) onRecordingComplete;

  const AudioRecorderWidget({required this.onRecordingComplete, super.key});

  @override
  State<AudioRecorderWidget> createState() => _AudioRecorderWidgetState();
}

class _AudioRecorderWidgetState extends State<AudioRecorderWidget> {
  late sound.FlutterSoundRecorder _recorder;
  bool _isRecording = false;
  String? _audioFilePath;

  @override
  void initState() {
    super.initState();
    _recorder = sound.FlutterSoundRecorder();
    _initRecorder();
  }

  @override
  void dispose() {
    _recorder.closeRecorder();
    super.dispose();
  }

  Future<void> _initRecorder() async {
    try {
      await _recorder.openRecorder();
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Failed to initialize recorder: $e')),
      );
    }
  }

  Future<void> _startRecording() async {
    if (!await Permission.microphone.isGranted) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Microphone permission denied')),
      );
      return;
    }

    if (_isRecording) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Recording is already in progress')),
      );
      return;
    }

    try {
      final directory = await getTemporaryDirectory();
      _audioFilePath = '${directory.path}/';

      await _recorder.startRecorder(
        toFile: _audioFilePath,
      );

      setState(() {
        _isRecording = true;
      });
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Failed to start recording: $e')),
      );
    }
  }

  Future<void> _stopRecording() async {
    if (!_isRecording) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('No recording in progress')),
      );
      return;
    }

    try {
      await _recorder.stopRecorder();
      setState(() {
        _isRecording = false;
      });

      // Return the recorded audio file
      if (_audioFilePath != null) {
        final file = File(_audioFilePath!);
        if (file.existsSync()) {
          widget.onRecordingComplete(file); // Pass the file back to the parent
        } else {
          if (!mounted) return;
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Recording file not found')),
          );
          widget.onRecordingComplete(null); // Notify parent of failure
        }
      }
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Failed to stop recording: $e')),
      );
      widget.onRecordingComplete(null); // Notify parent of failure
    }
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        IconButton(
          icon: Icon(
            _isRecording ? Icons.stop : Icons.mic,
            size: 30,
            color: _isRecording ? Colors.red : Colors.blue,
          ),
          onPressed: _isRecording ? _stopRecording : _startRecording,
        ),
      ],
    );
  }
}
