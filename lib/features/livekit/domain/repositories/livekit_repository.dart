abstract class LiveKitRepository {
  Future<void> connectAsHost({required String streamId, required String hostKey});
  Future<void> startScreenShare({bool captureScreenAudio = true});
  Future<void> stopScreenShare();
  Future<void> setMicrophoneEnabled(bool enabled);
  Future<void> setDeviceSoundEnabled(bool enabled);
  Future<void> disconnect();
}
