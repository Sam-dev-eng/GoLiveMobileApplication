import 'dart:io';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:dio/dio.dart';

import '../../../../core/config/app_config.dart';
import 'create_stream_page.dart';

class NetworkCheckPage extends StatefulWidget {
  const NetworkCheckPage({super.key});

  @override
  State<NetworkCheckPage> createState() => _NetworkCheckPageState();
}

class _NetworkCheckPageState extends State<NetworkCheckPage> {
  bool _checking = true;
  String? _errorMessage;
  String? _errorDetail;
  bool _isServerDown = false;

  @override
  void initState() {
    super.initState();
    _checkConnection();
  }

  Future<void> _checkConnection() async {
    setState(() {
      _checking = true;
      _errorMessage = null;
      _errorDetail = null;
      _isServerDown = false;
    });

    final config = Provider.of<AppConfig>(context, listen: false);

    try {
      // 1. Verify Internet Connection via DNS Lookup
      try {
        final dnsResult = await InternetAddress.lookup('google.com')
            .timeout(const Duration(seconds: 5));
        if (dnsResult.isEmpty || dnsResult[0].rawAddress.isEmpty) {
          throw const SocketException('DNS Lookup returned empty result');
        }
      } on Exception catch (e) {
        setState(() {
          _checking = false;
          _errorMessage = 'No Internet Connection';
          _errorDetail = 'Please check your WiFi or mobile data settings. Unable to reach external networks.\n\nError: $e';
        });
        return;
      }

      // 2. Verify GoLive Backend Server Connectivity
      try {
        final dio = Dio(BaseOptions(
          connectTimeout: const Duration(seconds: 6),
          receiveTimeout: const Duration(seconds: 6),
        ));
        // Simple ping request to see if backend is running
        await dio.get('${config.apiBaseUrl}/streams/trending');
      } on DioException catch (e) {
        // If the server returns a response (like 404 or 500), it IS reachable.
        // If it times out or connection is refused, it is unreachable.
        if (e.type == DioExceptionType.connectionTimeout ||
            e.type == DioExceptionType.sendTimeout ||
            e.type == DioExceptionType.receiveTimeout ||
            e.type == DioExceptionType.connectionError ||
            e.error is SocketException) {
          setState(() {
            _checking = false;
            _errorMessage = 'GoLive Server Unreachable';
            _errorDetail = 'Successfully connected to the internet, but the GoLive backend services are offline or refusing connections at:\n${config.apiBaseUrl}\n\nPlease ensure your backend service is running and accessible.';
            _isServerDown = true;
          });
          return;
        }
      }

      // Both checks passed, navigate to main create stream page
      if (mounted) {
        Navigator.of(context).pushReplacement(
          MaterialPageRoute(builder: (_) => const CreateStreamPage()),
        );
      }
    } catch (e) {
      setState(() {
        _checking = false;
        _errorMessage = 'Unexpected connection error';
        _errorDetail = e.toString();
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    
    return Scaffold(
      body: SafeArea(
        child: Center(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 28.0),
            child: AnimatedSwitcher(
              duration: const Duration(milliseconds: 300),
              child: _checking
                  ? Column(
                      key: const ValueKey('checking'),
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const SizedBox(
                          width: 60,
                          height: 60,
                          child: CircularProgressIndicator(
                            strokeWidth: 3,
                            valueColor: AlwaysStoppedAnimation<Color>(Color(0xFF9333EA)),
                          ),
                        ),
                        const SizedBox(height: 28),
                        Text(
                          'Establishing connection...',
                          style: theme.textTheme.titleMedium?.copyWith(
                            fontWeight: FontWeight.bold,
                            color: Colors.white70,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          'Checking network interfaces & server status',
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: Colors.white38,
                          ),
                        ),
                      ],
                    )
                  : Column(
                      key: const ValueKey('error'),
                      mainAxisAlignment: MainAxisAlignment.center,
                      crossAxisAlignment: CrossAxisAlignment.center,
                      children: [
                        Container(
                          padding: const EdgeInsets.all(16),
                          decoration: BoxDecoration(
                            color: _isServerDown 
                                ? Colors.orangeAccent.withValues(alpha: 0.1)
                                : Colors.redAccent.withValues(alpha: 0.1),
                            shape: BoxShape.circle,
                            border: Border.all(
                              color: _isServerDown 
                                  ? Colors.orangeAccent.withValues(alpha: 0.3)
                                  : Colors.redAccent.withValues(alpha: 0.3),
                              width: 1,
                            ),
                          ),
                          child: Icon(
                            _isServerDown ? Icons.dns_outlined : Icons.wifi_off_outlined,
                            size: 48,
                            color: _isServerDown ? Colors.orangeAccent : Colors.redAccent,
                          ),
                        ),
                        const SizedBox(height: 24),
                        Text(
                          _errorMessage ?? 'Network Connection Error',
                          textAlign: TextAlign.center,
                          style: theme.textTheme.headlineSmall?.copyWith(
                            fontWeight: FontWeight.w900,
                            color: Colors.white,
                          ),
                        ),
                        const SizedBox(height: 12),
                        Container(
                          padding: const EdgeInsets.all(16),
                          decoration: BoxDecoration(
                            color: const Color(0xFF18181B),
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(
                              color: const Color(0xFF27272A),
                              width: 1,
                            ),
                          ),
                          child: Text(
                            _errorDetail ?? 'An unknown connection error has occurred.',
                            textAlign: TextAlign.center,
                            style: theme.textTheme.bodyMedium?.copyWith(
                              color: Colors.white70,
                              height: 1.4,
                            ),
                          ),
                        ),
                        const SizedBox(height: 32),
                        SizedBox(
                          width: double.infinity,
                          child: FilledButton.icon(
                            style: FilledButton.styleFrom(
                              backgroundColor: const Color(0xFF9333EA),
                              padding: const EdgeInsets.symmetric(vertical: 14),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(10),
                              ),
                            ),
                            onPressed: _checkConnection,
                            icon: const Icon(Icons.refresh_rounded),
                            label: const Text(
                              'Try Again',
                              style: TextStyle(fontWeight: FontWeight.bold),
                            ),
                          ),
                        ),
                      ],
                    ),
            ),
          ),
        ),
      ),
    );
  }
}
