import '../domain/entities/stream.dart';
import '../domain/repositories/stream_repository.dart';

class StartStreamUseCase {
  final StreamRepository repository;
  StartStreamUseCase(this.repository);

  Future<StreamEntity> call({required String streamId, required String hostKey}) {
    return repository.startStream(streamId: streamId, hostKey: hostKey);
  }
}
