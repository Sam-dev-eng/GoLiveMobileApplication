import '../domain/entities/chat_message.dart';
import '../domain/repositories/chat_repository.dart';

class ConnectChatUseCase {
  final ChatRepository repository;
  ConnectChatUseCase(this.repository);

  Stream<ChatMessage> call(String streamId) => repository.connect(streamId);
}
