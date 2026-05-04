import 'package:go_router/go_router.dart';
import 'pages/login_page.dart';
import 'pages/register_page.dart';
import 'pages/product_list_page.dart';
import 'pages/product_detail_page.dart';
import 'pages/cart_page.dart';
import 'services/auth_service.dart';

final goRouter = GoRouter(
  initialLocation: '/',
  // Redirection logique : protection des routes
  redirect: (context, state) {
    final bool loggedIn = authService.isAuthenticated;
    final bool isLoggingIn = state.matchedLocation == '/login' || state.matchedLocation == '/register';

    if (!loggedIn && !isLoggingIn) return '/login'; // Pas connecté ? -> Login
    if (loggedIn && isLoggingIn) return '/'; // Déjà connecté ? -> Accueil
    return null;
  },
  routes: [
    GoRoute(
      path: '/',
      builder: (context, state) => ProductListPage(),
      routes: [
        GoRoute(
          path: 'product/:id', // Route avec paramètre
          builder: (context, state) {
            final product = state.extra; // On passe l'objet produit via 'extra'
            return ProductDetailPage(product: product);
          },
        ),
      ],
    ),
    GoRoute(path: '/login', builder: (context, state) => LoginPage()),
    GoRoute(path: '/register', builder: (context, state) => RegisterPage()),
    GoRoute(path: '/cart', builder: (context, state) => CartPage()),
  ],
);