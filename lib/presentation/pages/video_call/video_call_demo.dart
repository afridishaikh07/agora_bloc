//! without any statemanagement . implementation of screen sharing
// import 'dart:developer';

// import 'package:agora_bloc/core/constants/app_constants.dart';
// import 'package:flutter/material.dart';
// import 'package:agora_rtc_engine/agora_rtc_engine.dart';
// import 'package:permission_handler/permission_handler.dart';

// class VideoCallScreen extends StatefulWidget {
//   final String userName;

//   const VideoCallScreen({super.key, required this.userName});

//   @override
//   State<VideoCallScreen> createState() => _VideoCallScreenState();
// }

// class _VideoCallScreenState extends State<VideoCallScreen> {
//   late RtcEngine _engine;
//   bool _isInitialized = false;
//   bool _isMuted = false;
//   bool _isVideoEnabled = true;
//   bool _isScreenSharing = false;

//   int? _remoteUid;
//   int? _remoteScreenUid; // Screen sharing UID
//   bool _remoteVideoEnabled = true;
//   bool _remoteAudioEnabled = true;
//   bool _remoteScreenSharing = false;

//   Offset _localVideoPosition = const Offset(20, 50);

//   @override
//   void initState() {
//     super.initState();
//     _initializeEngine();
//   }

//   Future<void> _initializeEngine() async {
//     try {
//       // Request permissions
//       final statuses = await [
//         Permission.camera,
//         Permission.microphone,
//       ].request();
//       if (statuses[Permission.camera] != PermissionStatus.granted ||
//           statuses[Permission.microphone] != PermissionStatus.granted) {
//         throw Exception('Camera and microphone permissions are required');
//       }

//       // Create and initialize engine
//       _engine = createAgoraRtcEngine();
//       await _engine.initialize(
//         const RtcEngineContext(
//           appId: AppConstants.agoraAppId,
//           channelProfile: ChannelProfileType.channelProfileCommunication,
//         ),
//       );

//       // Enable audio/video
//       await _engine.enableAudio();
//       await _engine.enableVideo();
//       await _engine.startPreview();

//       // Set up event handlers
//       _engine.registerEventHandler(
//         RtcEngineEventHandler(
//           onJoinChannelSuccess: (connection, elapsed) {
//             log('Joined channel successfully');
//           },
//           onUserJoined: (connection, remoteUid, elapsed) {
//             log('Remote user joined: $remoteUid');
//             // Don't set _remoteUid here for screen share UIDs
//             if (remoteUid < 1000000) {
//               setState(() {
//                 _remoteUid = remoteUid;
//                 _remoteVideoEnabled = true;
//                 _remoteAudioEnabled = true;
//               });
//             }
//           },
//           onUserOffline: (connection, remoteUid, reason) {
//             log('Remote user left: $remoteUid');
//             if (remoteUid == _remoteUid) {
//               setState(() {
//                 _remoteUid = null;
//                 _remoteVideoEnabled = false;
//                 _remoteAudioEnabled = false;
//               });
//             } else if (remoteUid == _remoteScreenUid) {
//               setState(() {
//                 _remoteScreenUid = null;
//                 _remoteScreenSharing = false;
//               });
//             }
//           },
//           onRemoteVideoStateChanged: (connection, remoteUid, state, reason, elapsed) {
//             log(
//               "Video state changed: $remoteUid, state=$state, reason=$reason",
//             );

//             // Handle screen share stream (UIDs typically >= 1000000)
//             if (remoteUid >= 1000000) {
//               setState(() {
//                 _remoteScreenUid = remoteUid;
//                 _remoteScreenSharing =
//                     state == RemoteVideoState.remoteVideoStateDecoding;
//               });
//               log(
//                 'Screen share state: $_remoteScreenSharing for UID: $remoteUid',
//               );
//             }
//             // Handle regular video stream
//             else if (remoteUid == _remoteUid) {
//               setState(() {
//                 _remoteVideoEnabled =
//                     state == RemoteVideoState.remoteVideoStateDecoding;
//               });
//               log(
//                 'Remote video state: $_remoteVideoEnabled for UID: $remoteUid',
//               );
//             }
//           },
//           onRemoteAudioStateChanged:
//               (connection, remoteUid, state, reason, elapsed) {
//                 // Only handle audio for the main remote user, not screen share
//                 if (remoteUid == _remoteUid) {
//                   setState(() {
//                     _remoteAudioEnabled =
//                         state != RemoteAudioState.remoteAudioStateStopped;
//                   });
//                 }
//               },
//           onError: (error, msg) {
//             log('Agora error: $error - $msg');
//             _showError('Error: $msg');
//           },
//         ),
//       );

//       setState(() {
//         _isInitialized = true;
//       });

//       // Join channel
//       await _joinChannel();
//     } catch (e) {
//       log('Initialization error: $e');
//       _showError('Failed to initialize: $e');
//     }
//   }

//   Future<void> _joinChannel() async {
//     if (!_isInitialized) return;

//     try {
//       await _engine.joinChannel(
//         token: '',
//         channelId: "test_channel",
//         uid: 0,
//         options: const ChannelMediaOptions(
//           channelProfile: ChannelProfileType.channelProfileCommunication,
//           clientRoleType: ClientRoleType.clientRoleBroadcaster,
//           publishCameraTrack: true,
//           publishMicrophoneTrack: true,
//           autoSubscribeVideo: true,
//           autoSubscribeAudio: true,
//         ),
//       );
//     } catch (e) {
//       log('Join channel error: $e');
//       _showError('Failed to join channel: $e');
//     }
//   }

//   Future<void> _leaveChannel() async {
//     try {
//       if (_isScreenSharing) {
//         await _stopScreenSharing();
//       }
//       await _engine.leaveChannel();
//       setState(() {
//         _remoteUid = null;
//         _remoteScreenUid = null;
//         _remoteScreenSharing = false;
//       });
//     } catch (e) {
//       log('Leave channel error: $e');
//     }
//   }

//   Future<void> _toggleMute() async {
//     try {
//       await _engine.muteLocalAudioStream(!_isMuted);
//       setState(() {
//         _isMuted = !_isMuted;
//       });
//     } catch (e) {
//       log('Toggle mute error: $e');
//     }
//   }

//   Future<void> _toggleVideo() async {
//     try {
//       await _engine.muteLocalVideoStream(!_isVideoEnabled);
//       setState(() {
//         _isVideoEnabled = !_isVideoEnabled;
//       });
//     } catch (e) {
//       log('Toggle video error: $e');
//     }
//   }

//   Future<void> _toggleScreenSharing() async {
//     try {
//       if (_isScreenSharing) {
//         await _stopScreenSharing();
//       } else {
//         await _startScreenSharing();
//       }
//     } catch (e) {
//       log('Toggle screen share error: $e');
//       _showError('Screen sharing failed: $e');
//     }
//   }

//   Future<void> _startScreenSharing() async {
//     try {
//       await _engine.startScreenCapture(
//         const ScreenCaptureParameters2(
//           captureVideo: true,
//           captureAudio: false,
//           videoParams: ScreenVideoParameters(
//             dimensions: VideoDimensions(width: 1280, height: 720),
//             frameRate: 15,
//             bitrate: 1200,
//           ),
//         ),
//       );

//       await _engine.updateChannelMediaOptions(
//         const ChannelMediaOptions(
//           publishCameraTrack: false,
//           publishScreenTrack: true,
//         ),
//       );

//       setState(() {
//         _isScreenSharing = true;
//       });
//     } catch (e) {
//       rethrow;
//     }
//   }

//   Future<void> _stopScreenSharing() async {
//     try {
//       await _engine.stopScreenCapture();
//       await _engine.updateChannelMediaOptions(
//         const ChannelMediaOptions(
//           publishCameraTrack: true,
//           publishScreenTrack: false,
//         ),
//       );

//       setState(() {
//         _isScreenSharing = false;
//       });
//     } catch (e) {
//       rethrow;
//     }
//   }

//   void _showError(String message) {
//     ScaffoldMessenger.of(context).showSnackBar(
//       SnackBar(
//         content: Text(message),
//         backgroundColor: Colors.red,
//         duration: const Duration(seconds: 3),
//       ),
//     );
//   }

//   @override
//   void dispose() {
//     _leaveChannel();
//     _engine.release();
//     super.dispose();
//   }

//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       appBar: AppBar(
//         title: Text(widget.userName),
//         actions: [
//           if (_remoteUid != null) ...[
//             if (!_remoteAudioEnabled)
//               const Icon(Icons.mic_off, color: Colors.red),
//             if (!_remoteVideoEnabled && !_remoteScreenSharing)
//               const Icon(Icons.videocam_off, color: Colors.red),
//             if (_remoteScreenSharing)
//               const Icon(Icons.screen_share, color: Colors.blue),
//           ],
//         ],
//       ),
//       backgroundColor: Colors.black,
//       body: !_isInitialized
//           ? const Center(
//               child: Column(
//                 mainAxisAlignment: MainAxisAlignment.center,
//                 children: [
//                   CircularProgressIndicator(color: Colors.white),
//                   SizedBox(height: 16),
//                   Text(
//                     'Initializing...',
//                     style: TextStyle(color: Colors.white),
//                   ),
//                 ],
//               ),
//             )
//           : Stack(
//               children: [
//                 // Remote Video
//                 _buildRemoteVideo(),

//                 // Local Video (Draggable)
//                 _buildLocalVideo(),

//                 // Controls
//                 _buildControls(),
//               ],
//             ),
//     );
//   }

//   Widget _buildRemoteVideo() {
//     return Positioned.fill(
//       child: _remoteScreenSharing && _remoteScreenUid != null
//           ? Stack(
//               children: [
//                 // Screen share as primary view
//                 AgoraVideoView(
//                   controller: VideoViewController.remote(
//                     rtcEngine: _engine,
//                     canvas: VideoCanvas(uid: _remoteScreenUid!),
//                     connection: const RtcConnection(channelId: "test_channel"),
//                   ),
//                 ),
//                 // Screen sharing indicator
//                 Positioned(
//                   top: 16,
//                   left: 16,
//                   child: Container(
//                     padding: const EdgeInsets.symmetric(
//                       horizontal: 8,
//                       vertical: 4,
//                     ),
//                     decoration: BoxDecoration(
//                       color: Colors.blue.withOpacity(0.8),
//                       borderRadius: BorderRadius.circular(12),
//                     ),
//                     child: const Row(
//                       mainAxisSize: MainAxisSize.min,
//                       children: [
//                         Icon(Icons.screen_share, color: Colors.white, size: 16),
//                         SizedBox(width: 4),
//                         Text(
//                           'Screen Sharing',
//                           style: TextStyle(color: Colors.white, fontSize: 12),
//                         ),
//                       ],
//                     ),
//                   ),
//                 ),
//               ],
//             )
//           : _remoteUid == null
//           ? Container(
//               color: Colors.grey[900],
//               child: Center(
//                 child: Column(
//                   mainAxisAlignment: MainAxisAlignment.center,
//                   children: [
//                     const Icon(
//                       Icons.person_off,
//                       size: 64,
//                       color: Colors.white54,
//                     ),
//                     const SizedBox(height: 16),
//                     Text(
//                       'Waiting for ${widget.userName}...',
//                       style: const TextStyle(
//                         color: Colors.white54,
//                         fontSize: 16,
//                       ),
//                     ),
//                   ],
//                 ),
//               ),
//             )
//           : _remoteVideoEnabled
//           ? AgoraVideoView(
//               controller: VideoViewController.remote(
//                 rtcEngine: _engine,
//                 canvas: VideoCanvas(uid: _remoteUid!),
//                 connection: const RtcConnection(channelId: "test_channel"),
//               ),
//             )
//           : Container(
//               color: Colors.grey[800],
//               child: Center(
//                 child: Column(
//                   mainAxisAlignment: MainAxisAlignment.center,
//                   children: [
//                     const Icon(
//                       Icons.videocam_off,
//                       size: 64,
//                       color: Colors.white54,
//                     ),
//                     const SizedBox(height: 16),
//                     Text(
//                       '${widget.userName} turned off camera',
//                       style: const TextStyle(
//                         color: Colors.white54,
//                         fontSize: 16,
//                       ),
//                     ),
//                   ],
//                 ),
//               ),
//             ),
//     );
//   }

//   Widget _buildLocalVideo() {
//     return Positioned(
//       left: _localVideoPosition.dx,
//       top: _localVideoPosition.dy,
//       child: GestureDetector(
//         onPanUpdate: (details) {
//           setState(() {
//             _localVideoPosition += details.delta;
//             final size = MediaQuery.of(context).size;
//             _localVideoPosition = Offset(
//               _localVideoPosition.dx.clamp(0, size.width - 120),
//               _localVideoPosition.dy.clamp(0, size.height - 160),
//             );
//           });
//         },
//         child: Container(
//           width: 120,
//           height: 160,
//           decoration: BoxDecoration(
//             color: Colors.black,
//             borderRadius: BorderRadius.circular(12),
//             border: Border.all(color: Colors.white54, width: 1),
//           ),
//           child: ClipRRect(
//             borderRadius: BorderRadius.circular(12),
//             child: _isScreenSharing
//                 ? Container(
//                     color: Colors.blue[900],
//                     child: const Center(
//                       child: Column(
//                         mainAxisAlignment: MainAxisAlignment.center,
//                         children: [
//                           Icon(
//                             Icons.screen_share,
//                             color: Colors.white54,
//                             size: 24,
//                           ),
//                           SizedBox(height: 4),
//                           Text(
//                             'Sharing',
//                             style: TextStyle(
//                               color: Colors.white54,
//                               fontSize: 10,
//                             ),
//                           ),
//                         ],
//                       ),
//                     ),
//                   )
//                 : _isVideoEnabled
//                 ? AgoraVideoView(
//                     controller: VideoViewController(
//                       rtcEngine: _engine,
//                       canvas: const VideoCanvas(uid: 0),
//                     ),
//                   )
//                 : Container(
//                     color: Colors.grey[800],
//                     child: const Center(
//                       child: Column(
//                         mainAxisAlignment: MainAxisAlignment.center,
//                         children: [
//                           Icon(
//                             Icons.videocam_off,
//                             color: Colors.white54,
//                             size: 24,
//                           ),
//                           SizedBox(height: 4),
//                           Text(
//                             'Camera Off',
//                             style: TextStyle(
//                               color: Colors.white54,
//                               fontSize: 10,
//                             ),
//                           ),
//                         ],
//                       ),
//                     ),
//                   ),
//           ),
//         ),
//       ),
//     );
//   }

//   Widget _buildControls() {
//     return Positioned(
//       bottom: 0,
//       left: 0,
//       right: 0,
//       child: SafeArea(
//         child: Container(
//           padding: const EdgeInsets.all(24),
//           decoration: BoxDecoration(
//             gradient: LinearGradient(
//               begin: Alignment.bottomCenter,
//               end: Alignment.topCenter,
//               colors: [Colors.black.withOpacity(0.8), Colors.transparent],
//             ),
//           ),
//           child: Row(
//             mainAxisAlignment: MainAxisAlignment.spaceEvenly,
//             children: [
//               _controlButton(
//                 icon: _isMuted ? Icons.mic_off : Icons.mic,
//                 color: _isMuted ? Colors.red : Colors.white,
//                 onTap: _toggleMute,
//               ),
//               _controlButton(
//                 icon: _isVideoEnabled ? Icons.videocam : Icons.videocam_off,
//                 color: _isVideoEnabled ? Colors.white : Colors.red,
//                 onTap: _toggleVideo,
//               ),
//               _controlButton(
//                 icon: _isScreenSharing
//                     ? Icons.stop_screen_share
//                     : Icons.screen_share,
//                 color: _isScreenSharing ? Colors.blue : Colors.white,
//                 onTap: _toggleScreenSharing,
//               ),
//               _controlButton(
//                 icon: Icons.call_end,
//                 color: Colors.red,
//                 onTap: () {
//                   _leaveChannel();
//                   Navigator.pop(context);
//                 },
//               ),
//             ],
//           ),
//         ),
//       ),
//     );
//   }

//   Widget _controlButton({
//     required IconData icon,
//     required Color color,
//     required VoidCallback onTap,
//   }) {
//     return GestureDetector(
//       onTap: onTap,
//       child: Container(
//         width: 56,
//         height: 56,
//         decoration: BoxDecoration(
//           color: color.withOpacity(0.2),
//           shape: BoxShape.circle,
//         ),
//         child: Icon(icon, color: color, size: 24),
//       ),
//     );
//   }
// }
