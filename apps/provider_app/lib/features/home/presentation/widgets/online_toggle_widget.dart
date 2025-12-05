import 'package:flutter/material.dart';
import '../../../../shared/theme/design_tokens.dart';

/// Online/Offline toggle widget - most prominent element in the dashboard
class OnlineToggleWidget extends StatefulWidget {
  final bool isOnline;
  final Function(bool) onToggle;

  const OnlineToggleWidget({
    super.key,
    required this.isOnline,
    required this.onToggle,
  });

  @override
  State<OnlineToggleWidget> createState() => _OnlineToggleWidgetState();
}

class _OnlineToggleWidgetState extends State<OnlineToggleWidget>
    with SingleTickerProviderStateMixin {
  late AnimationController _animationController;
  late Animation<double> _scaleAnimation;
  
  bool _isToggling = false;

  @override
  void initState() {
    super.initState();
    
    _animationController = AnimationController(
      duration: const Duration(milliseconds: 300),
      vsync: this,
    );
    
    _scaleAnimation = Tween<double>(
      begin: 1.0,
      end: 0.95,
    ).animate(CurvedAnimation(
      parent: _animationController,
      curve: Curves.easeInOut,
    ));
  }

  @override
  void dispose() {
    _animationController.dispose();
    super.dispose();
  }



  Future<void> _handleToggle() async {
    if (_isToggling) return;

    setState(() {
      _isToggling = true;
    });

    // Start animation
    await _animationController.forward();
    
    // Call the toggle function
    widget.onToggle(!widget.isOnline);
    
    // Reverse animation
    await _animationController.reverse();

    setState(() {
      _isToggling = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    final isOnline = widget.isOnline;
    
    return AnimatedBuilder(
      animation: _animationController,
      builder: (context, child) {
        return Transform.scale(
          scale: _scaleAnimation.value,
          child: InkWell(
            onTap: _isToggling ? null : _handleToggle,
            borderRadius: BorderRadius.circular(30),
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 300),
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              decoration: BoxDecoration(
                color: isOnline 
                    ? DesignTokens.success.withValues(alpha: 0.1)
                    : DesignTokens.textDisabled.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(30),
                border: Border.all(
                  color: isOnline 
                      ? DesignTokens.success.withValues(alpha: 0.3)
                      : DesignTokens.textDisabled.withValues(alpha: 0.3),
                  width: 2,
                ),
                boxShadow: [
                  if (isOnline)
                    BoxShadow(
                      color: DesignTokens.success.withValues(alpha: 0.2),
                      blurRadius: 8,
                      spreadRadius: 2,
                    ),
                ],
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  // Status indicator dot
                  Container(
                    width: 12,
                    height: 12,
                    decoration: BoxDecoration(
                      color: isOnline ? DesignTokens.success : DesignTokens.textDisabled,
                      shape: BoxShape.circle,
                      boxShadow: [
                        if (isOnline)
                          BoxShadow(
                            color: DesignTokens.success.withValues(alpha: 0.4),
                            blurRadius: 4,
                            spreadRadius: 1,
                          ),
                      ],
                    ),
                    child: isOnline
                        ? Container(
                            margin: const EdgeInsets.all(2),
                            decoration: const BoxDecoration(
                              color: Colors.white,
                              shape: BoxShape.circle,
                            ),
                          )
                        : null,
                  ),
                  
                  const SizedBox(width: 8),
                  
                  // Status text
                  Text(
                    isOnline ? 'ONLINE' : 'OFFLINE',
                    style: DesignTokens.labelLarge.copyWith(
                      color: isOnline ? DesignTokens.success : DesignTokens.textDisabled,
                      fontWeight: FontWeight.w700,
                      letterSpacing: 0.5,
                    ),
                  ),
                  
                  const SizedBox(width: 8),
                  
                  // Toggle icon
                  if (_isToggling)
                    SizedBox(
                      width: 16,
                      height: 16,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        valueColor: AlwaysStoppedAnimation<Color>(
                          isOnline ? DesignTokens.success : DesignTokens.textDisabled,
                        ),
                      ),
                    )
                  else
                    Icon(
                      isOnline ? Icons.toggle_on : Icons.toggle_off,
                      color: isOnline ? DesignTokens.success : DesignTokens.textDisabled,
                      size: 24,
                    ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}

/// Alternative compact version for smaller spaces
class CompactOnlineToggle extends StatelessWidget {
  final bool isOnline;
  final Function(bool) onToggle;

  const CompactOnlineToggle({
    super.key,
    required this.isOnline,
    required this.onToggle,
  });

  @override
  Widget build(BuildContext context) {
    return Switch.adaptive(
      value: isOnline,
      onChanged: onToggle,
      activeThumbColor: DesignTokens.success,
      activeTrackColor: DesignTokens.success.withValues(alpha: 0.3),
      inactiveThumbColor: DesignTokens.textDisabled,
      inactiveTrackColor: DesignTokens.textDisabled.withValues(alpha: 0.3),
    );
  }
}
