
import 'package:flutter/material.dart';
import '../../../../shared/theme/design_tokens.dart';

class StatusSlideButton extends StatefulWidget {
  final bool isOnline;
  final ValueChanged<bool> onStatusChanged;
  final bool isLoading;

  const StatusSlideButton({
    super.key,
    required this.isOnline,
    required this.onStatusChanged,
    this.isLoading = false,
  });

  @override
  State<StatusSlideButton> createState() => _StatusSlideButtonState();
}

class _StatusSlideButtonState extends State<StatusSlideButton> with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _animation;
  double _dragValue = 0.0;
  final double _maxWidth = 280.0;
  final double _handleSize = 56.0;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
        vsync: this, duration: const Duration(milliseconds: 300));
    _animation = CurvedAnimation(parent: _controller, curve: Curves.easeOut);
    if (widget.isOnline) {
      _dragValue = 1.0;
      _controller.value = 1.0;
    }
  }

  @override
  void didUpdateWidget(StatusSlideButton oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.isOnline != oldWidget.isOnline) {
      if (widget.isOnline) {
        _controller.forward();
      } else {
        _controller.reverse();
      }
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _onDragUpdate(DragUpdateDetails details) {
    if (widget.isLoading) return; // Prevent dragging while loading

    // Calculate drag percentage
    final double delta = details.primaryDelta! / (_maxWidth - _handleSize);
    setState(() {
      _dragValue = (_dragValue + delta).clamp(0.0, 1.0);
    });
  }

  void _onDragEnd(DragEndDetails details) {
    if (widget.isLoading) return;

    if (_dragValue > 0.5) {
      // Snap to Online
      _controller.forward();
      if (!widget.isOnline) widget.onStatusChanged(true);
    } else {
      // Snap to Offline
      _controller.reverse();
      if (widget.isOnline) widget.onStatusChanged(false);
    }
    
    // Reset drag value for next interaction based on final state or animation
    setState(() {
      _dragValue = widget.isOnline ? 1.0 : 0.0; 
    });
  }

  @override
  Widget build(BuildContext context) {
    // Current visual fill based on either animation or drag
    // If dragging (touch active), use _dragValue.
    // Ideally we should differentiate active dragging state.
    // For simplicity, we'll sync _dragValue with controller when not dragging?
    // Let's rely on AnimatedBuilder for the slide transition.
    
    return AnimatedBuilder(
      animation: _controller,
      builder: (context, child) {
         // Determine if we are currently "Online" visually
        final double value = _controller.isAnimating ? _controller.value : _dragValue;
        final bool isOnlineVisual = value > 0.5;

        return Container(
          width: _maxWidth,
          height: 64,
          decoration: BoxDecoration(
            color: isOnlineVisual 
                 ? DesignTokens.success.withOpacity(0.1) 
                 : Colors.grey.shade200,
            borderRadius: BorderRadius.circular(32),
             border: Border.all(
              color: isOnlineVisual ? DesignTokens.success : Colors.grey.shade400,
              width: 1,
            ),
          ),
          child: Stack(
            alignment: Alignment.centerLeft,
            children: [
               // Background Text
               Center(
                child: Text(
                  isOnlineVisual ? "YOU ARE ONLINE" : "SLIDE TO GO ONLINE",
                  style: TextStyle(
                    color: isOnlineVisual ? DesignTokens.success : Colors.grey.shade600,
                    fontWeight: FontWeight.bold,
                    letterSpacing: 1.2,
                  ),
                ),
               ),

               // Loading Indicator Overlay
               if (widget.isLoading)
                  const Center(
                    child: SizedBox(
                      width: 20, 
                      height: 20, 
                      child: CircularProgressIndicator(strokeWidth: 2)
                    )
                  ),

               // Sliding Handle
               Positioned(
                 left: value * (_maxWidth - _handleSize - 8), // Padding
                 child: GestureDetector(
                   onHorizontalDragUpdate: _onDragUpdate,
                   onHorizontalDragEnd: _onDragEnd,
                   child: Container(
                     width: _handleSize,
                     height: _handleSize,
                     margin: const EdgeInsets.all(4),
                     decoration: BoxDecoration(
                       color: isOnlineVisual ? DesignTokens.success : Colors.white,
                       shape: BoxShape.circle,
                       boxShadow: [
                         BoxShadow(
                           color: Colors.black.withOpacity(0.2),
                           blurRadius: 4,
                           offset: const Offset(0, 2)
                         )
                       ]
                     ),
                     child: Icon(
                       isOnlineVisual ? Icons.power_settings_new : Icons.chevron_right,
                       color: isOnlineVisual ? Colors.white : Colors.grey.shade700,
                     ),
                   ),
                 ),
               ),
            ],
          ),
        );
      },
    );
  }
}
