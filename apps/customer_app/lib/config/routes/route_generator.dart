import 'package:flutter/material.dart';
import '../../core/constants/route_constants.dart';
import '../../features/auth/presentation/pages/login_page.dart';
import '../../features/auth/presentation/pages/signup_page.dart';
import '../../features/auth/presentation/pages/forgot_password_page.dart';
import '../../features/home/presentation/pages/home_page.dart';
import '../../features/profile/presentation/pages/profile_page.dart';
import '../../features/bookings/presentation/pages/my_bookings_page.dart';
import '../../features/bookings/presentation/pages/booking_detail_screen.dart';
import '../../features/bookings/models/booking.dart';
import '../../features/search/presentation/pages/search_screen.dart';
import '../../features/chat/presentation/pages/chat_room_page.dart';
import '../../features/checkout/presentation/pages/payment_success_page.dart';
import '../../features/checkout/presentation/pages/payment_failure_page.dart';
import '../../features/checkout/presentation/pages/transaction_history_page.dart';
import '../../features/checkout/domain/models/transaction.dart';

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
          builder: (_) => const ForgotPasswordPage(),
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
          builder: (_) => const MyBookingsPage(),
          settings: settings,
        );
      
      case RouteConstants.bookingDetails:
        final args = settings.arguments;
        if (args is String) {
          return MaterialPageRoute(
            builder: (_) => BookingDetailScreenRoute(bookingId: args),
            settings: settings,
          );
        }
        if (args is Booking) {
          return MaterialPageRoute(
            builder: (_) => BookingDetailScreen(booking: args),
            settings: settings,
          );
        }
        return _errorRoute('Missing booking details');
      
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

      case RouteConstants.paymentSuccess:
        final args = settings.arguments;
        if (args is String) {
          return MaterialPageRoute(
            builder: (_) => PaymentSuccessPage(transactionId: args),
            settings: settings,
          );
        }
        if (args is Map<String, dynamic>) {
          final transactionId = (args['transactionId'] as String?) ?? '';
          final simulatedTransaction = args['transaction'] as Transaction?;
          if (transactionId.isNotEmpty) {
            return MaterialPageRoute(
              builder: (_) => PaymentSuccessPage(
                transactionId: transactionId,
                simulatedTransaction: simulatedTransaction,
              ),
              settings: settings,
            );
          }
        }
        return _errorRoute('Missing transaction ID');
      
      case RouteConstants.paymentFailure:
        final args = settings.arguments;
        if (args is String) {
          return MaterialPageRoute(
            builder: (_) => PaymentFailurePage(
              transactionId: args,
            ),
            settings: settings,
          );
        }
        if (args is Map<String, dynamic>) {
          return MaterialPageRoute(
            builder: (_) => PaymentFailurePage(
              transactionId: args['transactionId'] as String,
              errorMessage: args['errorMessage'] as String?,
            ),
            settings: settings,
          );
        }
        return _errorRoute('Missing transaction ID');
      
      case RouteConstants.transactionHistory:
        return MaterialPageRoute(
          builder: (_) => const TransactionHistoryPage(),
          settings: settings,
        );
      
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