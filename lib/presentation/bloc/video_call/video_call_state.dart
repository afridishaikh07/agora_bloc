part of 'video_call_cubit.dart';

abstract class VideoCallState extends Equatable {
  const VideoCallState();

  @override
  List<Object> get props => [];
}

class VideoCallInitial extends VideoCallState {}

class VideoCallLoading extends VideoCallState {}

class VideoCallInitialized extends VideoCallState {}

class VideoCallJoined extends VideoCallState {}

class VideoCallLeft extends VideoCallState {}

class VideoCallUserJoined extends VideoCallState {
  final int remoteUid;

  const VideoCallUserJoined(this.remoteUid);

  @override
  List<Object> get props => [remoteUid];
}

class VideoCallUserLeft extends VideoCallState {
  final int remoteUid;

  const VideoCallUserLeft(this.remoteUid);

  @override
  List<Object> get props => [remoteUid];
}

class VideoCallMuteToggled extends VideoCallState {
  final bool isMuted;

  const VideoCallMuteToggled(this.isMuted);

  @override
  List<Object> get props => [isMuted];
}

class VideoCallVideoToggled extends VideoCallState {
  final bool isVideoEnabled;

  const VideoCallVideoToggled(this.isVideoEnabled);

  @override
  List<Object> get props => [isVideoEnabled];
}

class VideoCallScreenSharingStarted extends VideoCallState {}

class VideoCallScreenSharingStopped extends VideoCallState {}

class VideoCallRemoteVideoStateChanged extends VideoCallState {
  final int remoteUid;
  final bool isVideoEnabled;

  const VideoCallRemoteVideoStateChanged(this.remoteUid, this.isVideoEnabled);

  @override
  List<Object> get props => [remoteUid, isVideoEnabled];
}

class VideoCallRemoteAudioStateChanged extends VideoCallState {
  final int remoteUid;
  final bool isAudioEnabled;

  const VideoCallRemoteAudioStateChanged(this.remoteUid, this.isAudioEnabled);

  @override
  List<Object> get props => [remoteUid, isAudioEnabled];
}

class VideoCallRemoteScreenSharingChanged extends VideoCallState {
  final int remoteUid;
  final bool isScreenSharing;

  const VideoCallRemoteScreenSharingChanged(
    this.remoteUid,
    this.isScreenSharing,
  );

  @override
  List<Object> get props => [remoteUid, isScreenSharing];
}

class VideoCallError extends VideoCallState {
  final String message;

  const VideoCallError(this.message);

  @override
  List<Object> get props => [message];
}
