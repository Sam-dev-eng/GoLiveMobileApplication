import '../domain/repositories/livekit_repository.dart';

class StartScreenShareUseCase {
  final LiveKitRepository repository;
  StartScreenShareUseCase(this.repository);

  Future<void> call({bool captureScreenAudio = true}) =>
      repository.startScreenShare(captureScreenAudio: captureScreenAudio);
}
