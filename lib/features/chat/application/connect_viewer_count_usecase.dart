import '../domain/repositories/chat_repository.dart';

class ConnectViewerCountUseCase {
  final ChatRepository repository;
  ConnectViewerCountUseCase(this.repository);

  Stream<int> call(String streamId) => repository.connectViewerCount(streamId);
}
