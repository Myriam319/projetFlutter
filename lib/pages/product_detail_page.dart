import 'package:flutter/material.dart';
import '../services/favorites_service.dart';
import '../services/cart_service.dart';
import '../services/auth_service.dart'; // Import ajouté

class ProductDetailPage extends StatefulWidget {
  final dynamic product;

  const ProductDetailPage({required this.product});

  @override
  State<ProductDetailPage> createState() => _ProductDetailPageState();
}

class _ProductDetailPageState extends State<ProductDetailPage> {
  @override
  Widget build(BuildContext context) {
    final product = widget.product;
    final int id = product["id"];

    return Scaffold(
      appBar: AppBar(
        title: Text(product["title"]),
        actions: [
          IconButton(
            icon: Icon(
              favoritesService.isFavorite(id)
                  ? Icons.favorite
                  : Icons.favorite_border,
              color: Colors.red,
            ),
            onPressed: () async {
              await favoritesService.toggleFavorite(id);
              setState(() {});
            },
          ),
          IconButton(
            icon: Icon(
              cartService.isInCart(id)
                  ? Icons.shopping_cart
                  : Icons.shopping_cart_outlined,
              color: Colors.blue,
            ),
            onPressed: () async {
              // --- VERIFICATION AUTHENTIFICATION ---
              if (!authService.isAuthenticated) {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text("Veuillez vous connecter pour ajouter au panier")),
                );
                return;
              }
              // -------------------------------------
              await cartService.toggleCart(id);
              setState(() {});
            },
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Image.network(
              product["images"][0],
              height: 380,
              width: double.infinity,
              fit: BoxFit.cover,
            ),
            const SizedBox(height: 20),
            Text(
              product["title"],
              style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 10),
            Text(
              "${product["price"]} €",
              style: const TextStyle(fontSize: 22, color: Colors.green, fontWeight: FontWeight.w600),
            ),
            const SizedBox(height: 20),
            Text(
              product["description"],
              style: const TextStyle(fontSize: 16),
            ),
            const SizedBox(height: 30),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                icon: Icon(
                  cartService.isInCart(id)
                      ? Icons.remove_shopping_cart
                      : Icons.add_shopping_cart,
                ),
                label: Text(
                  cartService.isInCart(id)
                      ? "Retirer du panier"
                      : "Ajouter au panier",
                ),
                onPressed: () async {
                  // --- VERIFICATION AUTHENTIFICATION ---
                  if (!authService.isAuthenticated) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text("Veuillez vous connecter pour ajouter au panier")),
                    );
                    return;
                  }
                  // -------------------------------------
                  await cartService.toggleCart(id);
                  setState(() {});
                },
              ),
            ),
            const SizedBox(height: 10),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                icon: Icon(
                  favoritesService.isFavorite(id)
                      ? Icons.favorite
                      : Icons.favorite_border,
                ),
                label: Text(
                  favoritesService.isFavorite(id)
                      ? "Retirer des favoris"
                      : "Ajouter aux favoris",
                ),
                onPressed: () async {
                  await favoritesService.toggleFavorite(id);
                  setState(() {});
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}
