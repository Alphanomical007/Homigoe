import 'package:flutter/material.dart';

import '../theme/design_tokens.dart';

/// A custom text field widget that follows the Homigoe design system
/// 
/// Features:
/// - Consistent styling with theme colors
/// - Optional leading icon
/// - Form validation support
/// - Error state handling
/// - Focus state styling
class CustomTextField extends StatefulWidget {
  /// Controller for the text field
  final TextEditingController controller;
  
  /// Hint text to display when the field is empty
  final String hintText;
  
  /// Optional label text above the field
  final String? labelText;
  
  /// Optional leading icon
  final IconData? leadingIcon;
  
  /// Optional trailing icon
  final IconData? trailingIcon;
  
  /// Callback for trailing icon tap
  final VoidCallback? onTrailingIconTap;
  
  /// Whether the text field is for password input
  final bool isPassword;
  
  /// Whether the text field is enabled
  final bool enabled;
  
  /// Maximum number of lines
  final int? maxLines;
  
  /// Minimum number of lines
  final int? minLines;
  
  /// Text input type
  final TextInputType? keyboardType;
  
  /// Text input action
  final TextInputAction? textInputAction;
  
  /// Validation function
  final String? Function(String?)? validator;
  
  /// Callback when the field value changes
  final void Function(String)? onChanged;
  
  /// Callback when the field is submitted
  final void Function(String)? onSubmitted;
  
  /// Auto focus the field
  final bool autofocus;

  const CustomTextField({
    super.key,
    required this.controller,
    required this.hintText,
    this.labelText,
    this.leadingIcon,
    this.trailingIcon,
    this.onTrailingIconTap,
    this.isPassword = false,
    this.enabled = true,
    this.maxLines = 1,
    this.minLines,
    this.keyboardType,
    this.textInputAction,
    this.validator,
    this.onChanged,
    this.onSubmitted,
    this.autofocus = false,
  });

  @override
  State<CustomTextField> createState() => _CustomTextFieldState();
}

class _CustomTextFieldState extends State<CustomTextField> {
  bool _obscureText = true;
  late FocusNode _focusNode;
  bool _isFocused = false;

  @override
  void initState() {
    super.initState();
    _focusNode = FocusNode();
    _focusNode.addListener(() {
      setState(() {
        _isFocused = _focusNode.hasFocus;
      });
    });
  }

  @override
  void dispose() {
    _focusNode.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {


    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (widget.labelText != null) ...[
          Text(
            widget.labelText!,
            style: DesignTokens.label.copyWith(
              color: DesignTokens.textHigh,
            ),
          ),
          const SizedBox(height: DesignTokens.spacing8),
        ],
        TextFormField(
          controller: widget.controller,
          focusNode: _focusNode,
          obscureText: widget.isPassword ? _obscureText : false,
          enabled: widget.enabled,
          maxLines: widget.isPassword ? 1 : widget.maxLines,
          minLines: widget.minLines,
          keyboardType: widget.keyboardType,
          textInputAction: widget.textInputAction,
          validator: widget.validator,
          onChanged: widget.onChanged,
          onFieldSubmitted: widget.onSubmitted,
          autofocus: widget.autofocus,
          style: DesignTokens.bodyMedium.copyWith(
            color: widget.enabled ? DesignTokens.textHigh : DesignTokens.textDisabled,
          ),
          decoration: InputDecoration(
            hintText: widget.hintText,
            hintStyle: DesignTokens.bodyMedium.copyWith(
              color: DesignTokens.textMuted,
            ),
            prefixIcon: widget.leadingIcon != null
                ? Icon(
                    widget.leadingIcon,
                    color: _isFocused 
                        ? DesignTokens.primary 
                        : DesignTokens.textMuted,
                    size: 20,
                  )
                : null,
            suffixIcon: _buildSuffixIcon(),
            filled: true,
            fillColor: widget.enabled 
                ? (_isFocused 
                    ? DesignTokens.primary.withValues(alpha: 0.05)
                    : DesignTokens.surfaceMuted)
                : DesignTokens.surfaceMuted.withValues(alpha: 0.5),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(DesignTokens.radiusMd),
              borderSide: const BorderSide(
                color: DesignTokens.borderSubtle,
                width: 1,
              ),
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(DesignTokens.radiusMd),
              borderSide: const BorderSide(
                color: DesignTokens.borderSubtle,
                width: 1,
              ),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(DesignTokens.radiusMd),
              borderSide: const BorderSide(
                color: DesignTokens.primary,
                width: 2,
              ),
            ),
            errorBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(DesignTokens.radiusMd),
              borderSide: const BorderSide(
                color: DesignTokens.error,
                width: 1,
              ),
            ),
            focusedErrorBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(DesignTokens.radiusMd),
              borderSide: const BorderSide(
                color: DesignTokens.error,
                width: 2,
              ),
            ),
            disabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(DesignTokens.radiusMd),
              borderSide: BorderSide(
                color: DesignTokens.borderSubtle.withValues(alpha: 0.5),
                width: 1,
              ),
            ),
            contentPadding: const EdgeInsets.symmetric(
              horizontal: DesignTokens.spacing16,
              vertical: DesignTokens.spacing16,
            ),
            errorStyle: DesignTokens.caption.copyWith(
              color: DesignTokens.error,
            ),
          ),
        ),
      ],
    );
  }

  Widget? _buildSuffixIcon() {
    if (widget.isPassword) {
      return IconButton(
        icon: Icon(
          _obscureText ? Icons.visibility_off : Icons.visibility,
          color: _isFocused 
              ? DesignTokens.primary 
              : DesignTokens.textMuted,
          size: 20,
        ),
        onPressed: () {
          setState(() {
            _obscureText = !_obscureText;
          });
        },
      );
    } else if (widget.trailingIcon != null) {
      return IconButton(
        icon: Icon(
          widget.trailingIcon,
          color: _isFocused 
              ? DesignTokens.primary 
              : DesignTokens.textMuted,
          size: 20,
        ),
        onPressed: widget.onTrailingIconTap,
      );
    }
    return null;
  }
}

/// A search text field variant with built-in search styling
class SearchTextField extends StatelessWidget {
  /// Controller for the text field
  final TextEditingController controller;
  
  /// Hint text to display when the field is empty
  final String hintText;
  
  /// Callback when the field value changes
  final void Function(String)? onChanged;
  
  /// Callback when the field is submitted
  final void Function(String)? onSubmitted;
  
  /// Callback for clear button tap
  final VoidCallback? onClear;

  const SearchTextField({
    super.key,
    required this.controller,
    this.hintText = 'Search...',
    this.onChanged,
    this.onSubmitted,
    this.onClear,
  });

  @override
  Widget build(BuildContext context) {
    return CustomTextField(
      controller: controller,
      hintText: hintText,
      leadingIcon: Icons.search,
      trailingIcon: controller.text.isNotEmpty ? Icons.clear : null,
      onTrailingIconTap: onClear ?? () => controller.clear(),
      onChanged: onChanged,
      onSubmitted: onSubmitted,
      textInputAction: TextInputAction.search,
    );
  }
}