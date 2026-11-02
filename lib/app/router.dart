import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../features/capture/home_screen.dart';
import '../features/legal/legal_document.dart';
import '../features/legal/legal_screen.dart';
import '../features/onboarding/welcome_screen.dart';
import '../features/settings/settings_controller.dart';
import '../features/settings/settings_screen.dart';

abstract final class AppRoutes {
  static const home = '/';
  static const welcome = '/welcome';
  static const settings = '/settings';
  static String legal(LegalDocument doc) => '/legal/${doc.slug}';
}

final routerProvider = Provider<GoRouter>((ref) {
  // Read once: the start screen is decided at launch only.
  final onboarded = ref.read(settingsProvider).onboarded;
  final router = GoRouter(
    initialLocation: onboarded ? AppRoutes.home : AppRoutes.welcome,
    routes: [
      GoRoute(
        path: AppRoutes.home,
        builder: (context, state) => const HomeScreen(),
      ),
      GoRoute(
        path: AppRoutes.welcome,
        builder: (context, state) => const WelcomeScreen(),
      ),
      GoRoute(
        path: AppRoutes.settings,
        builder: (context, state) => const SettingsScreen(),
      ),
      GoRoute(
        path: '/legal/:doc',
        builder: (context, state) => LegalScreen(
          document: LegalDocument.fromSlug(state.pathParameters['doc']!),
        ),
      ),
    ],
  );
  ref.onDispose(router.dispose);
  return router;
});
