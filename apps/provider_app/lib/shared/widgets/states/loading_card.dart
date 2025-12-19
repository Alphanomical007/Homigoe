import 'package:flutter/material.dart';
import 'package:provider_app/shared/theme/design_tokens.dart';

class LoadingCard extends StatelessWidget {
  final double height;

  const LoadingCard({
    super.key,
    this.height = 150,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      height: height,
      decoration: BoxDecoration(
        color: DesignTokens.surface,
        borderRadius: BorderRadius.circular(12),
        boxShadow: DesignTokens.cardShadow,
      ),
      child: const Center(
        child: CircularProgressIndicator(color: DesignTokens.primary),
      ),
    );
  }
}
