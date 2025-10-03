import '../../bloc/video_call/video_call_cubit.dart';

class VideoCallViewModel {
  final VideoCallCubit videoCallCubit;

  VideoCallViewModel({required this.videoCallCubit});

  Future<void> initialize() async {
    await videoCallCubit.initialize();
  }

  Future<void> joinChannel(String channelName, int uid) async {
    await videoCallCubit.joinChannel(channelName, uid);
  }

  Future<void> leaveChannel() async {
    await videoCallCubit.leaveChannel();
  }

  Future<void> toggleMute() async {
    await videoCallCubit.toggleMute();
  }

  Future<void> toggleVideo() async {
    await videoCallCubit.toggleVideo();
  }

  Stream<VideoCallState> get videoCallState => videoCallCubit.stream;

  VideoCallState get currentState => videoCallCubit.state;

  bool get isLoading => currentState is VideoCallLoading;
  bool get isInitialized => currentState is VideoCallInitialized;
  bool get isJoined => currentState is VideoCallJoined;
  bool get isLeft => currentState is VideoCallLeft;
  bool get hasError => currentState is VideoCallError;

  String? get errorMessage {
    final state = currentState;
    if (state is VideoCallError) {
      return state.message;
    }
    return null;
  }
}
