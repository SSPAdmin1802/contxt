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