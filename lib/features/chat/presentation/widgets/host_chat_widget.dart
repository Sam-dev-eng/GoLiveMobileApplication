import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../controllers/chat_controller.dart';

class HostChatWidget extends StatefulWidget {
  final bool expanded;
  final ValueChanged<bool> onToggleExpanded;

  const HostChatWidget({
    super.key,
    required this.expanded,
    required this.onToggleExpanded,
  });

  @override
  State<HostChatWidget> createState() => _HostChatWidgetState();
}

class _HostChatWidgetState extends State<HostChatWidget> {
  final _controller = TextEditingController();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _send() {
    context.read<ChatController>().send(_controller.text);
    _controller.clear();
  }

  @override
  Widget build(BuildContext context) {
    final chat = context.watch<ChatController>();

    return Container(
      decoration: BoxDecoration(
        color: const Color(0xFF18181B),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: const Color(0xFF27272A)),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          ListTile(
            dense: true,
            title: const Text(
              'HOST CHAT',
              style: TextStyle(
                fontWeight: FontWeight.bold,
                fontSize: 12,
                color: Color(0xFF9333EA),
                letterSpacing: 1.2,
              ),
            ),
            trailing: IconButton(
              onPressed: () => widget.onToggleExpanded(!widget.expanded),
              icon: Icon(widget.expanded ? Icons.keyboard_arrow_down : Icons.chat),
            ),
          ),
          if (widget.expanded) ...[
            Expanded(
              child: ListView.builder(
                padding: const EdgeInsets.symmetric(horizontal: 12),
                itemCount: chat.messages.length,
                itemBuilder: (_, index) {
                  final msg = chat.messages[index];
                  return Padding(
                    padding: const EdgeInsets.only(bottom: 8),
                    child: RichText(
                      text: TextSpan(
                        children: [
                          TextSpan(
                            text: '${msg.senderName}: ',
                            style: const TextStyle(
                              color: Color(0xFFC084FC),
                              fontWeight: FontWeight.bold,
                              fontSize: 13,
                            ),
                          ),
                          TextSpan(
                            text: msg.content,
                            style: const TextStyle(
                              color: Colors.white70,
                              fontSize: 13,
                            ),
                          ),
                        ],
                      ),
                    ),
                  );
                },
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(12),
              child: Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: _controller,
                      decoration: const InputDecoration(
                        hintText: 'Send a message...',
                        isDense: true,
                      ),
                      onSubmitted: (_) => _send(),
                    ),
                  ),
                  const SizedBox(width: 8),
                  IconButton(
                    onPressed: _send,
                    icon: const Icon(Icons.send_rounded, color: Color(0xFF9333EA)),
                  ),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }
}
