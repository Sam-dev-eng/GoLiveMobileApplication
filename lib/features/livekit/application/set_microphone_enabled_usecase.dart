import '../domain/repositories/livekit_repository.dart';

class SetMicrophoneEnabledUseCase {
  final LiveKitRepository repository;
  SetMicrophoneEnabledUseCase(this.repository);

  Future<void> call(bool enabled) => repository.setMicrophoneEnabled(enabled);
}
