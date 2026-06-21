import '../domain/repositories/livekit_repository.dart';

class SetDeviceSoundEnabledUseCase {
  final LiveKitRepository repository;
  SetDeviceSoundEnabledUseCase(this.repository);

  Future<void> call(bool enabled) => repository.setDeviceSoundEnabled(enabled);
}
