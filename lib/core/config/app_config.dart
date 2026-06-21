import 'package:flutter_dotenv/flutter_dotenv.dart';

class AppConfig {
  final String apiBaseUrl;
  final String wsBaseUrl;
  final String liveKitUrl;

  const AppConfig({
    required this.apiBaseUrl,
    required this.wsBaseUrl,
    required this.liveKitUrl,
  });

  factory AppConfig.fromEnv() {
    return AppConfig(
      apiBaseUrl: dotenv.env['API_BASE_URL'] ?? 'http://10.148.96.238:8080/api',
      wsBaseUrl: dotenv.env['WS_BASE_URL'] ?? 'http://10.148.96.238:8080/api/ws',
      liveKitUrl: dotenv.env['LIVEKIT_URL'] ?? 'ws://10.148.96.238:7880',
    );
  }
}
