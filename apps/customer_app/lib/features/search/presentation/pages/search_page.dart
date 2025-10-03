import 'package:flutter/material.dart';

import 'search_screen.dart';

/// Legacy SearchPage API retained for backward compatibility.
///
/// Delegates to the modern [SearchScreen] while providing the same constructor
/// signature so existing routing continues to function without changes.
class SearchPage extends StatelessWidget {
  const SearchPage({super.key, this.initialQuery});

  final String? initialQuery;

  @override
  Widget build(BuildContext context) {
    return SearchScreen(initialQuery: initialQuery);
  }
}