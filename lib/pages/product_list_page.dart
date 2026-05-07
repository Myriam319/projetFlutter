import 'package:flutter/material.dart';

// Services utilisés pour gérer les produits, favoris, panier et authentification
import '../services/product_service.dart';
import '../services/favorites_service.dart';
import '../services/cart_service.dart';
import '../services/auth_service.dart';

// Pages vers lesquelles on peut naviguer
import 'product_detail_page.dart';
import 'favorites_page.dart';
import 'cart_page.dart';

class ProductListPage extends StatefulWidget {
  @override
  _ProductListPageState createState() => _ProductListPageState();
}

class _ProductListPageState extends State<ProductListPage> {
  // Future contenant la liste des produits récupérés depuis l’API
  late Future<List<dynamic>> products;

  @override
  void initState() {
    super.initState();
    // Chargement des produits au démarrage de la page
    products = ProductService().fetchProducts();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Articles"),
        actions: [
          // Bouton pour accéder à la page des favoris
          IconButton(
            icon: const Icon(Icons.favorite, color: Colors.red),
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => FavoritesPage()),
              ).then((_) => setState(() {})); // Rafraîchit la page au retour
            },
          ),

          // Bouton pour accéder au panier
          IconButton(
            icon: const Icon(Icons.shopping_cart, color: Colors.blue),
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => CartPage()),
              ).then((_) => setState(() {})); // Rafraîchit la page au retour
            },
          ),
        ],
      ),

      // FutureBuilder permet d'afficher les produits une fois chargés
      body: FutureBuilder(
        future: products,
        builder: (context, snapshot) {
          // Affichage du loader pendant le chargement
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          // Affichage d'une erreur si la requête échoue
          if (snapshot.hasError) {
            return Center(child: Text("Erreur : ${snapshot.error}"));
          }

          // Récupération de la liste des produits
          final items = snapshot.data as List;

          return ListView.builder(
            itemCount: items.length,
            itemBuilder: (context, index) {
              final product = items[index];
              final int id = product["id"];

              return ListTile(
                // Image du produit
                leading: Image.network(
                  product["images"][0],
                  width: 60,
                  height: 60,
                  fit: BoxFit.cover,
                ),

                // Titre du produit
                title: Text(product["title"]),

                // Prix du produit
                subtitle: Text("${product["price"]} €"),

                // Icônes à droite : favoris + panier
                trailing: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    // Bouton favoris
                    IconButton(
                      icon: Icon(
                        favoritesService.isFavorite(id)
                            ? Icons.favorite
                            : Icons.favorite_border,
                        color: Colors.red,
                      ),
                      onPressed: () async {
                        await favoritesService.toggleFavorite(id);
                        setState(() {}); // Met à jour l'affichage
                      },
                    ),

                    // Bouton panier (protégé par authentification)
                    IconButton(
                      icon: Icon(
                        cartService.isInCart(id)
                            ? Icons.shopping_cart
                            : Icons.shopping_cart_outlined,
                        color: Colors.blue,
                      ),
                      onPressed: () async {
                        

                        // Ajout ou suppression du panier
                        await cartService.toggleCart(id);
                        setState(() {}); // Rafraîchit l'affichage
                      },
                    ),
                  ],
                ),

                // Clic sur l'élément → page de détails du produit
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => ProductDetailPage(product: product),
                    ),
                  ).then((_) => setState(() {})); // Rafraîchit au retour
                },
              );
            },
          );
        },
      ),
    );
  }
}
