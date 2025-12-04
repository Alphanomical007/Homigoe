import 'package:flutter/material.dart';

import '../config/ui_toggle.dart';

/// Simple debug page that surfaces the current V2 flag state and entry points.
class V2PreviewPage extends StatelessWidget {
  const V2PreviewPage({super.key});

  @override
  Widget build(BuildContext context) {
    debugPrint('V2PreviewPage mounted — USE_V2_UI=$USE_V2_UI');
    return Scaffold(
      appBar: AppBar(title: const Text('V2 Preview')),
      body: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text('USE_V2_UI flag is ${USE_V2_UI ? 'ENABLED' : 'DISABLED'}'),
            const SizedBox(height: 16),
            FilledButton(
              onPressed: () {
                debugPrint('TODO: wire to modern shell navigation once implemented.');
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Preview navigation pending.')),
                );
              },
              child: const Text('Navigate to Modern Shell'),
            ),
          ],
        ),
      ),
    );
  }
}
