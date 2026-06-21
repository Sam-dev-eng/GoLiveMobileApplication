import '../domain/repositories/livekit_repository.dart';

class StopScreenShareUseCase {
  final LiveKitRepository repository;
  StopScreenShareUseCase(this.repository);

  Future<void> call() => repository.stopScreenShare();
}
