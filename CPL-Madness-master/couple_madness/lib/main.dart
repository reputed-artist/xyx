import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:provider/provider.dart';
import 'l10n/app_localizations.dart';
import 'models/app_models.dart';
import 'presentation/auth_screen.dart';
import 'presentation/chat_screen.dart';
import 'presentation/couple_level_screen.dart';
import 'presentation/home_screen.dart';
import 'presentation/notifications_screen.dart';
import 'presentation/partner_connection_screen.dart';
import 'presentation/profile_screen.dart';
import 'presentation/todays_plans_screen.dart';
import 'state/app_state.dart';
import 'theme/app_theme.dart';
import 'widgets/app_navigation.dart';
import 'widgets/pin_lock_screen.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(
    ChangeNotifierProvider(
      create: (_) => AppState(),
      child: const CoupleMadnessApp(),
    ),
  );
}

class CoupleMadnessApp extends StatelessWidget {
  const CoupleMadnessApp({super.key});

  @override
  Widget build(BuildContext context) {
    final locale = context.select<AppState, Locale>((s) => s.locale);
    return MaterialApp(
      title: 'CoupleMadness',
      debugShowCheckedModeBanner: false,
      locale: locale,
      supportedLocales: AppLocalizations.supportedLocales,
      localizationsDelegates: const [
        AppLocalizations.delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      theme: AppTheme.lightTheme,
      home: const AppShell(),
    );
  }
}

class AppShell extends StatefulWidget {
  const AppShell({super.key});

  @override
  State<AppShell> createState() => _AppShellState();
}

class _AppShellState extends State<AppShell> {
  String? _lastToastShown;

  Widget _buildActiveScreen(AppRoute route) {
    switch (route) {
      case AppRoute.auth:
        return const AuthScreen();
      case AppRoute.connect:
        return const PartnerConnectionScreen();
      case AppRoute.chat:
        return const ChatScreen();
      case AppRoute.profile:
        return const ProfileScreen();
      case AppRoute.coupleLevel:
        return const CoupleLevelScreen();
      case AppRoute.plans:
        return const TodaysPlansScreen();
      case AppRoute.notifications:
        return const NotificationsScreen();
      case AppRoute.home:
        return const HomeScreen();
    }
  }

  @override
  Widget build(BuildContext context) {
    final appState = context.watch<AppState>();

    if (appState.toastMessage != null &&
        appState.toastMessage != _lastToastShown) {
      _lastToastShown = appState.toastMessage;
      Future.delayed(const Duration(seconds: 3), () {
        if (mounted) {
          _lastToastShown = null;
          appState.clearToast();
        }
      });
    }

    if (appState.isAppLocked) {
      return PinLockScreen(onVerifyPin: appState.unlockWithPin);
    }

    if (!appState.isAuthenticated || appState.route == AppRoute.auth) {
      return const AuthScreen();
    }

    final isOnHome = appState.route == AppRoute.home;

    return PopScope<Object?>(
      canPop: isOnHome,
      onPopInvokedWithResult: (didPop, _) {
        if (didPop) return;
        if (appState.route != AppRoute.home) {
          appState.navigate(AppRoute.home);
        }
      },
      child: Stack(
        children: [
          _buildActiveScreen(appState.route),
          if (appState.route != AppRoute.coupleLevel &&
              appState.route != AppRoute.chat)
            Positioned(
              left: 0,
              right: 0,
              bottom: 0,
              child: AppBottomNav(
                currentRoute: appState.route,
                onSelect: (next) => appState.navigate(next),
              ),
            ),
          if (appState.toastMessage != null)
            Positioned(
              top: MediaQuery.of(context).padding.top + 14,
              left: 20,
              right: 20,
              child: IgnorePointer(
                child: Material(
                  color: appState.toastColor,
                  elevation: 8,
                  borderRadius: BorderRadius.circular(18),
                  child: Padding(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 16, vertical: 11),
                    child: Text(
                      appState.toastMessage!,
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}
