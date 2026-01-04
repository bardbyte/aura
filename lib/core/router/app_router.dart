import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../features/onboarding/screens/splash_screen.dart';
import '../../features/onboarding/screens/onboarding_screen.dart';
import '../../features/home/screens/home_screen.dart';
import '../../features/chat/screens/chat_screen.dart';
import '../../features/document_chat/screens/document_chat_screen.dart';
import '../../features/monetization/screens/paywall_screen.dart';
import '../../features/settings/screens/settings_screen.dart';

// Custom page route with fade transition
class FadePageRoute<T> extends PageRouteBuilder<T> {
  final Widget page;

  FadePageRoute({required this.page})
      : super(
          pageBuilder: (context, animation, secondaryAnimation) => page,
          transitionsBuilder: (context, animation, secondaryAnimation, child) {
            return FadeTransition(
              opacity: animation,
              child: child,
            );
          },
          transitionDuration: const Duration(milliseconds: 300),
        );
}

// Route names
class AppRoutes {
  static const String splash = '/';
  static const String onboarding = '/onboarding';
  static const String home = '/home';
  static const String chat = '/chat';
  static const String documentChat = '/document-chat';
  static const String paywall = '/paywall';
  static const String settings = '/settings';
}

// Router configuration
final appRouter = _AppRouter();

class _AppRouter extends RouterConfig<Object> {
  _AppRouter()
      : super(
          routerDelegate: _routerDelegate,
          routeInformationParser: _routeInformationParser,
          routeInformationProvider: _routeInformationProvider,
        );

  static final _routerDelegate = _AuraRouterDelegate();
  static final _routeInformationParser = _AuraRouteInformationParser();
  static final _routeInformationProvider =
      PlatformRouteInformationProvider(initialRouteInformation: RouteInformation(uri: Uri.parse('/')));
}

class _AuraRouterDelegate extends RouterDelegate<Object>
    with ChangeNotifier, PopNavigatorRouterDelegateMixin<Object> {
  @override
  final GlobalKey<NavigatorState> navigatorKey = GlobalKey<NavigatorState>();

  String _currentPath = '/';

  @override
  Widget build(BuildContext context) {
    return Navigator(
      key: navigatorKey,
      pages: [
        MaterialPage(
          key: const ValueKey('splash'),
          child: const SplashScreen(),
        ),
      ],
      onPopPage: (route, result) {
        if (!route.didPop(result)) return false;
        return true;
      },
    );
  }

  @override
  Future<void> setNewRoutePath(Object configuration) async {
    // Handle route changes
  }
}

class _AuraRouteInformationParser extends RouteInformationParser<Object> {
  @override
  Future<Object> parseRouteInformation(RouteInformation routeInformation) async {
    return routeInformation.uri.path;
  }

  @override
  RouteInformation restoreRouteInformation(Object configuration) {
    return RouteInformation(uri: Uri.parse(configuration as String));
  }
}

// Navigation helper
class AppNavigator {
  static void pushReplacement(BuildContext context, Widget screen) {
    Navigator.of(context).pushReplacement(FadePageRoute(page: screen));
  }

  static void push(BuildContext context, Widget screen) {
    Navigator.of(context).push(FadePageRoute(page: screen));
  }

  static void pop(BuildContext context) {
    Navigator.of(context).pop();
  }

  static void pushAndRemoveUntil(BuildContext context, Widget screen) {
    Navigator.of(context).pushAndRemoveUntil(
      FadePageRoute(page: screen),
      (route) => false,
    );
  }

  // Convenience methods for common navigation
  static void toHome(BuildContext context) {
    pushAndRemoveUntil(context, const HomeScreen());
  }

  static void toChat(BuildContext context, {String? initialPrompt, String? actionType}) {
    push(
      context,
      ChatScreen(
        initialPrompt: initialPrompt,
        actionType: actionType,
      ),
    );
  }

  static void toDocumentChat(BuildContext context) {
    push(context, const DocumentChatScreen());
  }

  static void toPaywall(BuildContext context) {
    push(context, const PaywallScreen());
  }

  static void toSettings(BuildContext context) {
    push(context, const SettingsScreen());
  }

  static void toOnboarding(BuildContext context) {
    pushReplacement(context, const OnboardingScreen());
  }
}
