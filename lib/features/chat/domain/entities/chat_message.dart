class ChatMessage {
  final String streamId;
  final String senderName;
  final String senderRole;
  final String content;
  final DateTime? sentAt;

  const ChatMessage({
    required this.streamId,
    required this.senderName,
    required this.senderRole,
    required this.content,
    this.sentAt,
  });
}
