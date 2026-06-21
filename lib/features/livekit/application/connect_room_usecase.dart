import '../domain/repositories/livekit_repository.dart';

class ConnectRoomUseCase {
  final LiveKitRepository repository;
  ConnectRoomUseCase(this.repository);

  Future<void> call({required String streamId, required String hostKey}) {
    return repository.connectAsHost(streamId: streamId, hostKey: hostKey);
  }
}
