import 'package:flutter/foundation.dart';

/// Global controller to change tabs in ProviderAppShell from nested pages
class ProviderShellController {
  static final ValueNotifier<int> tabIndex = ValueNotifier<int>(0);
}
