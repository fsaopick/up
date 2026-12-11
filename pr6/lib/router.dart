import 'package:go_router/go_router.dart';
import 'auth/auth_notifier.dart';
import 'auth/auth_models.dart';
import 'screens/catalog_screen.dart';
import 'screens/drink_form_screen.dart';
import 'screens/auth_screen.dart';
import 'screens/data_workspace_screen.dart';
import 'screens/calendar_screen.dart';

GoRouter buildRouter(AuthNotifier auth) => GoRouter(
  refreshListenable: auth,
  initialLocation: '/drinks',
  redirect: (context, state) {
    final public =
        state.matchedLocation == '/login' ||
        state.matchedLocation == '/register';
    if (auth.restoring) {
      return null;
    }
    if (!auth.isAuthenticated && !public) {
      return '/login?from=${Uri.encodeComponent(state.uri.toString())}';
    }
    if (auth.isAuthenticated && public) {
      return '/drinks';
    }
    return null;
  },
  routes: [
    GoRoute(
      path: '/login',
      builder: (_, s) => LoginScreen(from: s.uri.queryParameters['from']),
    ),
    GoRoute(path: '/register', builder: (_, __) => const RegisterScreen()),
    GoRoute(path: '/drinks', builder: (_, __) => const CatalogScreen()),
    GoRoute(
      path: '/brands',
      builder: (_, __) => const CatalogScreen(showBrands: true),
    ),
    GoRoute(
      path: '/data',
      redirect: (_, __) => auth.has(Role.librarian) ? null : '/forbidden',
      builder: (_, __) => const DataWorkspaceScreen(),
    ),
    GoRoute(path: '/calendar', builder: (_, __) => const CalendarScreen()),
    GoRoute(
      path: '/drinks/new',
      redirect: (_, __) => auth.has(Role.librarian) ? null : '/forbidden',
      builder: (_, __) => const DrinkFormScreen(),
    ),
    GoRoute(
      path: '/drinks/:id/edit',
      redirect: (_, __) => auth.has(Role.librarian) ? null : '/forbidden',
      builder: (_, s) =>
          DrinkFormScreen(id: int.tryParse(s.pathParameters['id'] ?? '')),
    ),
    GoRoute(
      path: '/admin',
      redirect: (_, __) => auth.has(Role.admin) ? null : '/forbidden',
      builder: (_, __) => const AdminScreen(),
    ),
    GoRoute(path: '/forbidden', builder: (_, __) => const ForbiddenScreen()),
  ],
);
