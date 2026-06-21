import 'dart:async';
import 'dart:convert';

import 'package:stomp_dart_client/stomp_dart_client.dart';

class WebSocketClient {
  final String url;
  StompClient? _client;

  WebSocketClient(this.url);

  bool get connected => _client?.connected ?? false;

  void connect({required void Function() onConnected}) {
    _client = StompClient(
      config: StompConfig.sockJS(
        url: url,
        onConnect: (_) => onConnected(),
        onWebSocketError: (dynamic error) {},
        onStompError: (frame) {},
        reconnectDelay: const Duration(seconds: 5),
      ),
    );
    _client!.activate();
  }

  Stream<Map<String, dynamic>> subscribe(String destination) {
    final controller = StreamController<Map<String, dynamic>>.broadcast();

    void doSubscribe() {
      _client?.subscribe(
        destination: destination,
        callback: (frame) {
          final body = frame.body;
          if (body == null) return;
          controller.add(jsonDecode(body) as Map<String, dynamic>);
        },
      );
    }

    if (connected) {
      doSubscribe();
    } else {
      connect(onConnected: doSubscribe);
    }

    return controller.stream;
  }

  void send(String destination, Map<String, dynamic> body) {
    _client?.send(destination: destination, body: jsonEncode(body));
  }

  void disconnect() {
    _client?.deactivate();
    _client = null;
  }
}
