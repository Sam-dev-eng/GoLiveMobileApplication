import 'dart:async';

import 'package:flutter/foundation.dart';

import '../../application/connect_chat_usecase.dart';
import '../../application/connect_viewer_count_usecase.dart';
import '../../application/send_message_usecase.dart';
import '../../domain/entities/chat_message.dart';

class ChatController extends ChangeNotifier {
  final ConnectChatUseCase connectChatUseCase;
  final ConnectViewerCountUseCase connectViewerCountUseCase;
  final SendMessageUseCase sendMessageUseCase;

  ChatController({
    required this.connectChatUseCase,
    required this.connectViewerCountUseCase,
    required this.sendMessageUseCase,
  });

  final List<ChatMessage> messages = [];
  int viewerCount = 0;
  StreamSubscription<ChatMessage>? _subscription;
  StreamSubscription<int>? _viewerSubscription;
  String? currentStreamId;

  void connect(String streamId) {
    currentStreamId = streamId;
    _subscription?.cancel();
    _subscription = connectChatUseCase(streamId).listen((message) {
      messages.add(message);
      notifyListeners();
    });

    _viewerSubscription?.cancel();
    _viewerSubscription = connectViewerCountUseCase(streamId).listen((count) {
      viewerCount = count;
      notifyListeners();
    });
  }

  void send(String content) {
    final streamId = currentStreamId;
    if (streamId == null || content.trim().isEmpty) return;

    sendMessageUseCase(
      ChatMessage(
        streamId: streamId,
        senderName: 'Host',
        senderRole: 'HOST',
        content: content.trim(),
      ),
    );
  }

  void disconnect() {
    _subscription?.cancel();
    _subscription = null;
    _viewerSubscription?.cancel();
    _viewerSubscription = null;
    viewerCount = 0;
    currentStreamId = null;
  }

  @override
  void dispose() {
    disconnect();
    super.dispose();
  }
}
