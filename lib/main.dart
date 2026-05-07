import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'pages/product_list_page.dart';
import 'pages/product_detail_page.dart';
import 'pages/login_page.dart';
import 'pages/register_page.dart';
import 'pages/cart_page.dart';
import 'pages/favorites_page.dart';
import 'services/favorites_service.dart';
import 'services/cart_service.dart';
import 'services/auth_service.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

void main() async {
  // Nécessaire pour initialiser les SharedPreferences avant le runApp
  WidgetsFlutterBinding.ensureInitialized();
  
  await Supabase.initialize(
    url: 'https://cjzdkqymvxxsrxtwntor.supabase.co',
    anonKey: 'sb_publishable_2lC0txrcQXppZZ6-ghPVgA_FIatop9o', // Utilisez la clé de votre image Cap.PNG
  );

  // 1. On charge les données persistantes (Token, Favoris, Panier)
  await authService.loadToken();
  await favoritesService.loadFavorites();
  await cartService.loadCart();

  runApp(const MyApp());
}

// 2. Configuration de la navigation avec GoRouter
final GoRouter _router = GoRouter(
  initialLocation: '/',
  // REDIRECTION : C'est ici que l'on vérifie si l'utilisateur est connecté
  redirect: (BuildContext context, GoRouterState state) {
    final bool loggedIn = authService.isAuthenticated;
    final bool isLoggingIn = state.matchedLocation == '/login' || state.matchedLocation == '/register';

    // Si pas connecté et n'est pas sur une page d'auth -> Go Login
    if (!loggedIn && !isLoggingIn) return '/login';
    
    // Si connecté et essaie d'aller sur Login -> Go Accueil
    if (loggedIn && isLoggingIn) return '/';
    
    return null;
  },
  routes: [
    GoRoute(
      path: '/',
      builder: (context, state) => ProductListPage(),
    ),
    GoRoute(
      path: '/login',
      builder: (context, state) => LoginPage(),
    ),
    GoRoute(
      path: '/register',
      builder: (context, state) => RegisterPage(),
    ),
    GoRoute(
      path: '/cart',
      builder: (context, state) => CartPage(),
    ),
    GoRoute(
      path: '/favorites',
      builder: (context, state) => FavoritesPage(),
    ),
    GoRoute(
      path: '/product-detail',
      builder: (context, state) {
        // Récupération de l'objet produit passé lors de la navigation
        final product = state.extra;
        return ProductDetailPage(product: product);
      },
    ),
  ],
);

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    // 3. On utilise .router pour activer GoRouter
    return MaterialApp.router(
      routerConfig: _router,
      debugShowCheckedModeBanner: false,
      title: 'Ma Boutique',
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.blue),
        useMaterial3: true,
      ),
    );
  }
}