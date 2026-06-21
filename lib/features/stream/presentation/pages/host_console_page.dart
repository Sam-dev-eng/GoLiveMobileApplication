import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../chat/presentation/controllers/chat_controller.dart';
import '../../../chat/presentation/widgets/host_chat_widget.dart';
import '../../../livekit/presentation/controllers/livekit_controller.dart';
import '../controllers/stream_controller.dart';
import '../widgets/live_status_bar.dart';



class HostConsolePage extends StatefulWidget {
  const HostConsolePage({super.key});

  @override
  State<HostConsolePage> createState() => _HostConsolePageState();
}

class _HostConsolePageState extends State<HostConsolePage> {
  bool _started = false;
  bool _chatExpanded = true;

  Future<void> _start() async {
  final streamController = context.read<StreamController>();
  final liveController = context.read<LiveKitController>();
  final chatController = context.read<ChatController>();
  final stream = streamController.currentStream;
  final hostKey = stream?.hostKey;

  if (stream == null || hostKey == null) return;

  try {
    await streamController.startCurrentStream();
    await liveController.connectAsHost(
      streamId: stream.streamId,
      hostKey: hostKey,
    );

    chatController.connect(stream.streamId);

    if (mounted) {
      setState(() => _started = true);
    }

    await liveController.startScreenShare();
  } catch (e) {
    if (mounted) {
      setState(() => _started = false);

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Failed to start stream: $e'),
          backgroundColor: Colors.red,
        ),
      );
    }
  }
}

  Future<void> _stop() async {
  final streamController = context.read<StreamController>();
  final liveController = context.read<LiveKitController>();
  final chatController = context.read<ChatController>();

  try {
    await liveController.stopScreenShare();
    await liveController.disconnect();
    chatController.disconnect();
    await streamController.endCurrentStream();

    if (mounted) {
      Navigator.of(context).popUntil((route) => route.isFirst);
    }
  } catch (e) {
    if (!mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Failed to end stream: $e'),
        backgroundColor: Colors.red,
      ),
    );
  }
}

  @override
  Widget build(BuildContext context) {
    final stream = context.watch<StreamController>().currentStream;
    final live = context.watch<LiveKitController>();
    final isKeyboardOpen = MediaQuery.of(context).viewInsets.bottom > 0;

    if (stream == null) {
      return const Scaffold(body: Center(child: Text('No stream found')));
    }

    return Scaffold(
      appBar: AppBar(title: const Text('Host Console')),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            LiveStatusBar(
              isLive: _started,
              viewers: context.watch<ChatController>().viewerCount,
              title: stream.title,
            ),
            const SizedBox(height: 16),
            Text(
              live.error ?? 'When you start, Android/iOS will ask for screen capture permission.',
              style: TextStyle(color: live.error == null ? Colors.white70 : Colors.redAccent),
            ),
            const SizedBox(height: 20),

            if (_started) ...[
              if (_chatExpanded)
                Expanded(
                  child: Padding(
                    padding: const EdgeInsets.only(bottom: 16),
                    child: HostChatWidget(
                      expanded: _chatExpanded,
                      onToggleExpanded: (val) => setState(() => _chatExpanded = val),
                    ),
                  ),
                )
              else
                Padding(
                  padding: const EdgeInsets.only(bottom: 16),
                  child: HostChatWidget(
                    expanded: _chatExpanded,
                    onToggleExpanded: (val) => setState(() => _chatExpanded = val),
                  ),
                ),
            ],

            // ── Audio Controls ──────────────────────────────────────────
            if (!isKeyboardOpen) ...[
              _AudioControls(
                microphoneEnabled: live.microphoneEnabled,
                deviceSoundEnabled: live.deviceSoundEnabled,
                onToggleMicrophone: (val) => live.setMicrophoneEnabled(val),
                onToggleDeviceSound: (val) => live.setDeviceSoundEnabled(val),
              ),
              const SizedBox(height: 16),
            ],

            if (!isKeyboardOpen)
              Row(
                children: [
                  /// START BUTTON
                  Expanded(
                    child: FilledButton.icon(
                      onPressed: (!_started && !live.loading)
                          ? _start
                          : null,
                      icon: const Icon(Icons.screen_share),
                      label: const Text('Start Stream'),
                    ),
                  ),

                  const SizedBox(width: 12),

                  /// END BUTTON
                  Expanded(
                    child: FilledButton.icon(
                      style: FilledButton.styleFrom(
                        backgroundColor: Colors.red,
                      ),
                      onPressed: _started
                          ? _stop
                          : null,
                      icon: const Icon(Icons.stop),
                      label: const Text('End Stream'),
                    ),
                  ),
                ],
              ),
          ],
        ),
      ),
    );
  }
}

// ── Audio Controls Widget ────────────────────────────────────────────────────

class _AudioControls extends StatelessWidget {
  const _AudioControls({
    required this.microphoneEnabled,
    required this.deviceSoundEnabled,
    required this.onToggleMicrophone,
    required this.onToggleDeviceSound,
  });

  final bool microphoneEnabled;
  final bool deviceSoundEnabled;
  final ValueChanged<bool> onToggleMicrophone;
  final ValueChanged<bool> onToggleDeviceSound;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: const Color(0xFF18181B),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: const Color(0xFF27272A)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'AUDIO OPTIONS',
            style: Theme.of(context).textTheme.labelSmall?.copyWith(
              color: const Color(0xFF9333EA),
              fontWeight: FontWeight.bold,
              letterSpacing: 1.4,
            ),
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: _AudioToggleTile(
                  label: 'Mouthpiece',
                  subtitle: 'Microphone',
                  icon: microphoneEnabled ? Icons.mic_rounded : Icons.mic_off_rounded,
                  enabled: microphoneEnabled,
                  onToggle: onToggleMicrophone,
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: _AudioToggleTile(
                  label: 'Device Sound',
                  subtitle: 'System Audio',
                  icon: deviceSoundEnabled
                      ? Icons.volume_up_rounded
                      : Icons.volume_off_rounded,
                  enabled: deviceSoundEnabled,
                  onToggle: onToggleDeviceSound,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _AudioToggleTile extends StatelessWidget {
  const _AudioToggleTile({
    required this.label,
    required this.subtitle,
    required this.icon,
    required this.enabled,
    required this.onToggle,
  });

  final String label;
  final String subtitle;
  final IconData icon;
  final bool enabled;
  final ValueChanged<bool> onToggle;

  @override
  Widget build(BuildContext context) {
    const activeColor = Color(0xFF9333EA);
    const inactiveColor = Color(0xFF3F3F46);

    return AnimatedContainer(
      duration: const Duration(milliseconds: 250),
      decoration: BoxDecoration(
        color: enabled ? activeColor.withValues(alpha: 0.1) : Colors.transparent,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(
          color: enabled ? activeColor.withValues(alpha: 0.5) : inactiveColor,
        ),
      ),
      child: InkWell(
        onTap: () => onToggle(!enabled),
        borderRadius: BorderRadius.circular(10),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
          child: Row(
            children: [
              AnimatedContainer(
                duration: const Duration(milliseconds: 250),
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: enabled ? activeColor : inactiveColor,
                  shape: BoxShape.circle,
                ),
                child: Icon(icon, size: 18, color: Colors.white),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      label,
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 13,
                        color: enabled ? Colors.white : Colors.white54,
                      ),
                    ),
                    Text(
                      subtitle,
                      style: const TextStyle(
                        fontSize: 11,
                        color: Colors.white38,
                      ),
                    ),
                  ],
                ),
              ),
              Switch(
                value: enabled,
                onChanged: onToggle,
                activeThumbColor: activeColor,
                inactiveThumbColor: Colors.white38,
                inactiveTrackColor: inactiveColor,
                materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
