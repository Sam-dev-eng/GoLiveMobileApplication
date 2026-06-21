import '../../../../core/network/websocket_client.dart';
import '../../domain/entities/chat_message.dart';
import '../../domain/repositories/chat_repository.dart';
import '../models/chat_message_model.dart';

class ChatRepositoryImpl implements ChatRepository {
  final WebSocketClient client;

  ChatRepositoryImpl(this.client);

  @override
  Stream<ChatMessage> connect(String streamId) {
    return client
        .subscribe('/topic/streams/$streamId/chat')
        .where((json) => json['type'] == null || json['type'] == 'CHAT')
        .map(ChatMessageModel.fromJson);
  }

  @override
  Stream<int> connectViewerCount(String streamId) {
    return client
        .subscribe('/topic/streams/$streamId/chat')
        .where((json) => json['type'] == 'VIEWER_COUNT')
        .map((json) => json['viewer_count'] as int? ?? 0);
  }

  @override
  void send(ChatMessage message) {
    final model = ChatMessageModel(
      streamId: message.streamId,
      senderName: message.senderName,
      senderRole: message.senderRole,
      content: message.content,
    );
    client.send('/app/chat/send', model.toJson());
  }

  @override
  void disconnect() {
    client.disconnect();
  }
}
