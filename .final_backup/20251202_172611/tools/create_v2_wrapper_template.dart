// Developer helper (not executed automatically) - template to create wrappers
// Use this snippet to quickly generate wrappers for pages that have _v2 variants.
//
// Example wrapper pattern:
//
// import 'old.dart' as old;
// import 'new_v2.dart' as newp;
// const bool USE_V2_UI = true;
// class PageWrapper extends StatelessWidget {
//   @override Widget build(context) => USE_V2_UI ? newp.PageV2() : old.Page();
// }
//
// Copy & paste and adapt for pages you need to toggle.
