import 'package:flutter/cupertino.dart';

import '../../../activity/presentation/pages/activity_page.dart';

/// Legacy entry point that now mirrors the redesigned Activity experience.
class BookingsPage extends StatelessWidget {
  const BookingsPage({super.key});

  @override
  Widget build(BuildContext context) {
    return const ActivityPage();
  }
}
