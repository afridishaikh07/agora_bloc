import 'dart:developer';
import 'package:agora_rtc_engine/agora_rtc_engine.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:equatable/equatable.dart';
import 'package:permission_handler/permission_handler.dart';
import '../../../core/constants/app_constants.dart';
import '../../../core/errors/failures.dart';

part 'video_call_state.dart';

class VideoCallCubit extends Cubit<VideoCallState> {
  late RtcEngine engine;
  bool _isInitialized = false;
  bool _isJoined = false;
  bool _isMuted = false;
  bool _isVideoEnabled = true;
  int? _mainUid;

  final Map<int, bool> _remoteUserVideoEnabled = {}; // Camera video states
  final Map<int, bool> _remoteUserAudioEnabled = {}; // Audio states

  VideoCallCubit() : super(VideoCallInitial());

  Future<void> initialize() async {
    if (_isInitialized) return;

    emit(VideoCallLoading());

    try {
      log('Starting Agora initialization...');
      await _requestPermissions();
      log('Permissions granted');

      // Initialize engine for camera and audio
      engine = createAgoraRtcEngine();
      log('Agora engine created');

      await engine.initialize(
        const RtcEngineContext(
          appId: AppConstants.agoraAppId,
          channelProfile: ChannelProfileType.channelProfileCommunication,
        ),
      );
      log('Agora engine initialized');
      await engine.enableVideo();
      await engine.enableAudio();
      log('Video and audio enabled');

      // Register event handlers
      engine.registerEventHandler(
        RtcEngineEventHandler(
          onJoinChannelSuccess: (RtcConnection connection, int elapsed) {
            _isJoined = true;
            _mainUid = connection.localUid;
            emit(VideoCallJoined());
            log('Engine joined channel with UID: ${connection.localUid}');
          },
          onUserJoined: (RtcConnection connection, int remoteUid, int elapsed) {
            _remoteUserVideoEnabled[remoteUid] = true;
            _remoteUserAudioEnabled[remoteUid] = true;

            emit(VideoCallUserJoined(remoteUid));
            log('Remote user joined with UID: $remoteUid');
          },
          onUserOffline:
              (
                RtcConnection connection,
                int remoteUid,
                UserOfflineReasonType reason,
              ) {
                _remoteUserVideoEnabled.remove(remoteUid);
                _remoteUserAudioEnabled.remove(remoteUid);

                emit(VideoCallUserLeft(remoteUid));
                log('Remote user left: $remoteUid');
              },
          onRemoteVideoStateChanged:
              (
                RtcConnection connection,
                int remoteUid,
                RemoteVideoState state,
                RemoteVideoStateReason reason,
                int elapsed,
              ) {
                _remoteUserVideoEnabled[remoteUid] =
                    state != RemoteVideoState.remoteVideoStateStopped;
                emit(
                  VideoCallRemoteVideoStateChanged(
                    remoteUid,
                    _remoteUserVideoEnabled[remoteUid] ?? false,
                  ),
                );
              },
          onRemoteAudioStateChanged:
              (
                RtcConnection connection,
                int remoteUid,
                RemoteAudioState state,
                RemoteAudioStateReason reason,
                int elapsed,
              ) {
                _remoteUserAudioEnabled[remoteUid] =
                    state != RemoteAudioState.remoteAudioStateStopped;
                emit(
                  VideoCallRemoteAudioStateChanged(
                    remoteUid,
                    _remoteUserAudioEnabled[remoteUid] ?? false,
                  ),
                );
              },
          onLocalAudioStateChanged:
              (
                RtcConnection connection,
                LocalAudioStreamState state,
                LocalAudioStreamReason reason,
              ) {
                log('Local audio state changed: $state, reason: $reason');
              },
          onLocalVideoStateChanged:
              (
                VideoSourceType source,
                LocalVideoStreamState state,
                LocalVideoStreamReason reason,
              ) {
                log('Local video state changed: $state, reason: $reason');
              },
          onError: (ErrorCodeType err, String msg) {
            log('Agora engine error: Code=$err, Message=$msg');
            emit(VideoCallError('Agora Error: $msg (Code: $err)'));
          },
        ),
      );

      _isInitialized = true;
      emit(VideoCallInitialized());
    } catch (e) {
      emit(VideoCallError('Failed to initialize: ${e.toString()}'));
    }
  }

  Future<void> joinChannel(String channelName, int uid) async {
    if (!_isInitialized) {
      await initialize();
    }

    try {
      log('Joining channel: $channelName with UID: $uid');
      log('App ID: ${AppConstants.agoraAppId}');

      // Join main channel with camera and audio
      await engine.joinChannel(
        token: '',
        channelId: channelName,
        uid: uid,
        options: const ChannelMediaOptions(
          clientRoleType: ClientRoleType.clientRoleBroadcaster,
          channelProfile: ChannelProfileType.channelProfileCommunication,
        ),
      );

      // Store the main UID
      _mainUid = uid;

      log('Main engine joined channel successfully');
    } catch (e) {
      log('Join channel error: $e');
      emit(VideoCallError('Failed to join channel: ${e.toString()}'));
    }
  }

  Future<void> leaveChannel() async {
    try {
      // Leave main channel
      if (_isJoined) {
        await engine.leaveChannel();
        _isJoined = false;
        emit(VideoCallLeft());
        log('Left main channel');
      }
    } catch (e) {
      log('Error leaving channel: $e');
    }
  }

  Future<void> toggleMute() async {
    try {
      _isMuted = !_isMuted;
      await engine.muteLocalAudioStream(_isMuted);
      log('Audio muted: $_isMuted');
      emit(VideoCallMuteToggled(_isMuted));
    } catch (e) {
      log('Toggle mute error: $e');
      emit(VideoCallError('Failed to toggle mute: ${e.toString()}'));
    }
  }

  Future<void> toggleVideo() async {
    try {
      _isVideoEnabled = !_isVideoEnabled;
      await engine.muteLocalVideoStream(!_isVideoEnabled);
      log('Video enabled: $_isVideoEnabled');
      emit(VideoCallVideoToggled(_isVideoEnabled));
    } catch (e) {
      log('Toggle video error: $e');
      emit(VideoCallError('Failed to toggle video: ${e.toString()}'));
    }
  }

  Future<void> _requestPermissions() async {
    final permissions = [Permission.camera, Permission.microphone];
    final statuses = await permissions.request();
    for (final status in statuses.values) {
      if (status != PermissionStatus.granted) {
        throw PermissionFailure('Required permissions not granted');
      }
    }
  }

  // Getters for current state
  bool get isMuted => _isMuted;
  bool get isVideoEnabled => _isVideoEnabled;
  bool get isInitialized => _isInitialized;
  bool get isJoined => _isJoined;
  int? get mainUid => _mainUid;

  // Getters for remote user states
  bool isRemoteUserVideoEnabled(int uid) =>
      _remoteUserVideoEnabled[uid] ?? true;
  bool isRemoteUserAudioEnabled(int uid) =>
      _remoteUserAudioEnabled[uid] ?? true;

  @override
  Future<void> close() async {
    if (_isInitialized) {
      try {
        // Leave and release engine
        await engine.leaveChannel();
        await engine.release();
        log('Engine released successfully');
      } catch (e) {
        log('Error during cleanup: $e');
      }
    }
    return super.close();
  }
}
