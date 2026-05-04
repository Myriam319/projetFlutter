import 'package:flutter/material.dart';
import '../services/product_service.dart';
import '../services/favorites_service.dart';
import '../services/cart_service.dart';
import '../services/auth_service.dart';
import 'product_detail_page.dart';
import 'favorites_page.dart';
import 'cart_page.dart';
import 'history_page.dart'; 

class ProductListPage extends StatefulWidget {
  @override
  _ProductListPageState createState() => _ProductListPageState();
}

class _ProductListPageState extends State<ProductListPage> {
  // Variable pour stocker la requête asynchrone des produits
  late Future<List<dynamic>> products;

  @override
  void initState() {
    super.initState();
    // Au lancement, on appelle le service pour récupérer les produits depuis l'API[cite: 6]
    products = ProductService().fetchProducts();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Articles"),
        // Liste des boutons d'action dans la barre supérieure[cite: 6]
        actions: [
          // Bouton pour accéder à l'historique des commandes (SQLite)[cite: 6]
          IconButton(
            icon: const Icon(Icons.history, color: Colors.orange),
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => HistoryPage()), 
              );
            },
          ),
          // Bouton pour accéder aux favoris[cite: 6]
          IconButton(
            icon: const Icon(Icons.favorite, color: Colors.red),
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => FavoritesPage()),
              ).then((_) => setState(() {})); // Rafraîchit la page au retour
            },
          ),
          // Bouton pour accéder au panier[cite: 6]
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
      // FutureBuilder gère l'affichage selon l'état de la requête (chargement, erreur, succès)[cite: 6]
      body: FutureBuilder(
        future: products,
        builder: (context, snapshot) {
          // Pendant que les données chargent[cite: 6]
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          // Si une erreur survient lors de l'appel API[cite: 6]
          if (snapshot.hasError) {
            return Center(child: Text("Erreur : ${snapshot.error}"));
          }

          // Récupération de la liste des produits une fois chargée[cite: 6]
          final items = snapshot.data as List;

          // Création d'une liste défilante pour afficher chaque produit[cite: 6]
          return ListView.builder(
            itemCount: items.length,
            itemBuilder: (context, index) {
              final product = items[index];
              final int id = product["id"];

              return ListTile(
                // Affichage de l'image du produit[cite: 6]
                leading: Image.network(
                  product["images"][0],
                  width: 60,
                  height: 60,
                  fit: BoxFit.cover,
                ),
                title: Text(product["title"]), // Nom du produit[cite: 6]
                subtitle: Text("${product["price"]} €"), // Prix[cite: 6]
                trailing: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    // Icône Favoris : change selon l'état (remplie ou vide)[cite: 6]
                    IconButton(
                      icon: Icon(
                        favoritesService.isFavorite(id)
                            ? Icons.favorite
                            : Icons.favorite_border,
                        color: Colors.red,
                      ),
                      onPressed: () async {
                        await favoritesService.toggleFavorite(id);
                        setState(() {}); // Met à jour l'icône visuellement
                      },
                    ),
                    // Icône Panier : vérifie l'authentification avant l'action[cite: 6]
                    IconButton(
                      icon: Icon(
                        cartService.isInCart(id)
                            ? Icons.shopping_cart
                            : Icons.shopping_cart_outlined,
                        color: Colors.blue,
                      ),
                      onPressed: () async {
                        // Empêche l'ajout au panier si l'utilisateur n'est pas connecté[cite: 6]
                        if (!authService.isAuthenticated) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(content: Text("Veuillez vous connecter")),
                          );
                          return;
                        }
                        await cartService.toggleCart(id);
                        setState(() {}); // Met à jour l'icône visuellement
                      },
                    ),
                  ],
                ),
                // Navigation vers la page de détails lors d'un clic sur l'article[cite: 6]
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
