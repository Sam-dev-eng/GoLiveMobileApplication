import '../entities/stream.dart';

abstract class StreamRepository {
  Future<StreamEntity> createStream({
    required String title,
    String? category,
    String? streamType,
  });
  Future<StreamEntity> getStream(String streamId);
  Future<StreamEntity> startStream({required String streamId, required String hostKey});
  Future<StreamEntity> endStream({required String streamId, required String hostKey});
}
