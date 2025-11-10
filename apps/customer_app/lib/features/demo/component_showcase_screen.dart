import 'package:flutter/material.dart';
import '../../shared/theme/design_tokens.dart';
import '../../shared/widgets/buttons/primary_button_v2.dart';
import '../../shared/widgets/states/empty_state_card_v2.dart';
import '../../shared/widgets/states/error_card_v2.dart';
import '../../shared/widgets/cards/modern_card.dart';

/// Component Showcase Screen
/// Displays all new UI components for testing and documentation
class ComponentShowcaseScreen extends StatefulWidget {
  const ComponentShowcaseScreen({super.key});

  @override
  State<ComponentShowcaseScreen> createState() => _ComponentShowcaseScreenState();
}

class _ComponentShowcaseScreenState extends State<ComponentShowcaseScreen> {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('UI Component Showcase'),
        backgroundColor: DesignTokens.primary,
        foregroundColor: Colors.white,
      ),
      body: ListView(
        padding: EdgeInsets.all(DesignTokens.spacing16),
        children: [
          _buildSection(
            'Design Tokens',
            _buildDesignTokensDemo(),
          ),
          _buildSection(
            'Buttons',
            _buildButtonsDemo(),
          ),
          _buildSection(
            'State Components',
            _buildStateComponentsDemo(),
          ),
          _buildSection(
            'Cards',
            _buildCardsDemo(),
          ),
        ],
      ),
    );
  }

  Widget _buildSection(String title, Widget content) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: EdgeInsets.symmetric(vertical: DesignTokens.spacing16),
          child: Text(
            title,
            style: DesignTokens.titleLarge.copyWith(
              color: DesignTokens.primary,
            ),
          ),
        ),
        content,
        SizedBox(height: DesignTokens.spacing32),
      ],
    );
  }

  Widget _buildDesignTokensDemo() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Colors
        Text('Colors', style: DesignTokens.titleMedium),
        SizedBox(height: DesignTokens.spacing12),
        Wrap(
          spacing: DesignTokens.spacing8,
          runSpacing: DesignTokens.spacing8,
          children: [
            _colorChip('Primary', DesignTokens.primary),
            _colorChip('Success', DesignTokens.success),
            _colorChip('Error', DesignTokens.error),
            _colorChip('Warning', DesignTokens.warning),
          ],
        ),
        SizedBox(height: DesignTokens.spacing24),
        
        // Typography
        Text('Typography', style: DesignTokens.titleMedium),
        SizedBox(height: DesignTokens.spacing12),
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Display Large', style: DesignTokens.displayLarge),
            Text('Title Large', style: DesignTokens.titleLarge),
            Text('Body', style: DesignTokens.body),
            Text('Caption', style: DesignTokens.caption),
          ],
        ),
      ],
    );
  }

  Widget _colorChip(String label, Color color) {
    return Container(
      padding: EdgeInsets.symmetric(
        horizontal: DesignTokens.spacing16,
        vertical: DesignTokens.spacing8,
      ),
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(DesignTokens.radiusMd),
      ),
      child: Text(
        label,
        style: DesignTokens.bodyMedium.copyWith(color: Colors.white),
      ),
    );
  }

  Widget _buildButtonsDemo() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        // Primary Buttons
        PrimaryButtonV2(
          label: 'Primary Button',
          onPressed: () => _showSnackBar('Primary pressed'),
        ),
        SizedBox(height: DesignTokens.spacing12),
        
        PrimaryButtonV2(
          label: 'Loading Button',
          onPressed: () {},
          loading: true,
        ),
        SizedBox(height: DesignTokens.spacing12),
        
        PrimaryButtonV2(
          label: 'With Icon',
          icon: Icons.star,
          onPressed: () => _showSnackBar('Icon button pressed'),
        ),
        SizedBox(height: DesignTokens.spacing12),
        
        // Secondary Button
        SecondaryButton(
          label: 'Secondary Button',
          onPressed: () => _showSnackBar('Secondary pressed'),
        ),
        SizedBox(height: DesignTokens.spacing12),
        
        // Text Button
        TextButtonV2(
          label: 'Text Button',
          onPressed: () => _showSnackBar('Text button pressed'),
        ),
        SizedBox(height: DesignTokens.spacing12),
        
        // Disabled Button
        PrimaryButtonV2(
          label: 'Disabled Button',
          onPressed: null,
        ),
      ],
    );
  }

  Widget _buildStateComponentsDemo() {
    return Column(
      children: [
        // Empty State
        EmptyStateCardV2(
          icon: Icons.inbox,
          title: 'No Items',
          message: 'You haven\'t added any items yet',
          actionLabel: 'Add Item',
          onAction: () => _showSnackBar('Add item pressed'),
        ),
        SizedBox(height: DesignTokens.spacing16),
        
        // Error State
        ErrorCardV2(
          title: 'Something Went Wrong',
          description: 'Unable to load data. Please try again.',
          onRetry: () => _showSnackBar('Retry pressed'),
        ),
        SizedBox(height: DesignTokens.spacing16),
        
        // Success State
        SuccessCard(
          title: 'Success!',
          description: 'Your action was completed successfully.',
        ),
      ],
    );
  }

  Widget _buildCardsDemo() {
    return Column(
      children: [
        // Modern Card with tap
        ModernCard(
          onTap: () => _showSnackBar('Card tapped'),
          child: Padding(
            padding: EdgeInsets.all(DesignTokens.spacing16),
            child: Text(
              'Tap me! This is a modern card with tap support.',
              style: DesignTokens.body,
            ),
          ),
        ),
        SizedBox(height: DesignTokens.spacing16),
        
        // Info Card
        InfoCard(
          icon: Icons.info,
          title: 'Information',
          subtitle: 'This is an info card with icon',
          onTap: () => _showSnackBar('Info card tapped'),
        ),
        SizedBox(height: DesignTokens.spacing16),
        
        // Stat Cards Row
        Row(
          children: [
            Expanded(
              child: StatCard(
                label: 'Revenue',
                value: '\$12.5K',
                icon: Icons.attach_money,
                trend: '+12%',
                isPositiveTrend: true,
              ),
            ),
            SizedBox(width: DesignTokens.spacing12),
            Expanded(
              child: StatCard(
                label: 'Orders',
                value: '245',
                icon: Icons.shopping_cart,
                trend: '-5%',
                isPositiveTrend: false,
              ),
            ),
          ],
        ),
      ],
    );
  }

  void _showSnackBar(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        duration: const Duration(seconds: 2),
        behavior: SnackBarBehavior.floating,
      ),
    );
  }
}
