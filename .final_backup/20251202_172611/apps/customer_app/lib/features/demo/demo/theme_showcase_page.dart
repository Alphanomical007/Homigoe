import 'package:flutter/material.dart';
import '../../core/constants/app_colors.dart';
import '../../shared/theme/app_text_styles.dart';

/// Example page demonstrating the Homigo design system
class ThemeShowcasePage extends StatefulWidget {
  const ThemeShowcasePage({super.key});

  @override
  State<ThemeShowcasePage> createState() => _ThemeShowcasePageState();
}

class _ThemeShowcasePageState extends State<ThemeShowcasePage> {
  String _radioValue = 'option1';
  bool _checkboxValue = true;
  bool _switchValue = true;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Homigo Design System'),
        actions: [
          IconButton(
            icon: const Icon(Icons.palette),
            onPressed: () {},
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Typography Section
            Text('Typography', style: AppTextStyles.h2),
            const SizedBox(height: 16),
            
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Heading 1', style: AppTextStyles.h1),
                    Text('Heading 2', style: AppTextStyles.h2),
                    Text('Heading 3', style: AppTextStyles.h3),
                    Text('Body Large Text', style: AppTextStyles.bodyLarge),
                    Text('Body Medium Text', style: AppTextStyles.bodyMedium),
                    Text('Body Small Text', style: AppTextStyles.bodySmall),
                    Text('Caption Text', style: AppTextStyles.caption),
                  ],
                ),
              ),
            ),
            
            const SizedBox(height: 24),
            
            // Colors Section
            Text('Colors', style: AppTextStyles.h2),
            const SizedBox(height: 16),
            
            Row(
              children: [
                Expanded(
                  child: Card(
                    color: AppColors.primary,
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: Text(
                        'Primary Teal\n#008080',
                        style: AppTextStyles.bodyMedium.copyWith(
                          color: AppColors.textOnPrimary,
                        ),
                        textAlign: TextAlign.center,
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Card(
                    color: AppColors.accent,
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: Text(
                        'Accent Amber\n#FFBF00',
                        style: AppTextStyles.bodyMedium.copyWith(
                          color: AppColors.textOnAccent,
                        ),
                        textAlign: TextAlign.center,
                      ),
                    ),
                  ),
                ),
              ],
            ),
            
            const SizedBox(height: 24),
            
            // Buttons Section
            Text('Buttons', style: AppTextStyles.h2),
            const SizedBox(height: 16),
            
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    ElevatedButton(
                      onPressed: () {
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(
                            content: Text('Elevated button pressed!'),
                          ),
                        );
                      },
                      child: const Text('Elevated Button'),
                    ),
                    const SizedBox(height: 8),
                    OutlinedButton(
                      onPressed: () {},
                      child: const Text('Outlined Button'),
                    ),
                    const SizedBox(height: 8),
                    TextButton(
                      onPressed: () {},
                      child: const Text('Text Button'),
                    ),
                  ],
                ),
              ),
            ),
            
            const SizedBox(height: 24),
            
            // Form Fields Section
            Text('Form Fields', style: AppTextStyles.h2),
            const SizedBox(height: 16),
            
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  children: [
                    TextFormField(
                      decoration: const InputDecoration(
                        labelText: 'Email Address',
                        hintText: 'Enter your email',
                        prefixIcon: Icon(Icons.email),
                      ),
                    ),
                    const SizedBox(height: 16),
                    TextFormField(
                      decoration: const InputDecoration(
                        labelText: 'Password',
                        hintText: 'Enter your password',
                        prefixIcon: Icon(Icons.lock),
                        suffixIcon: Icon(Icons.visibility),
                      ),
                      obscureText: true,
                    ),
                  ],
                ),
              ),
            ),
            
            const SizedBox(height: 24),
            
            // Interactive Elements Section
            Text('Interactive Elements', style: AppTextStyles.h2),
            const SizedBox(height: 16),
            
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  children: [
                    CheckboxListTile(
                      title: Text('Checkbox Option', style: AppTextStyles.bodyMedium),
                      value: _checkboxValue,
                      onChanged: (value) {
                        setState(() {
                          _checkboxValue = value ?? false;
                        });
                      },
                    ),
                    ListTile(
                      title: Text('Radio Option', style: AppTextStyles.bodyMedium),
                      leading: GestureDetector(
                        onTap: () {
                          setState(() {
                            _radioValue = _radioValue == 'option1' ? '' : 'option1';
                          });
                        },
                        child: Container(
                          width: 20,
                          height: 20,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            border: Border.all(
                              color: Theme.of(context).primaryColor,
                              width: 2,
                            ),
                            color: _radioValue == 'option1' 
                                ? Theme.of(context).primaryColor 
                                : Colors.transparent,
                          ),
                          child: _radioValue == 'option1'
                              ? Icon(
                                  Icons.circle,
                                  size: 8,
                                  color: Theme.of(context).colorScheme.onPrimary,
                                )
                              : null,
                        ),
                      ),
                      onTap: () {
                        setState(() {
                          _radioValue = _radioValue == 'option1' ? '' : 'option1';
                        });
                      },
                    ),
                    SwitchListTile(
                      title: Text('Switch Option', style: AppTextStyles.bodyMedium),
                      value: _switchValue,
                      onChanged: (value) {
                        setState(() {
                          _switchValue = value;
                        });
                      },
                    ),
                  ],
                ),
              ),
            ),
            
            const SizedBox(height: 24),
            
            // Chips Section
            Text('Chips', style: AppTextStyles.h2),
            const SizedBox(height: 16),
            
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Wrap(
                  spacing: 8,
                  children: [
                    Chip(
                      label: Text('Service', style: AppTextStyles.labelMedium),
                      avatar: const Icon(Icons.home_repair_service, size: 16),
                    ),
                    Chip(
                      label: Text('Cleaning', style: AppTextStyles.labelMedium),
                      avatar: const Icon(Icons.cleaning_services, size: 16),
                    ),
                    Chip(
                      label: Text('Plumbing', style: AppTextStyles.labelMedium),
                      avatar: const Icon(Icons.plumbing, size: 16),
                    ),
                  ],
                ),
              ),
            ),
            
            const SizedBox(height: 32),
          ],
        ),
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () {
          showDialog(
            context: context,
            builder: (context) => AlertDialog(
              title: Text('Dialog Example', style: AppTextStyles.h5),
              content: Text(
                'This is how dialogs look with the Homigo theme.',
                style: AppTextStyles.bodyMedium,
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.of(context).pop(),
                  child: const Text('Cancel'),
                ),
                ElevatedButton(
                  onPressed: () => Navigator.of(context).pop(),
                  child: const Text('OK'),
                ),
              ],
            ),
          );
        },
        child: const Icon(Icons.add),
      ),
    );
  }
}