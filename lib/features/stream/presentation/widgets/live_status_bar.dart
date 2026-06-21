import 'package:flutter/material.dart';

class LiveStatusBar extends StatelessWidget {
  final bool isLive;
  final int viewers;
  final String title;

  const LiveStatusBar({
    super.key,
    required this.isLive,
    required this.viewers,
    required this.title,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      decoration: BoxDecoration(
        color: const Color(0xFF111118),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0x18FFFFFF)),
      ),
      child: Row(
        children: [
          // Live / Ready badge
          AnimatedContainer(
            duration: const Duration(milliseconds: 400),
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
            decoration: BoxDecoration(
              color: isLive
                  ? const Color(0xFFEF4444).withValues(alpha: 0.15)
                  : const Color(0xFF27272A),
              borderRadius: BorderRadius.circular(20),
              border: Border.all(
                color: isLive
                    ? const Color(0xFFEF4444).withValues(alpha: 0.4)
                    : const Color(0xFF3F3F46),
              ),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                _LiveDot(isLive: isLive),
                const SizedBox(width: 6),
                Text(
                  isLive ? 'LIVE' : 'READY',
                  style: TextStyle(
                    fontSize: 10,
                    fontWeight: FontWeight.w800,
                    letterSpacing: 1.2,
                    color: isLive
                        ? const Color(0xFFEF4444)
                        : const Color(0xFF71717A),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 12),

          // Title
          Expanded(
            child: Text(
              title,
              style: const TextStyle(
                fontWeight: FontWeight.w700,
                fontSize: 14,
                color: Color(0xFFF4F4F5),
              ),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ),

          // Viewers
          if (isLive) ...[
            const SizedBox(width: 8),
            Row(
              children: [
                const Icon(Icons.visibility_outlined,
                    size: 14, color: Color(0xFF71717A)),
                const SizedBox(width: 4),
                Text(
                  '$viewers',
                  style: const TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    color: Color(0xFFA1A1AA),
                  ),
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }
}

class _LiveDot extends StatefulWidget {
  final bool isLive;
  const _LiveDot({required this.isLive});

  @override
  State<_LiveDot> createState() => _LiveDotState();
}

class _LiveDotState extends State<_LiveDot>
    with SingleTickerProviderStateMixin {
  late AnimationController _ctrl;
  late Animation<double> _anim;

  @override
  void initState() {
    super.initState();
    _ctrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 900),
    )..repeat(reverse: true);
    _anim = Tween<double>(begin: 0.35, end: 1.0).animate(
      CurvedAnimation(parent: _ctrl, curve: Curves.easeInOut),
    );
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (!widget.isLive) {
      return const SizedBox(
        width: 7,
        height: 7,
        child: DecoratedBox(
          decoration: BoxDecoration(
            color: Color(0xFF52525B),
            shape: BoxShape.circle,
          ),
        ),
      );
    }
    return FadeTransition(
      opacity: _anim,
      child: Container(
        width: 7,
        height: 7,
        decoration: BoxDecoration(
          color: const Color(0xFFEF4444),
          shape: BoxShape.circle,
          boxShadow: [
            BoxShadow(
              color: const Color(0xFFEF4444).withValues(alpha: 0.6),
              blurRadius: 6,
              spreadRadius: 1,
            ),
          ],
        ),
      ),
    );
  }
}
