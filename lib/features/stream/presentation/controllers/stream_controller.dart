import 'package:flutter/foundation.dart';

import '../../application/create_stream_usecase.dart';
import '../../application/end_stream_usecase.dart';
import '../../application/start_stream_usecase.dart';
import '../../domain/entities/stream.dart';

class StreamController extends ChangeNotifier {
  final CreateStreamUseCase createStreamUseCase;
  final StartStreamUseCase startStreamUseCase;
  final EndStreamUseCase endStreamUseCase;

  StreamController({
    required this.createStreamUseCase,
    required this.startStreamUseCase,
    required this.endStreamUseCase,
  });

  StreamEntity? currentStream;
  bool loading = false;
  String? error;

  Future<StreamEntity?> createStream({
    required String title,
    String? category,
    String? streamType,
  }) async {
    loading = true;
    error = null;
    notifyListeners();

    try {
      currentStream = await createStreamUseCase(
        title: title,
        category: category,
        streamType: streamType,
      );
      return currentStream;
    } catch (e) {
      error = e.toString();
      return null;
    } finally {
      loading = false;
      notifyListeners();
    }
  }

  Future<void> startCurrentStream() async {
    final stream = currentStream;
    final hostKey = stream?.hostKey;
    if (stream == null || hostKey == null) return;
    currentStream = await startStreamUseCase(streamId: stream.streamId, hostKey: hostKey);
    notifyListeners();
  }

  Future<void> endCurrentStream() async {
    final stream = currentStream;
    final hostKey = stream?.hostKey;
    if (stream == null || hostKey == null) return;
    currentStream = await endStreamUseCase(streamId: stream.streamId, hostKey: hostKey);
    notifyListeners();
  }
}
