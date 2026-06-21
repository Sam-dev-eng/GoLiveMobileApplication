import 'package:flutter/foundation.dart';
import 'package:flutter_background/flutter_background.dart';
import 'package:flutter_webrtc/flutter_webrtc.dart';
import 'package:livekit_client/livekit_client.dart';
import 'package:permission_handler/permission_handler.dart';

import '../../../../core/network/api_client.dart';
import '../../domain/repositories/livekit_repository.dart';

class LiveKitRepositoryImpl implements LiveKitRepository {
  final ApiClient apiClient;
  final String fallbackLiveKitUrl;
  Room? _room;

  LiveKitRepositoryImpl(this.apiClient, this.fallbackLiveKitUrl);

  @override
  Future<void> connectAsHost({
    required String streamId,
    required String hostKey,
  }) async {
    final response = await apiClient.post<Map<String, dynamic>>(
      '/livekit/token',
      data: {
        'stream_id': streamId,
        'role': 'HOST',
        'host_key': hostKey,
      },
    );

    final data = response.data!;
    final token = data['token']?.toString();
    final url = data['livekit_url']?.toString() ?? fallbackLiveKitUrl;

    if (token == null || token.isEmpty) {
      throw Exception('LiveKit token missing from backend response');
    }

    final room = Room();
    await room.connect(url, token);
    _room = room;
  }

  @override
  Future<void> startScreenShare({bool captureScreenAudio = true}) async {
    final room = _room;

    if (room == null) {
      throw Exception('Not connected to LiveKit room');
    }

    if (defaultTargetPlatform == TargetPlatform.android) {
      final hasCapturePermission = await Helper.requestCapturePermission();

      if (!hasCapturePermission) {
        throw Exception('Screen capture permission denied');
      }

      const androidConfig = FlutterBackgroundAndroidConfig(
        notificationTitle: 'GoLive is sharing your screen',
        notificationText: 'Your game screen is being streamed live',
        notificationImportance: AndroidNotificationImportance.normal,
        notificationIcon: AndroidResource(
          name: 'ic_launcher',
          defType: 'mipmap',
        ),
      );

      final initialized = await FlutterBackground.initialize(
        androidConfig: androidConfig,
      );

      if (!initialized) {
        throw Exception('Failed to initialize Android background service');
      }

      await FlutterBackground.enableBackgroundExecution();
    }
    try {      
      await room.localParticipant?.setScreenShareEnabled(true, captureScreenAudio: captureScreenAudio);
      print('Screen sharing started successfully with captureScreenAudio: $captureScreenAudio');
    } catch(e) {
      throw Exception('Failed to start screen sharing: $e');
    }
  }

  @override
  Future<void> stopScreenShare() async {
    final room = _room;

    await room?.localParticipant?.setScreenShareEnabled(false);

    if (defaultTargetPlatform == TargetPlatform.android &&
        FlutterBackground.isBackgroundExecutionEnabled) {
      await FlutterBackground.disableBackgroundExecution();
    }
  }

  @override
  Future<void> setMicrophoneEnabled(bool enabled) async {
    final room = _room;
    if (room == null) return;
    try {
      if (enabled && (defaultTargetPlatform == TargetPlatform.android || defaultTargetPlatform == TargetPlatform.iOS)) {
        final status = await Permission.microphone.request();
        if (!status.isGranted) {
          print('Microphone permission denied');
          return;
        }
      }
      await room.localParticipant?.setMicrophoneEnabled(enabled);
      print('Microphone enabled state set to: $enabled');
    } catch (e) {
      print('Error setting microphone enabled: $e');
    }
  }

  @override
  Future<void> setDeviceSoundEnabled(bool enabled) async {
    final room = _room;
    if (room == null) return;
    try {
      final publications = room.localParticipant?.trackPublications.values ?? [];
      for (var publication in publications) {
        if (publication.track?.source == TrackSource.screenShareAudio) {
          if (enabled) {
            await publication.unmute();
            print('Unmuted screen share audio track publication');
          } else {
            await publication.mute();
            print('Muted screen share audio track publication');
          }
        }
      }
    } catch (e) {
      print('Error setting device sound enabled: $e');
    }
  }

  @override
  Future<void> disconnect() async {
    await stopScreenShare();
    await _room?.disconnect();
    _room = null;
  }
}