import 'dart:async';
import 'dart:developer';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:agora_rtc_engine/agora_rtc_engine.dart';
import '../../bloc/video_call/video_call_cubit.dart';
import '../../../core/constants/app_constants.dart';
import '../../../domain/entities/user.dart';
import 'video_call_view_model.dart';

class VideoCallScreen extends StatefulWidget {
  final User user;

  const VideoCallScreen({super.key, required this.user});

  @override
  State<VideoCallScreen> createState() => _VideoCallScreenState();
}

class _VideoCallScreenState extends State<VideoCallScreen> {
  late VideoCallViewModel _viewModel;
  int? _remoteUid;
  bool _isMuted = false;
  bool _isVideoEnabled = true;

  // Remote user states
  bool _remoteUserVideoEnabled = true;
  bool _remoteUserAudioEnabled = true;

  // Draggable local video position
  Offset _localVideoPosition = const Offset(20, 50);

  @override
  void initState() {
    super.initState();
    _viewModel = VideoCallViewModel(
      videoCallCubit: context.read<VideoCallCubit>(),
    );
    // Initialize state from cubit
    _isMuted = _viewModel.videoCallCubit.isMuted;
    _isVideoEnabled = _viewModel.videoCallCubit.isVideoEnabled;
    _initializeCall();
  }

  Future<void> _initializeCall() async {
    await _viewModel.initialize();
    if (mounted) {
      await _viewModel.joinChannel(
        AppConstants.defaultChannelName,
        DateTime.now().hashCode,
      );
    }
  }

  @override
  void dispose() {
    _viewModel.leaveChannel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.user.fullName),
        actions: [
          if (_remoteUid != null) ...[
            if (!_remoteUserAudioEnabled)
              const Icon(Icons.mic_off, color: Colors.red),
            if (!_remoteUserVideoEnabled)
              const Icon(Icons.videocam_off, color: Colors.red),
          ],
        ],
      ),
      backgroundColor: Colors.black,
      body: BlocListener<VideoCallCubit, VideoCallState>(
        listener: (context, state) {
          if (state is VideoCallError) {
            log('Video Call Error: ${state.message}');
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text(state.message),
                backgroundColor: Colors.red,
                duration: const Duration(seconds: 5),
              ),
            );
          } else if (state is VideoCallLeft) {
            Navigator.of(context).pop();
          } else if (state is VideoCallUserLeft) {
            setState(() {
              _remoteUid = null;
            });
          } else if (state is VideoCallMuteToggled) {
            setState(() {
              _isMuted = state.isMuted;
            });
            log('Mute state updated: $_isMuted');
          } else if (state is VideoCallVideoToggled) {
            setState(() {
              _isVideoEnabled = state.isVideoEnabled;
            });
            log('Video state updated: $_isVideoEnabled');
          } else if (state is VideoCallRemoteVideoStateChanged) {
            if (state.remoteUid == _remoteUid) {
              setState(() {
                _remoteUserVideoEnabled = state.isVideoEnabled;
              });
              log('Remote user video state changed: ${state.isVideoEnabled}');
            }
          } else if (state is VideoCallRemoteAudioStateChanged) {
            if (state.remoteUid == _remoteUid) {
              setState(() {
                _remoteUserAudioEnabled = state.isAudioEnabled;
              });
              log('Remote user audio state changed: ${state.isAudioEnabled}');
            }
          }
        },
        child: BlocBuilder<VideoCallCubit, VideoCallState>(
          builder: (context, state) {
            if (state is VideoCallLoading) {
              return const Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    CircularProgressIndicator(color: Colors.white),
                    SizedBox(height: 16),
                    Text(
                      'Initializing call...',
                      style: TextStyle(color: Colors.white),
                    ),
                    SizedBox(height: 8),
                    Text(
                      'Please check console for debug info',
                      style: TextStyle(color: Colors.white70, fontSize: 12),
                    ),
                  ],
                ),
              );
            }

            return Stack(
              children: [
                // Remote Video (Full Screen)
                _buildRemoteVideoView(),

                // Draggable Local Video
                _buildDraggableLocalVideo(),

                // Bottom Controls
                _buildBottomControls(),
              ],
            );
          },
        ),
      ),
    );
  }

  Widget _buildRemoteVideoView() {
    return Positioned.fill(
      child: _remoteUid == null
          ? Container(
              color: Colors.grey[900],
              child: Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Icon(
                      Icons.person_off,
                      size: 64,
                      color: Colors.white54,
                    ),
                    const SizedBox(height: 16),
                    Text(
                      'Waiting for ${widget.user.fullName} to join...',
                      style: const TextStyle(
                        color: Colors.white54,
                        fontSize: 16,
                      ),
                    ),
                  ],
                ),
              ),
            )
          : _remoteUserVideoEnabled
          ? Stack(
              children: [
                ClipRRect(
                  child: AgoraVideoView(
                    controller: VideoViewController.remote(
                      rtcEngine: _viewModel.videoCallCubit.engine,
                      canvas: VideoCanvas(
                        uid: _remoteUid!,
                        sourceType: VideoSourceType.videoSourceCamera,
                      ),
                      connection: const RtcConnection(
                        channelId: AppConstants.defaultChannelName,
                      ),
                    ),
                  ),
                ),
              ],
            )
          : Container(
              color: Colors.grey[800],
              child: Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Icon(
                      Icons.videocam_off,
                      size: 64,
                      color: Colors.white54,
                    ),
                    const SizedBox(height: 16),
                    Text(
                      '${widget.user.fullName} has turned off their camera',
                      style: const TextStyle(
                        color: Colors.white54,
                        fontSize: 16,
                      ),
                      textAlign: TextAlign.center,
                    ),
                  ],
                ),
              ),
            ),
    );
  }

  Widget _buildDraggableLocalVideo() {
    return Positioned(
      left: _localVideoPosition.dx,
      top: _localVideoPosition.dy,
      child: GestureDetector(
        onPanUpdate: (details) {
          setState(() {
            _localVideoPosition += details.delta;
            final screenSize = MediaQuery.of(context).size;
            _localVideoPosition = Offset(
              _localVideoPosition.dx.clamp(0, screenSize.width - 120),
              _localVideoPosition.dy.clamp(0, screenSize.height - 160),
            );
          });
        },
        child: Container(
          width: 120,
          height: 160,
          decoration: BoxDecoration(
            color: Colors.grey[800],
            borderRadius: BorderRadius.circular(12),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.3),
                blurRadius: 8,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(10),
            child: _isVideoEnabled
                ? AgoraVideoView(
                    controller: VideoViewController(
                      rtcEngine: _viewModel.videoCallCubit.engine,
                      canvas: const VideoCanvas(uid: 0),
                    ),
                  )
                : Container(
                    color: Colors.grey[700],
                    child: const Center(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(
                            Icons.videocam_off,
                            size: 24,
                            color: Colors.white54,
                          ),
                          SizedBox(height: 4),
                          Text(
                            'Camera Off',
                            style: TextStyle(
                              color: Colors.white54,
                              fontSize: 10,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
          ),
        ),
      ),
    );
  }

  Widget _buildBottomControls() {
    return Positioned(
      bottom: 0,
      left: 0,
      right: 0,
      child: SafeArea(
        child: Container(
          padding: const EdgeInsets.all(24),
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.bottomCenter,
              end: Alignment.topCenter,
              colors: [Colors.black.withValues(alpha: 0.8), Colors.transparent],
            ),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: [
              // Mute Button
              _buildControlButton(
                icon: _isMuted ? Icons.mic_off : Icons.mic,
                backgroundColor: _isMuted ? Colors.red : Colors.white24,
                onPressed: () {
                  log('Mute button pressed, current state: $_isMuted');
                  log('Cubit mute state: ${_viewModel.videoCallCubit.isMuted}');
                  _viewModel.toggleMute();
                },
              ),

              // Video Button
              _buildControlButton(
                icon: _isVideoEnabled ? Icons.videocam : Icons.videocam_off,
                backgroundColor: _isVideoEnabled ? Colors.white24 : Colors.red,
                onPressed: () {
                  log('Video button pressed, current state: $_isVideoEnabled');
                  log(
                    'Cubit video state: ${_viewModel.videoCallCubit.isVideoEnabled}',
                  );
                  _viewModel.toggleVideo();
                },
              ),

              // End Call Button
              _buildControlButton(
                icon: Icons.call_end,
                backgroundColor: Colors.red,
                onPressed: () => _viewModel.leaveChannel(),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildControlButton({
    required IconData icon,
    required Color backgroundColor,
    required VoidCallback onPressed,
  }) {
    return GestureDetector(
      onTap: onPressed,
      child: Container(
        width: 56,
        height: 56,
        decoration: BoxDecoration(
          color: backgroundColor,
          shape: BoxShape.circle,
        ),
        child: Icon(icon, color: Colors.white, size: 24),
      ),
    );
  }
}
