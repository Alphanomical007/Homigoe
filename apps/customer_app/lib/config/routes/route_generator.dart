import 'package:flutter/material.dart';
import '../../core/constants/route_constants.dart';
import '../../features/auth/presentation/pages/login_page.dart';
import '../../features/auth/presentation/pages/signup_page.dart';
import '../../features/home/presentation/pages/home_page.dart';
import '../../features/profile/presentation/pages/profile_page.dart';
import '../../features/bookings/presentation/pages/bookings_page.dart';
import '../../features/search/presentation/pages/search_screen.dart';
import '../../features/chat/presentation/pages/chat_room_page.dart';

/// Route generator for the application
class RouteGenerator {
  static Route<dynamic> generateRoute(RouteSettings settings) {
    switch (settings.name) {
      case RouteConstants.login:
        return MaterialPageRoute(
          builder: (_) => const LoginPage(),
          settings: settings,
        );
      
      case RouteConstants.register:
        return MaterialPageRoute(
          builder: (_) => const SignUpPage(),
          settings: settings,
        );
      
      case RouteConstants.forgotPassword:
        return MaterialPageRoute(
          builder: (_) => const LoginPage(), // TODO: Create forgot password page
          settings: settings,
        );
      
      case RouteConstants.home:
        return MaterialPageRoute(
          builder: (_) => const HomePage(),
          settings: settings,
        );
      
      case RouteConstants.profile:
        return MaterialPageRoute(
          builder: (_) => const ProfilePage(),
          settings: settings,
        );
      
      case RouteConstants.bookings:
        return MaterialPageRoute(
          builder: (_) => const BookingsPage(),
          settings: settings,
        );
      
      case RouteConstants.search:
        return MaterialPageRoute(
          builder: (_) => const SearchScreen(),
          settings: settings,
        );

      case RouteConstants.chatRoom:
        final args = settings.arguments;
        if (args is ChatRoomPageArgs) {
          return MaterialPageRoute(
            builder: (_) => ChatRoomPage(args: args),
            settings: settings,
          );
        }
        return _errorRoute('Missing chat arguments');
      
      // Add more routes as needed
      
      default:
        return _errorRoute('Page not found');
    }
  }

  static Route<dynamic> _errorRoute(String message) {
    return MaterialPageRoute(
      builder: (_) => Scaffold(
        appBar: AppBar(
          title: const Text('Page Not Found'),
        ),
        body: Center(
          child: Text(
            message,
            style: const TextStyle(fontSize: 18),
            textAlign: TextAlign.center,
          ),
        ),
      ),
    );
  }
}