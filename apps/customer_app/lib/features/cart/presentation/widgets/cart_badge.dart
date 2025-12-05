import 'package:flutter/material.dart';

class CartBadge extends StatelessWidget {
  final Widget child;
  final int itemCount;
  final double right;
  final double top;
  final bool compact;

  const CartBadge({
    super.key,
    required this.child,
    required this.itemCount,
    this.right = -8,
    this.top = -8,
    this.compact = false,
  });

  @override
  Widget build(BuildContext context) {
    if (itemCount == 0) return child;

    return Stack(
      clipBehavior: Clip.none,
      children: [
        child,
        Positioned(
          right: right,
          top: top,
          child: Container(
            padding: const EdgeInsets.all(4),
            decoration: const BoxDecoration(
              color: Colors.red,
              shape: BoxShape.circle,
            ),
            constraints: BoxConstraints(
              minWidth: compact ? 16 : 20,
              minHeight: compact ? 16 : 20,
            ),
            child: Center(
              child: Text(
                _getBadgeText(),
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 10,
                  fontWeight: FontWeight.bold,
                  height: 1,
                ),
                textAlign: TextAlign.center,
              ),
            ),
          ),
        ),
      ],
    );
  }

  String _getBadgeText() {
    if (compact) {
      return itemCount > 9 ? '9+' : itemCount.toString();
    }
    return itemCount > 99 ? '99+' : itemCount.toString();
  }
}
