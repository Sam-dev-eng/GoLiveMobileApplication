import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';

import '../controllers/stream_controller.dart';
import 'host_console_page.dart';

class StreamLobbyPage extends StatelessWidget {
  const StreamLobbyPage({super.key});

  @override
  Widget build(BuildContext context) {
    final stream = context.watch<StreamController>().currentStream;

    if (stream == null) {
      return const Scaffold(body: Center(child: Text('No stream created')));
    }

    return Scaffold(
      appBar: AppBar(title: const Text('Stream Ready')),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(stream.title, style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold)),
            const SizedBox(height: 20),
            const Text('Share this watch link:'),
            const SizedBox(height: 8),
            SelectableText(stream.watchUrl),
            const SizedBox(height: 12),
            OutlinedButton.icon(
              onPressed: () async {
                await Clipboard.setData(ClipboardData(text: stream.watchUrl));
                if (context.mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('Watch link copied')),
                  );
                }
              },
              icon: const Icon(Icons.copy),
              label: const Text('Copy Link'),
            ),
            const Spacer(),
            FilledButton.icon(
              onPressed: () {
                Navigator.of(context).push(
                  MaterialPageRoute(builder: (_) => const HostConsolePage()),
                );
              },
              icon: const Icon(Icons.screen_share),
              label: const Text('Start Screen Share'),
            ),
          ],
        ),
      ),
    );
  }
}
