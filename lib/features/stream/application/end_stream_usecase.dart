import '../domain/entities/stream.dart';
import '../domain/repositories/stream_repository.dart';

class EndStreamUseCase {
  final StreamRepository repository;
  EndStreamUseCase(this.repository);

  Future<StreamEntity> call({required String streamId, required String hostKey}) {
    return repository.endStream(streamId: streamId, hostKey: hostKey);
  }
}
