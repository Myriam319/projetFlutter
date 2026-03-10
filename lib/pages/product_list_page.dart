import 'package:flutter/material.dart';
import '../services/product_service.dart';
import '../services/favorites_service.dart';
import '../services/cart_service.dart';
import 'product_detail_page.dart';
import 'favorites_page.dart';
import 'cart_page.dart';

class ProductListPage extends StatefulWidget {
  @override
  _ProductListPageState createState() => _ProductListPageState();
}

class _ProductListPageState extends State<ProductListPage> {
  late Future<List<dynamic>> products;

  @override
  void initState() {
    super.initState();
    products = ProductService().fetchProducts();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text("Articles"),
        actions: [
          // ❤️ Page favoris
          IconButton(
            icon: Icon(Icons.favorite, color: Colors.red),
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => FavoritesPage()),
              ).then((_) => setState(() {}));
            },
          ),

          // 🛒 Page panier
          IconButton(
            icon: Icon(Icons.shopping_cart, color: Colors.blue),
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => CartPage()),
              ).then((_) => setState(() {}));
            },
          ),
        ],
      ),

      body: FutureBuilder(
        future: products,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return Center(child: CircularProgressIndicator());
          }

          if (snapshot.hasError) {
            return Center(child: Text("Erreur : ${snapshot.error}"));
          }

          final items = snapshot.data as List;

          return ListView.builder(
            itemCount: items.length,
            itemBuilder: (context, index) {
              final product = items[index];
              final int id = product["id"];

              return ListTile(
                leading: Image.network(
                  product["images"][0],
                  width: 60,
                  height: 60,
                  fit: BoxFit.cover,
                ),

                title: Text(product["title"]),
                subtitle: Text("${product["price"]} €"),

                // ❤️ + 🛒 dans la liste
                trailing: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    // ❤️ Favori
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

                    // 🛒 Panier
                    IconButton(
                      icon: Icon(
                        cartService.isInCart(id)
                            ? Icons.shopping_cart
                            : Icons.shopping_cart_outlined,
                        color: Colors.blue,
                      ),
                      onPressed: () async {
                        await cartService.toggleCart(id);
                        setState(() {});
                      },
                    ),
                  ],
                ),

                // 👉 Navigation vers la fiche produit
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => ProductDetailPage(product: product),
                    ),
                  ).then((_) => setState(() {}));
                },
              );
            },
          );
        },
      ),
    );
  }
}


