import 'package:flutter/material.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:provider/provider.dart';

import 'app.dart';
import 'core/config/app_config.dart';
import 'core/network/api_client.dart';
import 'core/network/websocket_client.dart';
import 'features/chat/application/connect_chat_usecase.dart';
import 'features/chat/application/connect_viewer_count_usecase.dart';
import 'features/chat/application/send_message_usecase.dart';
import 'features/chat/data/repositories/chat_repository_impl.dart';
import 'features/chat/presentation/controllers/chat_controller.dart';
import 'features/livekit/application/connect_room_usecase.dart';
import 'features/livekit/application/set_device_sound_enabled_usecase.dart';
import 'features/livekit/application/set_microphone_enabled_usecase.dart';
import 'features/livekit/application/start_screen_share_usecase.dart';
import 'features/livekit/application/stop_screen_share_usecase.dart';
import 'features/livekit/data/repositories/livekit_repository_impl.dart';
import 'features/livekit/presentation/controllers/livekit_controller.dart';
import 'features/stream/application/create_stream_usecase.dart';
import 'features/stream/application/end_stream_usecase.dart';
import 'features/stream/application/start_stream_usecase.dart';
import 'features/stream/data/repositories/stream_repository_impl.dart';
import 'features/stream/presentation/controllers/stream_controller.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  try {
    await dotenv.load(fileName: '.env');
  } catch (_) {
    await dotenv.load(fileName: '.env.example');
  }

  final config = AppConfig.fromEnv();
  final apiClient = ApiClient(config.apiBaseUrl);
  final wsClient = WebSocketClient(config.wsBaseUrl);

  final streamRepository = StreamRepositoryImpl(apiClient);
  final liveKitRepository = LiveKitRepositoryImpl(apiClient, config.liveKitUrl);
  final chatRepository = ChatRepositoryImpl(wsClient);

  runApp(
    MultiProvider(
      providers: [
        Provider.value(value: config),
        ChangeNotifierProvider(
          create: (_) => StreamController(
            createStreamUseCase: CreateStreamUseCase(streamRepository),
            startStreamUseCase: StartStreamUseCase(streamRepository),
            endStreamUseCase: EndStreamUseCase(streamRepository),
          ),
        ),
        ChangeNotifierProvider(
          create: (_) => LiveKitController(
            connectRoomUseCase: ConnectRoomUseCase(liveKitRepository),
            startScreenShareUseCase: StartScreenShareUseCase(liveKitRepository),
            stopScreenShareUseCase: StopScreenShareUseCase(liveKitRepository),
            setMicrophoneEnabledUseCase: SetMicrophoneEnabledUseCase(liveKitRepository),
            setDeviceSoundEnabledUseCase: SetDeviceSoundEnabledUseCase(liveKitRepository),
          ),
        ),
        ChangeNotifierProvider(
          create: (_) => ChatController(
            connectChatUseCase: ConnectChatUseCase(chatRepository),
            connectViewerCountUseCase: ConnectViewerCountUseCase(chatRepository),
            sendMessageUseCase: SendMessageUseCase(chatRepository),
          ),
        ),
      ],
      child: const GoLiveHostApp(),
    ),
  );
}
