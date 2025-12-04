import 'package:flutter/material.dart';

/// Floating action search button with smooth animations and expandable search field
/// Features: Animated expansion, smooth transitions, search suggestions
class FloatingSearchButton extends StatefulWidget {
  final VoidCallback? onSearchPressed;
  final ValueChanged<String>? onSearchChanged;
  final Duration animationDuration;
  final Color? backgroundColor;
  final Color? iconColor;
  final List<String>? suggestions;

  const FloatingSearchButton({
    super.key,
    this.onSearchPressed,
    this.onSearchChanged,
    this.animationDuration = const Duration(milliseconds: 400),
    this.backgroundColor,
    this.iconColor,
    this.suggestions,
  });

  @override
  State<FloatingSearchButton> createState() => _FloatingSearchButtonState();
}

class _FloatingSearchButtonState extends State<FloatingSearchButton> with SingleTickerProviderStateMixin {
  late AnimationController _expandController;
  late Animation<double> _expandAnimation;
  late TextEditingController _searchController;
  bool _isExpanded = false;
  List<String> _filteredSuggestions = [];

  @override
  void initState() {
    super.initState();
    _expandController = AnimationController(
      duration: widget.animationDuration,
      vsync: this,
    );

    _expandAnimation = CurvedAnimation(
      parent: _expandController,
      curve: Curves.easeInOut,
    );

    _searchController = TextEditingController();
  }

  @override
  void dispose() {
    _expandController.dispose();
    _searchController.dispose();
    super.dispose();
  }

  void _toggleExpanded() {
    if (_isExpanded) {
      _expandController.reverse();
      _searchController.clear();
      _filteredSuggestions.clear();
    } else {
      _expandController.forward();
    }
    setState(() => _isExpanded = !_isExpanded);
  }

  void _onSearchChanged(String value) {
    widget.onSearchChanged?.call(value);
    if (widget.suggestions != null && value.isNotEmpty) {
      setState(() {
        _filteredSuggestions = widget.suggestions!
            .where((s) => s.toLowerCase().contains(value.toLowerCase()))
            .toList();
      });
    } else {
      setState(() => _filteredSuggestions.clear());
    }
  }

  void _selectSuggestion(String suggestion) {
    _searchController.text = suggestion;
    _onSearchChanged(suggestion);
    setState(() => _filteredSuggestions.clear());
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final backgroundColor = widget.backgroundColor ?? colorScheme.primary;
    final iconColor = widget.iconColor ?? colorScheme.onPrimary;

    return ScaleTransition(
      scale: Tween<double>(begin: 0.0, end: 1.0).animate(_expandAnimation),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          // Search suggestions dropdown
          if (_isExpanded && _filteredSuggestions.isNotEmpty)
            Container(
              margin: const EdgeInsets.only(bottom: 12),
              constraints: const BoxConstraints(maxHeight: 200),
              decoration: BoxDecoration(
                color: colorScheme.surface,
                borderRadius: BorderRadius.circular(12),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.1),
                    blurRadius: 8,
                    offset: const Offset(0, -2),
                  ),
                ],
              ),
              child: ListView.builder(
                shrinkWrap: true,
                itemCount: _filteredSuggestions.length,
                itemBuilder: (context, index) => InkWell(
                  onTap: () => _selectSuggestion(_filteredSuggestions[index]),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                    child: Row(
                      children: [
                        Icon(
                          Icons.history,
                          size: 18,
                          color: colorScheme.onSurfaceVariant,
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Text(
                            _filteredSuggestions[index],
                            style: theme.textTheme.bodySmall?.copyWith(
                              color: colorScheme.onSurface,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          // Main search FAB
          Container(
            decoration: BoxDecoration(
              boxShadow: [
                BoxShadow(
                  color: backgroundColor.withValues(alpha: 0.4),
                  blurRadius: 12,
                  spreadRadius: 2,
                ),
              ],
            ),
            child: ScaleTransition(
              scale: Tween<double>(begin: 1.0, end: 1.1).animate(
                CurvedAnimation(parent: _expandController, curve: Curves.easeInOut),
              ),
              child: FloatingActionButton.extended(
                onPressed: _isExpanded ? null : _toggleExpanded,
                backgroundColor: backgroundColor,
                foregroundColor: iconColor,
                elevation: 8,
                highlightElevation: 12,
                label: AnimatedOpacity(
                  opacity: _isExpanded ? 0.0 : 1.0,
                  duration: const Duration(milliseconds: 200),
                  child: Text(
                    'Search',
                    style: theme.textTheme.labelLarge?.copyWith(
                      fontWeight: FontWeight.w600,
                      color: iconColor,
                    ),
                  ),
                ),
                icon: Icon(
                  _isExpanded ? Icons.close : Icons.search,
                  size: 24,
                ),
              ),
            ),
          ),
          // Expanded search field
          if (_isExpanded)
            Container(
              margin: const EdgeInsets.only(top: 12),
              padding: const EdgeInsets.symmetric(horizontal: 16),
              decoration: BoxDecoration(
                color: colorScheme.surface,
                borderRadius: BorderRadius.circular(12),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.1),
                    blurRadius: 8,
                  ),
                ],
              ),
              child: TextField(
                controller: _searchController,
                onChanged: _onSearchChanged,
                onSubmitted: (value) {
                  widget.onSearchPressed?.call();
                  Future.delayed(const Duration(milliseconds: 300), () {
                    _toggleExpanded();
                  });
                },
                decoration: InputDecoration(
                  hintText: 'Search services...',
                  hintStyle: theme.textTheme.bodyMedium?.copyWith(
                    color: colorScheme.onSurfaceVariant,
                  ),
                  border: InputBorder.none,
                  suffixIcon: IconButton(
                    icon: Icon(Icons.clear, color: colorScheme.onSurfaceVariant),
                    onPressed: () => _searchController.clear(),
                  ),
                ),
                cursorColor: backgroundColor,
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: colorScheme.onSurface,
                ),
              ),
            ),
        ],
      ),
    );
  }
}
