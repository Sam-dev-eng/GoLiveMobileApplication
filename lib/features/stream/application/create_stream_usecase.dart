import '../domain/entities/stream.dart';
import '../domain/repositories/stream_repository.dart';

class CreateStreamUseCase {
  final StreamRepository repository;
  CreateStreamUseCase(this.repository);

  Future<StreamEntity> call({
    required String title,
    String? category,
    String? streamType,
  }) {
    return repository.createStream(
      title: title,
      category: category,
      streamType: streamType,
    );
  }
}
