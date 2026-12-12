import 'package:flutter/material.dart';

import '../presentation/home_screen/home_screen.dart';
import '../presentation/profile_screen/profile_screen.dart';
import '../presentation/sign_up_login_screen/sign_up_login_screen.dart';
import '../presentation/partner_connection_screen/partner_connection_screen.dart';
import '../presentation/notification_screen/notification_screen.dart';
import '../presentation/chat_screen/chat_screen.dart';
import '../presentation/todays_plans_screen/todays_plans_screen.dart';

class AppRoutes {
  static const String initial = '/';
  static const String homeScreen = '/home-screen';
  static const String partnerConnectionScreen = '/partner-connection-screen';
  static const String signUpLoginScreen = '/sign-up-login-screen';
  static const String profileScreen = '/profile-screen';
  static const String notificationScreen = '/notification-screen';
  static const String chatScreen = '/chat-screen';
  static const String todaysPlansScreen = '/todays-plans-screen';

  static Route<dynamic> generateRoute(RouteSettings settings) {
    switch (settings.name) {
      case initial:
        return MaterialPageRoute(builder: (_) => const SignUpLoginScreen());
      case homeScreen:
        return MaterialPageRoute(builder: (_) => const HomeScreen());
      case signUpLoginScreen:
        return MaterialPageRoute(builder: (_) => const SignUpLoginScreen());
      case partnerConnectionScreen:
        return MaterialPageRoute(builder: (_) => const PartnerConnectionScreen());
      case profileScreen:
        return MaterialPageRoute(builder: (_) => const ProfileScreen());
      case notificationScreen:
        return MaterialPageRoute(builder: (_) => const NotificationScreen());
      case todaysPlansScreen:
        return MaterialPageRoute(builder: (_) => const TodaysPlansScreen());
      case chatScreen:
        final args = settings.arguments as Map<String, dynamic>?;
        return MaterialPageRoute(
          builder: (_) => ChatScreen(
            partnerName: args?['partnerName'] as String? ?? 'Priya Nair',
            partnerImageUrl: args?['partnerImageUrl'] as String? ?? 'https://images.unsplash.com/photo-1669199818951-027e0ce04ef8',
          ),
        );
      default:
        return MaterialPageRoute(builder: (_) => const SignUpLoginScreen());
    }
  }

  static Map<String, WidgetBuilder> get routes {
    return {
      initial: (context) => const SignUpLoginScreen(),
      homeScreen: (context) => const HomeScreen(),
      signUpLoginScreen: (context) => const SignUpLoginScreen(),
      partnerConnectionScreen: (context) => const PartnerConnectionScreen(),
      profileScreen: (context) => const ProfileScreen(),
      notificationScreen: (context) => const NotificationScreen(),
      todaysPlansScreen: (context) => const TodaysPlansScreen(),
      chatScreen: (context) => const ChatScreen(
        partnerName: 'Priya Nair',
        partnerImageUrl: 'https://images.unsplash.com/photo-1669199818951-027e0ce04ef8',
      ),
    };
  }
}
