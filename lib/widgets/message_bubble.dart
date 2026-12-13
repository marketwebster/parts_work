import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:parts_work/data/models.dart';
import 'package:parts_work/theme.dart';

class MessageBubble extends StatelessWidget {
  const MessageBubble({
    super.key,
    required this.partName,
    required this.body,
    required this.createdAt,
    required this.direction,
    required this.colors,
    required this.showName,
  });

  final String partName;
  final String body;
  final DateTime createdAt;
  final TailDirection direction;
  final PartColors colors;
  final bool showName;

  @override
  Widget build(BuildContext context) {
    final time = DateFormat('h:mm a').format(createdAt);
    return Align(
      alignment: direction.alignsEnd
          ? Alignment.centerRight
          : Alignment.centerLeft,
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 340),
        child: Column(
          crossAxisAlignment: direction.alignsEnd
              ? CrossAxisAlignment.end
              : CrossAxisAlignment.start,
          children: [
            if (showName)
              Padding(
                padding: const EdgeInsets.fromLTRB(8, 2, 8, 4),
                child: Text(
                  partName,
                  style: Theme.of(context).textTheme.labelLarge?.copyWith(
                    color: colors.content,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            CustomPaint(
              painter: _BubblePainter(color: colors.bubble, direction: direction),
              child: Padding(
                padding: EdgeInsets.fromLTRB(
                  14,
                  direction.tailOnTop ? 20 : 10,
                  14,
                  direction.tailOnTop ? 10 : 20,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      body,
                      style: Theme.of(
                        context,
                      ).textTheme.bodyLarge?.copyWith(color: colors.content),
                    ),
                    const SizedBox(height: 4),
                    Align(
                      alignment: Alignment.centerRight,
                      child: Text(
                        time,
                        style: Theme.of(context).textTheme.labelSmall?.copyWith(
                          color: colors.content.withValues(alpha: 0.72),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class DayDivider extends StatelessWidget {
  const DayDivider({super.key, required this.label});

  final String label;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Center(
        child: DecoratedBox(
          decoration: BoxDecoration(
            color: Theme.of(context).colorScheme.surfaceContainerHighest,
            borderRadius: BorderRadius.circular(20),
          ),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
            child: Text(
              label,
              style: Theme.of(context).textTheme.labelMedium?.copyWith(
                color: Theme.of(context).colorScheme.onSurfaceVariant,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _BubblePainter extends CustomPainter {
  const _BubblePainter({required this.color, required this.direction});

  final Color color;
  final TailDirection direction;

  @override
  void paint(Canvas canvas, Size size) {
    const tail = 9.0;
    const radius = 18.0;
    final top = direction.tailOnTop ? tail : 0.0;
    final bottom = direction.tailOnTop ? size.height : size.height - tail;
    final body = RRect.fromLTRBR(
      0,
      top,
      size.width,
      bottom,
      const Radius.circular(radius),
    );
    final path = Path()..addRRect(body);
    path.addPath(_tail(size, top, bottom, radius), Offset.zero);
    canvas.drawPath(path, Paint()..color = color);
  }

  Path _tail(Size size, double top, double bottom, double radius) {
    final inset = radius;
    final path = Path();
    switch (direction) {
      case TailDirection.bottomRight:
        path
          ..moveTo(size.width - inset * 0.35, bottom)
          ..lineTo(size.width - 2, size.height)
          ..lineTo(size.width - inset * 1.35, bottom)
          ..close();
      case TailDirection.bottomLeft:
        path
          ..moveTo(inset * 0.35, bottom)
          ..lineTo(2, size.height)
          ..lineTo(inset * 1.35, bottom)
          ..close();
      case TailDirection.topRight:
        path
          ..moveTo(size.width - inset * 0.35, top)
          ..lineTo(size.width - 2, 0)
          ..lineTo(size.width - inset * 1.35, top)
          ..close();
      case TailDirection.topLeft:
        path
          ..moveTo(inset * 0.35, top)
          ..lineTo(2, 0)
          ..lineTo(inset * 1.35, top)
          ..close();
    }
    return path;
  }

  @override
  bool shouldRepaint(covariant _BubblePainter oldDelegate) {
    return oldDelegate.color != color || oldDelegate.direction != direction;
  }
}
