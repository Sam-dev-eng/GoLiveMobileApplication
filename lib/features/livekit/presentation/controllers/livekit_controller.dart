import 'package:flutter/foundation.dart';

import '../../application/connect_room_usecase.dart';
import '../../application/set_device_sound_enabled_usecase.dart';
import '../../application/set_microphone_enabled_usecase.dart';
import '../../application/start_screen_share_usecase.dart';
import '../../application/stop_screen_share_usecase.dart';

class LiveKitController extends ChangeNotifier {
  final ConnectRoomUseCase connectRoomUseCase;
  final StartScreenShareUseCase startScreenShareUseCase;
  final StopScreenShareUseCase stopScreenShareUseCase;
  final SetMicrophoneEnabledUseCase setMicrophoneEnabledUseCase;
  final SetDeviceSoundEnabledUseCase setDeviceSoundEnabledUseCase;

  LiveKitController({
    required this.connectRoomUseCase,
    required this.startScreenShareUseCase,
    required this.stopScreenShareUseCase,
    required this.setMicrophoneEnabledUseCase,
    required this.setDeviceSoundEnabledUseCase,
  });

  bool loading = false;
  bool connected = false;
  bool screenSharing = false;

  /// Audio state flags — both enabled by default.
  bool microphoneEnabled = true;
  bool deviceSoundEnabled = true;

  String? error;

  Future<void> connectAsHost({required String streamId, required String hostKey}) async {
    loading = true;
    error = null;
    notifyListeners();
    try {
      await connectRoomUseCase(streamId: streamId, hostKey: hostKey);
      connected = true;
      // Apply initial microphone state right after connecting.
      await setMicrophoneEnabledUseCase(microphoneEnabled);
    } catch (e) {
      error = e.toString();
      rethrow;
    } finally {
      loading = false;
      notifyListeners();
    }
  }

  Future<void> startScreenShare() async {
    try {
      // Respect the current device sound preference when initiating screen share.
      await startScreenShareUseCase(captureScreenAudio: deviceSoundEnabled);
      screenSharing = true;
      notifyListeners();
    } catch (e) {
      error = e.toString();
      notifyListeners();
      rethrow;
    }
  }

  Future<void> stopScreenShare() async {
    await stopScreenShareUseCase();
    screenSharing = false;
    notifyListeners();
  }

  /// Toggle the device microphone (mouthpiece) on or off in real-time.
  Future<void> setMicrophoneEnabled(bool enabled) async {
    microphoneEnabled = enabled;
    notifyListeners();
    await setMicrophoneEnabledUseCase(enabled);
  }

  /// Toggle device system/screen audio on or off in real-time.
  Future<void> setDeviceSoundEnabled(bool enabled) async {
    deviceSoundEnabled = enabled;
    notifyListeners();
    await setDeviceSoundEnabledUseCase(enabled);
  }

  Future<void> disconnect() async {
    // Kept intentionally thin; repository disconnect called through stop flow.
  }
}

