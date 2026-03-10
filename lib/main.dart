import 'package:flutter/material.dart';
import 'pages/product_list_page.dart';
import 'services/favorites_service.dart';
import 'services/cart_service.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await favoritesService.loadFavorites();
  await cartService.loadCart();

  runApp(MyApp());
}

class MyApp extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      home: ProductListPage(),
    );
  }
}


