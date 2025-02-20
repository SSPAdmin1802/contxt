import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:stream_video_flutter/stream_video_flutter.dart';

class AudioRoomCallScreen extends StatefulWidget {
  final Call audioRoomCall;

  const AudioRoomCallScreen({super.key, required this.audioRoomCall});

  @override
  State<AudioRoomCallScreen> createState() => _AudioRoomCallScreenState();
}

class _AudioRoomCallScreenState extends State<AudioRoomCallScreen>
    with WidgetsBindingObserver {
  late CallState _callState;
  bool microphoneEnabled = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _callState = widget.audioRoomCall.state.value;
    widget.audioRoomCall.onPermissionRequest = (permissionRequest) {
      widget.audioRoomCall.grantPermissions(
        userId: permissionRequest.user.id,
        permissions: permissionRequest.permissions.toList(),
      );
    };
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    // Leave the call when the widget is disposed
    _leaveCall();
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    super.didChangeAppLifecycleState(state);
    if (state == AppLifecycleState.detached) {
      // App is about to be terminated
      // print('App is being detached!');
      _leaveCall();
    }
  }

  Future<void> _leaveCall() async {
    try {
      await widget.audioRoomCall.leave();
      if (kDebugMode) {
        print('Call left successfully.');
      }
    } catch (e) {
      if (kDebugMode) {
        print('Error leaving call: $e');
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Audio Room', style: TextStyle(fontSize: 25, fontWeight: FontWeight.bold)),
        leading: const SizedBox(),
        actions: [
          TextButton(
            onPressed: () async {
              await _leaveCall();
              if (context.mounted) {
                Navigator.of(context).pop();
              }
            },
            child: const Text('Leave call', style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        child: microphoneEnabled
            ? const Icon(Icons.mic)
            : const Icon(Icons.mic_off),
        onPressed: () {
          if (microphoneEnabled) {
            widget.audioRoomCall.setMicrophoneEnabled(enabled: false);
            setState(() {
              microphoneEnabled = false;
            });
          } else {
            if (!widget.audioRoomCall.hasPermission(CallPermission.sendAudio)) {
              widget.audioRoomCall.requestPermissions(
                [CallPermission.sendAudio],
              );
            }
            widget.audioRoomCall.setMicrophoneEnabled(enabled: true);
            setState(() {
              microphoneEnabled = true;
            });
          }
        },
      ),
      body: StreamBuilder<CallState>(
        initialData: _callState,
        stream: widget.audioRoomCall.state.valueStream,
        builder: (context, snapshot) {
          if (snapshot.hasError) {
            return const Center(
              child: Text('Cannot fetch call state.'),
            );
          }
          if (snapshot.hasData && !snapshot.hasError) {
            var callState = snapshot.data!;

            return GridView.builder(
              itemBuilder: (BuildContext context, int index) {
                return Align(
                  widthFactor: 0.8,
                  child: StreamCallParticipant(
                    call: widget.audioRoomCall,
                    backgroundColor: Colors.transparent,
                    participant: callState.callParticipants[index],
                    showParticipantLabel: true,
                    showConnectionQualityIndicator: false,
                    userAvatarTheme: const StreamUserAvatarThemeData(
                      constraints: BoxConstraints.expand(
                        height: 100,
                        width: 100,
                      ),
                    ),
                  ),
                );
              },
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 3,
              ),
              itemCount: callState.callParticipants.length,
            );
          }

          return const Center(
            child: CircularProgressIndicator(),
          );
        },
      ),
    );
  }
}
// import 'package:flutter/material.dart';
// import 'package:stream_video/stream_video.dart';
// import 'dart:async';

// class CallScreen extends StatefulWidget {
//   final String userId;
//   final bool isVideoCall;

//   const CallScreen({super.key, required this.userId, required this.isVideoCall});

//   @override
//   _CallScreenState createState() => _CallScreenState();
// }

// class _CallScreenState extends State<CallScreen> {
//   late Call _call; // Use the Call class from Stream Video SDK
//   Duration _callDuration = const Duration();
//   bool _isMuted = false;
//   Timer? _timer;

//   @override
//   void initState() {
//     super.initState();
//     _startCall();
//   }

//   void _startCall() async {
//     // Create a call instance
//     _call = StreamVideo.instance.makeCall(
//       callType: widget.isVideoCall ? StreamCallType.defaultType() : StreamCallType.audioRoom(),
//       id: 'call_${widget.userId}',
//     );

//     await _call.getOrCreate(memberIds: [widget.userId]);
//     await _call.join();

//     // Start a timer to track call duration
//     _startCallTimer();
//   }

//   void _startCallTimer() {
//     _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
//       setState(() {
//         _callDuration += const Duration(seconds: 1);
//       });
//     });
//   }

//   void _endCall() {
//     _timer?.cancel(); // Stop the timer
//     _call.end();
//     Navigator.pop(context);
//   }

//   void _toggleMute() async {
//     setState(() {
//       _isMuted = !_isMuted;
//     });

//     // Mute or unmute the local audio stream
//     if (_isMuted) {
//       await _call.muteSelf(); // Mute self
//     } else {
//       await _call.muteSelf(track: TrackType.audio); // Unmute self
//     }
//   }

//   @override
//   void dispose() {
//     _timer?.cancel(); // Cancel the timer when the widget is disposed
//     super.dispose();
//   }

//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       appBar: AppBar(
//         title: Text('Call with ${widget.userId}'),
//       ),
//       body: widget.isVideoCall ? _buildVideoCallUI() : _buildVoiceCallUI(),
//     );
//   }

//   Widget _buildVoiceCallUI() {
//     return Column(
//       mainAxisAlignment: MainAxisAlignment.center,
//       children: [
//         Text(
//           'Duration: ${_callDuration.inMinutes}:${(_callDuration.inSeconds % 60).toString().padLeft(2, '0')}',
//           style: const TextStyle(fontSize: 24),
//         ),
//         Row(
//           mainAxisAlignment: MainAxisAlignment.center,
//           children: [
//             IconButton(
//               icon: Icon(_isMuted ? Icons.mic_off : Icons.mic),
//               onPressed: _toggleMute,
//               tooltip: 'Mute/Unmute',
//             ),
//             IconButton(
//               icon: const Icon(Icons.call_end),
//               onPressed: _endCall,
//               tooltip: 'End Call',
//             ),
//           ],
//         ),
//       ],
//     );
//   }

//   Widget _buildVideoCallUI() {
//     return Stack(
//       children: [
//         // Placeholder for video feed
//         Center(child: Text('Video feed for ${widget.userId}')),
//         Positioned(
//           top: 20,
//           left: 20,
//           child: Text(
//             'Duration: ${_callDuration.inMinutes}:${(_callDuration.inSeconds % 60).toString().padLeft(2, '0')}',
//             style: const TextStyle(fontSize: 24, color: Colors.white),
//           ),
//         ),
//         Positioned(
//           bottom: 20,
//           left: 20,
//           child: Row(
//             children: [
//               IconButton(
//                 icon: Icon(_isMuted ? Icons.mic_off : Icons.mic),
//                 onPressed: _toggleMute,
//                 tooltip: 'Mute/Unmute',
//               ),
//               IconButton(
//                 icon: const Icon(Icons.call_end),
//                 onPressed: _endCall,
//                 tooltip: 'End Call',
//               ),
//             ],
//           ),
//         ),
//       ],
//     );
//   }
// }