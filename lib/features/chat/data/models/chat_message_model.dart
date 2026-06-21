import '../../domain/entities/chat_message.dart';

class ChatMessageModel extends ChatMessage {
  const ChatMessageModel({
    required super.streamId,
    required super.senderName,
    required super.senderRole,
    required super.content,
    super.sentAt,
  });

  factory ChatMessageModel.fromJson(Map<String, dynamic> json) {
    return ChatMessageModel(
      streamId: json['stream_id']?.toString() ?? '',
      senderName: json['sender_name']?.toString() ?? 'Anonymous',
      senderRole: json['sender_role']?.toString() ?? 'VIEWER',
      content: json['content']?.toString() ?? '',
      sentAt: DateTime.tryParse(json['sent_at']?.toString() ?? ''),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'stream_id': streamId,
      'sender_name': senderName,
      'sender_role': senderRole,
      'content': content,
    };
  }
}
