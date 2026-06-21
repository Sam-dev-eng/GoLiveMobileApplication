import '../entities/chat_message.dart';

abstract class ChatRepository {
  Stream<ChatMessage> connect(String streamId);
  Stream<int> connectViewerCount(String streamId);
  void send(ChatMessage message);
  void disconnect();
}
